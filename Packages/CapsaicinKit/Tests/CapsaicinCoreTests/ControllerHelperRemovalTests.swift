@testable import CapsaicinCore
import CapsaicinCoreTesting
import Testing

@MainActor
struct ControllerHelperRemovalTests {
    @Test("SPEC-HLP-004 抑止中は off を送り、成否によらず登録解除へ進む", arguments: [false, true])
    func removalAttemptsOff(offFails: Bool) {
        let system = FakeSystem()
        let controller = makeController(system, settings: .premise { $0.blocksManualSleep = true })
        #expect(controller.prepareHelperRemoval())
        #expect(!system.operations.contains(.helperOff))
        #expect(controller.requestStart(from: .menu) == .started)
        system.failing = offFails ? [.helperOff] : []
        system.clearHistory()
        #expect(controller.prepareHelperRemoval())
        #expect(system.operations == [.helperOff])
        #expect(!system.hasHelperConnection)
    }

    @Test("SPEC-HLP-004 削除に成功したらいまの抑止に設定を反映し、削除済みのヘルパーに送らない",
          arguments: [false, true])
    func helperRemovalSucceeded(whileBlocking: Bool) {
        let system = FakeSystem()
        let controller = makeController(system, settings: .premise { $0.blocksManualSleep = true })
        #expect(controller.requestStart(from: .menu) == .started)
        system.failing = [.helperOff]
        if !whileBlocking {
            controller.requestStop(from: .menu)
        }
        #expect(controller.prepareHelperRemoval())
        system.clearHistory()
        system.isHelperInstalled = false
        controller.helperRemovalSucceeded()

        #expect(!controller.settings.blocksManualSleep)
        #expect(controller.isBlocking == whileBlocking)
        #expect(system.operations.isEmpty)
        #expect(controller.misalignments.isEmpty)
    }

    @Test("SPEC-HLP-004 SPEC-BLK-007 登録解除に失敗したら設定とセッションを保ち、合わせ直しで on を送る",
          arguments: [false, true])
    func failureKeepsSession(offFails: Bool) {
        let system = FakeSystem()
        let controller = makeController(system, settings: .premise { $0.blocksManualSleep = true })
        #expect(controller.requestStart(from: .menu) == .started)
        let session = controller.session
        system.failing = offFails ? [.helperOff] : []
        #expect(controller.prepareHelperRemoval())
        system.clearHistory()
        controller.helperRemovalFailed()
        #expect(controller.session == session)
        #expect(controller.settings.blocksManualSleep)
        #expect(controller.misalignments == [.systemSleepDisabled: .notApplied])
        #expect(system.operations.isEmpty)

        system.advance(by: 60)
        controller.timePassed()
        #expect(system.operations == [.helperOn])
        #expect(system.sleepDisabled && system.hasHelperConnection)
        #expect(controller.misalignments.isEmpty)
        #expect(controller.session == session)
    }
}
