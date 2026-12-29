require tests/monuments

let DRAW_SCAFFOLDS = "gameplay_change_abu_simbel_draw_scaffolds"
let ALL_RAISED = 12

[export]
function run_test() {
    let monument = place_abu_simbel()
    let stages = fixed_array(0, 6, ALL_RAISED, 16, 17, 38, 39, 45, 46, 56)
    let raised = fixed_array(0, 6, 12, 12, 11, 3, 2, 1, 0, 0)
    for (stage, want in stages, raised) {
        test_abu_simbel_set_stage(monument, stage)
        check_equal(test_abu_simbel_scaffolds_raised(monument), want, "the scaffolds at the stage {stage}")
    }

    test_abu_simbel_set_stage(monument, ALL_RAISED)
    set_feature(DRAW_SCAFFOLDS, false)
    check_equal(test_abu_simbel_scaffold_draws(monument), 0, "the scaffolds drawn in OG")
    set_feature(DRAW_SCAFFOLDS, true)
    check_equal(test_abu_simbel_scaffold_draws(monument), has_art(monument) ? 12 : 0, "the scaffolds drawn with the feature")
}
