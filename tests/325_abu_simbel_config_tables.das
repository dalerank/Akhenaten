require tests/monuments

let STAGES = 56
let SCAFFOLDS = 12

function scaffolds_at(monument, stage : int) : int {
    test_abu_simbel_set_stage(monument, stage)
    return test_abu_simbel_scaffolds_raised(monument)
}

[export]
function run_test() {
    let monument = place_abu_simbel()
    check_equal(building_at(monument).monument_stages, STAGES, "the stages of Abu Simbel")
    var raised = 0
    var lowered = 0
    for (stage in range(STAGES)) {
        let before = scaffolds_at(monument, stage)
        check(test_abu_simbel_spot_work(monument) > 0, "the work of the stage {stage}")
        check_equal(test_abu_simbel_needs(monument, FigureType.carpenter) + test_abu_simbel_needs(monument, FigureType.stonemason), 1,
            "the trades of the stage {stage}")
        let step = scaffolds_at(monument, stage + 1) - before
        raised += max(step, 0)
        lowered += max(-step, 0)
    }
    check_equal(raised, SCAFFOLDS, "the scaffolds raised")
    check_equal(lowered, SCAFFOLDS, "the scaffolds lowered")
}
