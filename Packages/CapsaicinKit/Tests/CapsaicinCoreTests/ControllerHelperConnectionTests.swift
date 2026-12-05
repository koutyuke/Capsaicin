@testable import CapsaicinCore
import CapsaicinCoreTesting
import Testing

@MainActor
struct ControllerHelperConnectionTests {
    private let manual = Settings.premise { $0.blocksManualSleep = true }

    @Test("SPEC-HLP-002 SPEC-HLP-005 SleepDisabled の値によらず不要になったら off で要求を外す")
    func offWhenNoLongerNeeded() {
        let system = FakeSystem()
        let controller = makeController(system, settings: manual)
        #expect(controller.requestStart(from: .menu) == .started)
        #expect(system.hasHelperConnection)
        system.sleepDisabled = false
        system.clearHistory()

        #expect(controller.changeSettings(.premise()) == .applied)
        #expect(controller.isBlocking)
        #expect(!system.hasHelperConnection)
        #expect(system.operations == [.helperOff])
    }

    @Test("SPEC-HLP-005 接続が中断・無効になったら on を送り直して接続を保つ",
          arguments: [HelperConnectionLoss.interrupted, .invalid])
    func connectionLossResendsOn(loss: HelperConnectionLoss) {
        let system = FakeSystem()
        let controller = makeController(system, settings: manual)
        #expect(controller.requestStart(from: .menu) == .started)
        let session = controller.session
        system.closeConnection()
        system.clearHistory()

        controller.helperConnectionLost(loss)

        #expect(system.operations == [.helperOn])
        #expect(system.sleepDisabled && system.hasHelperConnection)
        #expect(controller.session == session)
        #expect(controller.misalignments.isEmpty)
    }

    @Test("SPEC-HLP-005 SPEC-BLK-007 送り直せなければ、値が 1 でも合わせ直しで要求を戻す",
          arguments: [HelperConnectionLoss.interrupted, .invalid])
    func lossReconcilesRequest(loss: HelperConnectionLoss) {
        let system = FakeSystem()
        let controller = makeController(system, settings: manual)
        #expect(controller.requestStart(from: .menu) == .started)
        let events = EventRecorder(controller)
        system.closeConnection()
        system.clearHistory()
        system.failing = [.helperOn]

        controller.helperConnectionLost(loss)

        #expect(system.operations == [.helperOn])
        #expect(system.sleepDisabled && !system.hasHelperConnection)
        #expect(controller.misalignments == [.systemSleepDisabled: .notApplied])
        #expect(events.events == [.warningsChanged])
        system.failing = []
        system.clearHistory()
        system.advance(by: 60)
        controller.timePassed()

        #expect(system.operations == [.helperOn])
        #expect(system.hasHelperConnection && controller.isBlocking)
        #expect(controller.misalignments.isEmpty)
        #expect(events.events == [.warningsChanged, .warningsChanged])
    }

    @Test("SPEC-HLP-004 SPEC-BLK-007 接続を失い、承認待ちか未インストールになったら抑止を解除して理由を通知する",
          arguments: [HelperConnectionLoss.interrupted, .invalid], [false, true])
    func unavailableHelperReleases(loss: HelperConnectionLoss, requiresApproval: Bool) {
        let system = FakeSystem()
        let controller = makeController(system, settings: manual)
        #expect(controller.requestStart(from: .menu) == .started)
        #expect(system.isLEDLit)
        let events = EventRecorder(controller)
        system.isHelperInstalled = false
        system.isHelperAwaitingApproval = requiresApproval
        system.closeConnection()
        system.clearHistory()

        controller.helperConnectionLost(loss)

        #expect(!controller.isBlocking && !system.isLEDLit && system.heldAssertions.isEmpty)
        #expect(controller.settings == manual)
        #expect(controller.misalignments.isEmpty)
        #expect(events.stateEvents == [.released(requiresApproval ? .helperApprovalRevoked : .helperUnregistered)])
        #expect(!system.operations.contains(.helperOn) && !system.operations.contains(.helperOff))
    }

    @Test("SPEC-HLP-002 SPEC-BLK-009 設定変更の off が失敗したら、元の抑止に後片付けの役目も戻す")
    func failedOffDuringSettingsChangeRestoresCleanupRole() {
        let system = FakeSystem()
        let controller = makeController(system, settings: manual)
        #expect(controller.requestStart(from: .menu) == .started)
        system.failing = [.helperOff]
        system.clearHistory()

        #expect(controller.changeSettings(.premise()) == .reverted(failed: [.systemSleepDisabled]))
        #expect(controller.isBlocking && controller.settings == manual)
        #expect(system.hasHelperConnection && controller.misalignments.isEmpty)
        #expect(system.operations == [.helperOff, .helperOn])
    }
}
