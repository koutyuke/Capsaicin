@testable import CapsaicinCore
import Testing

struct MechanismAlignmentTests {
    private func misalignments(
        targets: Set<Mechanism>,
        observed: [Mechanism: Bool],
    ) -> Misalignments {
        MechanismAlignment.misalignments(
            targets: targets, observed: observed, controllable: Set(Mechanism.allCases),
        )
    }

    @Test("SPEC-BLK-007 止めるべきなのに適用できていないものと、戻すべきなのに残っているものを向きで分ける")
    func directions() {
        let observed: [Mechanism: Bool] = [
            .systemSleepDisabled: false, .idleSleepAssertion: false, .displaySleepAssertion: true, .led: true,
        ]
        let result = misalignments(targets: [.idleSleepAssertion, .led], observed: observed)
        #expect(result == [.idleSleepAssertion: .notApplied, .displaySleepAssertion: .leftApplied])
    }

    @Test("SPEC-BLK-007 状態が分からない仕組みは合っていないとみなす")
    func unknownIsMisaligned() {
        let result = misalignments(
            targets: [],
            observed: [.systemSleepDisabled: false, .idleSleepAssertion: false, .displaySleepAssertion: false],
        )
        #expect(result == [.led: .leftApplied])
    }

    @Test("SPEC-BLK-007 SPEC-HLP-005 ヘルパーの要求があるべき状態に合っているかで判定する")
    func sleepDisabledUsesRequest() {
        let known: [Mechanism: Bool] = [
            .idleSleepAssertion: false, .displaySleepAssertion: false, .led: false,
            .systemSleepDisabled: true,
        ]
        #expect(misalignments(targets: [.systemSleepDisabled], observed: known).isEmpty)
        #expect(misalignments(targets: [], observed: known) == [.systemSleepDisabled: .leftApplied])
        var noRequest = known
        noRequest[.systemSleepDisabled] = false
        #expect(misalignments(targets: [], observed: noRequest).isEmpty)
        #expect(misalignments(targets: [.systemSleepDisabled], observed: noRequest) ==
            [.systemSleepDisabled: .notApplied])
    }
}
