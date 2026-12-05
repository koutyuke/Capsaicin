import Darwin.membership
import Foundation
import OSLog
import Security
import ServiceManagement

public enum HelperInstallationState: Sendable {
    case notInstalled, requiresApproval, installed, unavailable, administratorsOnly
}

public enum HelperManagementOperation: Sendable {
    case install, remove
}

public enum HelperManagementResult: Sendable {
    case success
    case cancelled
    /// details はログ用。アラートには operation に応じた説明だけを出す。
    case failure(operation: HelperManagementOperation, details: String)
}

enum HelperRegistrationError: Error {
    case unsignedBuild, administratorsOnly, outsideApplications
}

enum HelperIdentity {
    static var appIdentifier: String {
        #if DEBUG
            "io.github.koutyuke.capsaicin.debug"
        #else
            "io.github.koutyuke.capsaicin"
        #endif
    }

    static var serviceName: String {
        appIdentifier + ".helper"
    }

    static let signingIdentifier = "io.github.koutyuke.capsaicin.helper"

    /// 自分の署名は動いている間に変わらないので、一度だけ読む。
    static let cachedTeamIdentifier = teamIdentifier()

    static func isAdministrator() -> Bool {
        var user = uuid_t(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        var admin = user
        var member: Int32 = 0
        return mbr_uid_to_uuid(geteuid(), &user) == 0
            && mbr_gid_to_uuid(80, &admin) == 0
            && mbr_check_membership(&user, &admin, &member) == 0
            && member == 1
    }

    static func teamIdentifier() -> String? {
        var code: SecCode?
        guard SecCodeCopySelf([], &code) == errSecSuccess, let code else { return nil }
        var staticCode: SecStaticCode?
        guard SecCodeCopyStaticCode(code, [], &staticCode) == errSecSuccess, let staticCode else { return nil }
        var information: CFDictionary?
        guard SecCodeCopySigningInformation(staticCode, SecCSFlags(rawValue: kSecCSSigningInformation),
                                            &information) == errSecSuccess,
            let values = information as? [String: Any],
            let team = values[kSecCodeInfoTeamIdentifier as String] as? String, !team.isEmpty
        else { return nil }
        return team
    }
}

@MainActor
public final class HelperRegistration {
    private let serviceStatus: () -> SMAppService.Status
    private let registerService: () throws -> Void
    private let unregisterService: () async throws -> Void
    private let openSettings: () -> Void
    private let teamIdentifier: () -> String?
    private let isAdministrator: () -> Bool
    private let bundleURL: URL
    private let requiresApplicationsFolder: Bool
    private let probeRevision: () throws -> Int64?
    private let wait: (Duration) async throws -> Void

    public convenience init(bundle: Bundle = .main) {
        #if DEBUG
            let requiresApplicationsFolder = false
        #else
            let requiresApplicationsFolder = true
        #endif
        let service = SMAppService.daemon(plistName: HelperIdentity.serviceName + ".plist")
        self.init(status: { service.status }, register: { try service.register() },
                  unregister: { try await service.unregister() },
                  openSettings: { SMAppService.openSystemSettingsLoginItems() },
                  teamIdentifier: { HelperIdentity.cachedTeamIdentifier },
                  isAdministrator: HelperIdentity.isAdministrator, bundleURL: bundle.bundleURL,
                  requiresApplicationsFolder: requiresApplicationsFolder,
                  probeRevision: { try HelperXPCClient().probeRevision() })
    }

    init(status: @escaping () -> SMAppService.Status,
         register: @escaping () throws -> Void,
         unregister: @escaping () async throws -> Void,
         openSettings: @escaping () -> Void = {},
         teamIdentifier: @escaping () -> String?, isAdministrator: @escaping () -> Bool, bundleURL: URL,
         requiresApplicationsFolder: Bool,
         probeRevision: @escaping () throws -> Int64?,
         wait: @escaping (Duration) async throws -> Void = { try await Task.sleep(for: $0) })
    {
        serviceStatus = status
        registerService = register
        unregisterService = unregister
        self.openSettings = openSettings
        self.teamIdentifier = teamIdentifier
        self.isAdministrator = isAdministrator
        self.bundleURL = bundleURL
        self.requiresApplicationsFolder = requiresApplicationsFolder
        self.probeRevision = probeRevision
        self.wait = wait
    }

    public var state: HelperInstallationState {
        guard teamIdentifier() != nil else { return .unavailable }
        guard isAdministrator() else { return .administratorsOnly }
        switch serviceStatus() {
        case .enabled: return .installed
        case .requiresApproval: return .requiresApproval
        case .notRegistered, .notFound: return .notInstalled
        @unknown default: return .notInstalled
        }
    }

    public var canManageFromBundleLocation: Bool {
        !requiresApplicationsFolder || bundleURL.resolvingSymlinksInPath().path.hasPrefix("/Applications/")
    }

    private func checkManagementAccess() throws {
        guard teamIdentifier() != nil else { throw HelperRegistrationError.unsignedBuild }
        guard isAdministrator() else { throw HelperRegistrationError.administratorsOnly }
        guard canManageFromBundleLocation else { throw HelperRegistrationError.outsideApplications }
    }

    public func openSystemSettings() {
        openSettings()
    }

    public func register() throws {
        try checkManagementAccess()
        do {
            try registerService()
        } catch {
            // 初めての登録は、承認待ちの状態にしたうえで EPERM を返す。
            guard state == .requiresApproval else { throw error }
        }
    }

    /// 呼び出し元が off を試みた後に登録を外す。
    public func unregister() async throws {
        try checkManagementAccess()
        try await unregisterService()
    }

    public func reregisterIfNeeded(isBlocking: () -> Bool) async {
        guard state == .installed, canManageFromBundleLocation else { return }
        do {
            if let revision = try probeRevision(), revision >= HelperXPCClient.minimumRevision {
                return
            }
            guard !isBlocking(), state == .installed else { return }
            try await AppServiceRegistration.replace(register: {
                try self.checkManagementAccess()
                try self.registerService()
            }, unregister: {
                try await self.unregister()
            }, wait: wait)
        } catch {
            Logger(subsystem: HelperIdentity.appIdentifier, category: "Helper")
                .error(
                    "Helper revision check or re-registration failed: \(String(describing: error), privacy: .private)",
                )
        }
    }
}

/// デーモンの登録を外してから登録し直す。
@MainActor
enum AppServiceRegistration {
    static func replace(register: () throws -> Void, unregister: () async throws -> Void,
                        wait: (Duration) async throws -> Void) async throws
    {
        // 同期版は対象の終了を待たないので、完了ハンドラー版を await してから登録する。
        try await unregister()
        for retry in 0 ... 3 {
            do {
                try register()
                return
            } catch {
                guard isPermissionError(error as NSError), retry < 3 else { throw error }
                try await wait(.seconds(3))
            }
        }
    }

    static func isPermissionError(_ error: NSError) -> Bool {
        if error.domain == NSPOSIXErrorDomain || error.domain == SMAppServiceErrorDomain, error.code == Int(EPERM) {
            return true
        }
        if let underlying = error.userInfo[NSUnderlyingErrorKey] as? NSError {
            return underlying.domain == NSPOSIXErrorDomain && underlying.code == Int(EPERM)
        }
        return false
    }
}
