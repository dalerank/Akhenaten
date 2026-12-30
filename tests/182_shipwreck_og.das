require tests/military

// OG figure_shipwreck_action: a wreck settles on open water for 1000 ticks and is gone in its 36th action.

let ACTIONS_TO_LIVE = 36

[export]
function run_test() {
    test_ensure_city_session()
    let center = map_center()
    for (y in range(-3, 4)) {
        for (x in range(-3, 4)) {
            map_terrain_add(center + int2(x, y), TERRAIN_WATER)
        }
    }
    city_remove_figures(int(FigureType.shipwreck))
    city_remove_figures(int(FigureType.bubbles))
    let wreck = create_figure(FigureType.shipwreck, center - int2(3))
    test_figure_set_wait_ticks(wreck, 0)
    test_figure_action_perform(wreck)
    check(is_alive(wreck), "the wreck after its first action")
    check_equal(test_figure_get_wait_ticks(wreck), 1000, "the wait of a settled wreck")
    for (_ in range(ACTIONS_TO_LIVE - 2)) {
        test_figure_action_perform(wreck)
    }
    check(is_alive(wreck), "the wreck before its last action")
    test_figure_action_perform(wreck)
    check(!is_alive(wreck), "the wreck is gone")
}
