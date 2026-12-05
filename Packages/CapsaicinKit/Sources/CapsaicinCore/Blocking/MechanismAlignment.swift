public enum MechanismAlignment {
    /// - Parameter observed: 仕組みごとの、適用していると見込める状態。キーがなければ分からない（前のプロセスから残ったもの）。
    ///     disablesleep は、デーモンがこの接続の要求を持つかで判断する。
    public static func misalignments(
        targets: Set<Mechanism>,
        observed: [Mechanism: Bool],
        controllable: Set<Mechanism>,
    ) -> Misalignments {
        var result: Misalignments = [:]
        for mechanism in controllable {
            let wanted = targets.contains(mechanism)
            if observed[mechanism] != wanted {
                result[mechanism] = wanted ? .notApplied : .leftApplied
            }
        }
        return result
    }
}
