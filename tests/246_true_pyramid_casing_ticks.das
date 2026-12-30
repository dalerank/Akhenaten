require tests/pyramid_crews

let PYRAMID_WORK = 21

[export]
function run_test() {
    var crew = start_crew(BuildingType.small_pyramid)
    crew.hire()
    check(test_pyramid_casing_part(crew.pyramid, crew.mason) != 0, "a part ready for its casing")
    test_figure_set_wait_ticks(crew.mason, 0)
    test_figure_set_action(crew.mason, PYRAMID_WORK)
    let blocks = pyramid_remaining_blocks(crew.pyramid)
    let ticks = ticks_until(100) { return pyramid_remaining_blocks(crew.pyramid) < blocks; }
    check_equal(ticks, 40, "the ticks of a casing block")
    check_equal(pyramid_casing_total(crew.pyramid), 96, "the casing blocks of the pyramid")
}
