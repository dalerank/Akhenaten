require tests/integral_test

[export]
function run_test() {
    test_mouse_click(screen_width() / 2, screen_height() / 2 - 100 + 40 * 2 + 12)
    test_pump_frames(8)
    check_log("[test-marker] window_show:window_scenario_selection_free_play")
    check_equal(scenario_scmode(), ScenarioMode.selected, "the mode of the scenario")
    check(test_window_list_size("window_scenario_selection", "scenario_map_list") >= 40, "the list has all missions")
}
