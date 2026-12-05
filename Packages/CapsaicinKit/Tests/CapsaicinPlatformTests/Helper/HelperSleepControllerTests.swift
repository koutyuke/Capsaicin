@testable import CapsaicinPlatform
import Testing
import XPC

@MainActor
struct HelperSleepControllerTests {
    @Test("SPEC-HLP-002 on と off は同じ接続に送り、off の中断を再送しない",
          arguments: [true, false])
    func fixedCommands(offInterrupted: Bool) throws {
        let connection = FakeConnection(response: helperReply())
        let client = HelperXPCClient(connect: { _ in connection })
        let controller = HelperSleepController(state: { .installed }, client: client)
        try controller.turnOn()
        if offInterrupted {
            connection.response = XPC_ERROR_CONNECTION_INTERRUPTED
            #expect(throws: HelperXPCError.connectionInterrupted) { try controller.turnOff() }
        } else {
            try controller.turnOff()
        }
        #expect(connection.commands == ["on", "off"])
        #expect(connection.cancelled)
    }

    @Test("SPEC-HLP-005 許可がある間は中断された on を新しい接続で1回だけ送り直す",
          arguments: [true, false])
    func retryOnInterruption(secondSucceeds: Bool) throws {
        let first = FakeConnection(response: XPC_ERROR_CONNECTION_INTERRUPTED)
        let second = FakeConnection(response: secondSucceeds ? helperReply() : XPC_ERROR_CONNECTION_INTERRUPTED)
        var attempts = [first, second]
        let client = HelperXPCClient(connect: { _ in
            _ = try #require(attempts.first)
            return attempts.removeFirst()
        })
        let controller = HelperSleepController(state: { .installed }, client: client)

        if secondSucceeds {
            try controller.turnOn()
        } else {
            #expect(throws: HelperXPCError.connectionInterrupted) { try controller.turnOn() }
        }
        #expect(first.commands == ["on"] && first.cancelled)
        #expect(second.commands == ["on"] && second.cancelled == !secondSucceeds)
        #expect(attempts.isEmpty)
    }

    @Test("SPEC-HLP-005 中断以外の失敗、または許可を失った後の中断は再送しない",
          arguments: [
              (HelperXPCError.connectionFailed, HelperInstallationState.installed),
              (.requestFailed, .installed),
              (.invalidReply, .installed),
              (.connectionInterrupted, .requiresApproval),
              (.connectionInterrupted, .notInstalled),
              (.connectionInterrupted, .administratorsOnly),
          ])
    func noRetry(failure: HelperXPCError, state: HelperInstallationState) {
        let response = switch failure {
        case .connectionFailed: XPC_ERROR_CONNECTION_INVALID
        case .connectionInterrupted: XPC_ERROR_CONNECTION_INTERRUPTED
        case .requestFailed: helperReply(success: false)
        default: xpc_dictionary_create_empty()
        }
        let connection = FakeConnection(response: response)
        let client = HelperXPCClient(connect: { _ in connection })
        let controller = HelperSleepController(state: { state }, client: client)
        #expect(throws: failure) { try controller.turnOn() }
        #expect(connection.commands == ["on"] && connection.cancelled)
    }

    @Test("SPEC-HLP-004 許可済みの状態だけが利用できる", arguments: [
        HelperInstallationState.notInstalled, .requiresApproval, .installed, .unavailable, .administratorsOnly,
    ])
    func installationStates(state: HelperInstallationState) {
        let controller = HelperSleepController(state: { state })
        #expect(controller.installationState == state)
        #expect(controller.isHelperInstalled == (state == .installed))
        #expect(controller.isHelperAwaitingApproval == (state == .requiresApproval))
    }
}
