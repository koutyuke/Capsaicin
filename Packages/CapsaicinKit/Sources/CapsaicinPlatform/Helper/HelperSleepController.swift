import CapsaicinCore

@MainActor
public final class HelperSleepController: HelperSleepControlling {
    private let state: () -> HelperInstallationState
    private let client: HelperXPCClient

    public convenience init(registration: HelperRegistration = HelperRegistration()) {
        self.init(state: { registration.state })
    }

    init(state: @escaping () -> HelperInstallationState, client: HelperXPCClient = HelperXPCClient()) {
        self.state = state
        self.client = client
    }

    public var installationState: HelperInstallationState {
        state()
    }

    public var isHelperInstalled: Bool {
        installationState == .installed
    }

    public var isHelperAwaitingApproval: Bool {
        installationState == .requiresApproval
    }

    public var onConnectionLost: ((HelperConnectionLoss) -> Void)? {
        get { client.onConnectionLost }
        set { client.onConnectionLost = newValue }
    }

    public func turnOn() throws {
        // 同期の要求を待つ間、コントローラー側で要求の要否は変わらない。
        try client.request("on", retryOnInterruption: { isHelperInstalled })
    }

    public func turnOff() throws {
        try client.request("off")
    }

    public func closeConnection() {
        client.closeConnection()
    }
}
