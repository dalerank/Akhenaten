require tests/integral_test

let WINDOW = "window_scenario_selection_custom"

[export]
function run_test() {
    check_equal(mission_title(-1), "No title", "the title without a mission")
    test_reload_city_session()
    window_show_by_id(WINDOW)
    test_pump_frames(2)
    send_window_event(WINDOW, "click_item", "Unreliant")
    let title = game_file_exists("Maps/Unreliant.map") ? "Unreliant" : "default"
    check_equal(test_window_ui_text(WINDOW, "side_mission_title"), title, "the title of the map")
}
