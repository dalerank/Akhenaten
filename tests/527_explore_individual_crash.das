require tests/integral_test

let HISTORY = "window_scenario_selection_campaign"

[export]
function run_test() {
    window_show_by_id(HISTORY)
    test_pump_frames(5)
    send_window_event(HISTORY, "tab_individual")
    test_pump_frames(20)
    check(mission().id >= 0, "the mission of the preview, {mission().id}")
    check_no_log("city.cpp:466")
}
