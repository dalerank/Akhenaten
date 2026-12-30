require tests/integral_test

let WINDOW = "window_scenario_selection"
let MISSIONS = "scenario_map_list"

function list_has(title : string) : bool {
    for (row in range(test_window_list_size(WINDOW, MISSIONS))) {
        if (test_window_list_draw_text(WINDOW, MISSIONS, row) == title) {
            return true
        }
    }
    return false
}

[export]
function run_test() {
    send_window_event("window_main_menu", "free_play")
    test_pump_frames(2)
    test_draw_frames(2)
    check(test_window_list_size(WINDOW, MISSIONS) >= 40, "the list has all missions")
    for (mission in fixed_array(10, 48, 52)) {
        check(list_has(mission_title(mission)), "the list has the mission {mission}, {mission_title(mission)}")
    }
}
