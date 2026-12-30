require tests/industry

let FERRY_WAIT = 7
let FERRY_RIDE = 6
let FIND_REEDS = 8

[export]
function run_test() {
    start_city()
    let home = place_checked(BuildingType.reed_gatherer)
    let gatherer = create_figure(FigureType.reed_gatherer, building_tile(home) + int2(2, 0))
    test_figure_set_home(gatherer, home)
    for (action, which in fixed_array(FERRY_WAIT, FERRY_RIDE, FIND_REEDS), count()) {
        check_equal(test_figure_ferry_action(gatherer, which), action, "the ferry action {which}")
    }
    check_equal(int(ReedGathererAction.recalculate), FIND_REEDS, "the action that looks for reeds")

    test_figure_set_action(gatherer, FERRY_RIDE)
    test_figure_action_perform(gatherer)
    check_equal(test_figure_is_visible(gatherer), 0, "the gatherer on the ferry is seen")
    check_equal(test_figure_get_action(gatherer), FERRY_RIDE, "the action on the ferry")

    test_figure_set_action(gatherer, FERRY_WAIT)
    test_figure_set_wait_ticks(gatherer, 99)
    test_figure_action_perform(gatherer)
    check_equal(test_figure_get_action(gatherer), FERRY_WAIT, "the action after 100 ticks at the landing")
    test_figure_action_perform(gatherer)
    check_equal(test_figure_get_action(gatherer), FIND_REEDS, "the action after more than 100 ticks")
    check_equal(test_figure_is_visible(gatherer), 1, "the gatherer that left the landing is seen")
}
