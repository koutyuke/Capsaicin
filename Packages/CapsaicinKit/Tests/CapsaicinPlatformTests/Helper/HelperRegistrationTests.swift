@testable import CapsaicinPlatform
import Darwin
import Foundation
import ServiceManagement
import Testing

@MainActor
struct HelperRegistrationTests {
    @Test("SPEC-HLP-004 Team ID、管理者の所属、SMAppService の順に状態を決める", arguments: [
        SMAppService.Status.notRegistered, .notFound, .enabled, .requiresApproval,
    ], [false, true])
    func states(status: SMAppService.Status, signed: Bool) {
        let fixture = RegistrationFixture()
        fixture.status = status
        fixture.team = signed ? "TEAM" : nil
        fixture.isAdministrator = false
        let registration = fixture.registration()
        #expect(registration.state == (signed ? .administratorsOnly : .unavailable))
        #expect(fixture.statusReads == 0)
        fixture.isAdministrator = true
        let expected: HelperInstallationState = switch status {
        case .enabled: .installed
        case .requiresApproval: .requiresApproval
        default: .notInstalled
        }
        #expect(registration.state == (signed ? expected : .unavailable))
        #expect(fixture.statusReads == (signed ? 1 : 0))
    }

    @Test("SPEC-HLP-001 SPEC-HLP-004 署名、管理者の所属、場所のいずれかを満たさない場合は登録も解除もしない",
          arguments: [HelperRegistrationError.unsignedBuild, .administratorsOnly, .outsideApplications])
    func managementGuards(error: HelperRegistrationError) async {
        let fixture = RegistrationFixture()
        switch error {
        case .unsignedBuild: fixture.team = nil
        case .administratorsOnly: fixture.isAdministrator = false
        case .outsideApplications: fixture.url = URL(filePath: "/Applications-Other/Capsaicin.app")
        }
        let registration = fixture.registration()
        #expect(throws: error) { try registration.register() }
        await #expect(throws: error) { try await registration.unregister() }
        #expect(fixture.calls.isEmpty)
    }

    @Test("SPEC-HLP-001 Release はリンクの解決先を使い、Debug は場所を問わない")
    func resolvesBundleLocation() throws {
        let fixture = RegistrationFixture()
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: folder) }
        let link = folder.appendingPathComponent("Capsaicin.app")
        try FileManager.default.createSymbolicLink(
            at: link,
            withDestinationURL: URL(filePath: "/Applications/Utilities"),
        )
        fixture.url = link
        #expect(fixture.registration().canManageFromBundleLocation)
        fixture.url = folder.appendingPathComponent("Applications/Capsaicin.app")
        #expect(!fixture.registration().canManageFromBundleLocation)
        fixture.url = URL(filePath: "/private/var/AppTranslocation/token/d/Capsaicin.app")
        #expect(!fixture.registration().canManageFromBundleLocation)
        fixture.requiresApplicationsFolder = false
        #expect(fixture.registration().canManageFromBundleLocation)
    }

    @Test("SPEC-HLP-007 世代がない場合と 2 より古い場合だけ登録し直す", arguments: [nil, Int64(1), 2, 3])
    func revision(_ revision: Int64?) async {
        let fixture = RegistrationFixture()
        fixture.revision = .success(revision)
        await fixture.registration().reregisterIfNeeded(isBlocking: { false })
        let replaces = (revision ?? 0) < 2
        #expect(fixture.calls == (replaces ? ["probe", "unregister-start", "unregister-end", "register"] : ["probe"]))
    }

    @Test("SPEC-HLP-007 承認待ち、未登録、署名なし、管理者以外、Release の対象外の場所では世代を確かめない",
          arguments: [0, 1, 2, 3, 4])
    func skipsProbe(reason: Int) async {
        let fixture = RegistrationFixture()
        switch reason {
        case 0: fixture.status = .notRegistered
        case 1: fixture.status = .requiresApproval
        case 2: fixture.team = nil
        case 3: fixture.isAdministrator = false
        default: fixture.url = URL(filePath: "/private/var/AppTranslocation/token/d/Capsaicin.app")
        }
        await fixture.registration().reregisterIfNeeded(isBlocking: { false })
        #expect(fixture.calls.isEmpty)
    }

    @Test("SPEC-HLP-007 世代不明か抑止中なら登録し直さない",
          arguments: [nil, HelperXPCError.timedOut, .connectionFailed, .identityRequirement(1), .invalidReply])
    func skipsReplacement(error: HelperXPCError?) async {
        let fixture = RegistrationFixture()
        if let error {
            fixture.revision = .failure(error)
        }
        await fixture.registration().reregisterIfNeeded(isBlocking: { error == nil })
        #expect(fixture.calls == ["probe"])
    }

    @Test("SPEC-HLP-007 再試行の待機が取り消されたら次の登録は行わない")
    func cancelledWait() async {
        let fixture = RegistrationFixture()
        fixture.errors = [NSError(domain: NSPOSIXErrorDomain, code: Int(EPERM))]
        fixture.waitError = CancellationError()
        await fixture.registration().reregisterIfNeeded(isBlocking: { false })
        #expect(fixture.calls == ["probe", "unregister-start", "unregister-end", "register", "wait"])
    }

    @Test("SPEC-HLP-001 登録時にシステム設定を開かず、承認待ちになった初回の EPERM を扱う",
          arguments: [SMAppService.Status.enabled, .requiresApproval])
    func registration(statusAfterRegister: SMAppService.Status) throws {
        let fixture = RegistrationFixture()
        fixture.status = .notRegistered
        fixture.statusAfterRegister = statusAfterRegister
        if statusAfterRegister == .requiresApproval {
            fixture.errorAfterRegistering = NSError(domain: SMAppServiceErrorDomain, code: Int(EPERM))
        }
        let registration = fixture.registration()
        try registration.register()
        #expect(fixture.calls == ["register"])
        #expect(registration.state == (statusAfterRegister == .enabled ? .installed : .requiresApproval))
        registration.openSystemSettings()
        #expect(fixture.calls == ["register", "settings"])
        fixture.status = .notRegistered
        fixture.statusAfterRegister = .notRegistered
        fixture.errorAfterRegistering = NSError(domain: SMAppServiceErrorDomain, code: Int(EPERM))
        #expect(throws: (any Error).self) { try registration.register() }
    }

    @Test("SPEC-HLP-007 unregister の完了後に登録し、EPERM だけ3秒待って試し直す", arguments: [0, 1, 2])
    func retries(errorForm: Int) async {
        let fixture = RegistrationFixture()
        let posix = NSError(domain: NSPOSIXErrorDomain, code: Int(EPERM))
        let error = switch errorForm {
        case 0: posix
        case 1: NSError(domain: SMAppServiceErrorDomain, code: Int(EPERM))
        default: NSError(domain: "wrapper", code: 99, userInfo: [NSUnderlyingErrorKey: posix])
        }
        fixture.errors = [error, error, error]
        await fixture.registration().reregisterIfNeeded(isBlocking: { false })
        #expect(fixture.calls == [
            "probe", "unregister-start", "unregister-end", "register", "wait", "register", "wait", "register", "wait",
            "register",
        ])
    }

    @Test("SPEC-HLP-007 3回の再試行で止める", arguments: [false, true])
    func retryLimit(permissionError: Bool) async {
        let fixture = RegistrationFixture()
        fixture.errors = Array(repeating: NSError(domain: NSPOSIXErrorDomain,
                                                  code: Int(permissionError ? EPERM : EIO)), count: 4)
        await fixture.registration().reregisterIfNeeded(isBlocking: { false })
        #expect(fixture.status == .notRegistered)
        #expect(fixture.calls.filter { $0 == "register" }.count == (permissionError ? 4 : 1))
        #expect(fixture.calls.filter { $0 == "wait" }.count == (permissionError ? 3 : 0))
    }

    @Test("SPEC-HLP-007 unregister の失敗後は register しない")
    func unregisterFailure() async {
        let fixture = RegistrationFixture()
        fixture.unregisterError = NSError(domain: NSPOSIXErrorDomain, code: Int(EIO))
        await fixture.registration().reregisterIfNeeded(isBlocking: { false })
        #expect(fixture.calls == ["probe", "unregister-start"])
    }
}

@MainActor
private final class RegistrationFixture {
    var status = SMAppService.Status.enabled
    var statusAfterRegister = SMAppService.Status.enabled
    var team: String? = "TEAM"
    var url = URL(filePath: "/Applications/Capsaicin.app")
    var isAdministrator = true
    var requiresApplicationsFolder = true
    var revision: Result<Int64?, HelperXPCError> = .success(nil)
    var statusReads = 0
    var calls: [String] = []
    var errors: [NSError] = []
    /// 状態を statusAfterRegister に変えてから投げる。初めての登録の EPERM をまねる。
    var errorAfterRegistering: NSError?
    var unregisterError: NSError?
    var waitError: any Error?

    func registration() -> HelperRegistration {
        HelperRegistration(status: { self.statusReads += 1; return self.status }, register: {
            self.calls.append("register")
            if !self.errors.isEmpty {
                throw self.errors.removeFirst()
            }
            self.status = self.statusAfterRegister
            if let error = self.errorAfterRegistering {
                throw error
            }
        }, unregister: {
            self.calls.append("unregister-start")
            await Task.yield()
            if let error = self.unregisterError {
                throw error
            }
            self.status = .notRegistered
            self.calls.append("unregister-end")
        }, openSettings: { self.calls.append("settings") }, teamIdentifier: { self.team },
        isAdministrator: { self.isAdministrator }, bundleURL: url,
        requiresApplicationsFolder: requiresApplicationsFolder,
        probeRevision: {
            self.calls.append("probe")
            return try self.revision.get()
        }, wait: {
            #expect($0 == .seconds(3))
            self.calls.append("wait")
            if let error = self.waitError {
                throw error
            }
        })
    }
}
