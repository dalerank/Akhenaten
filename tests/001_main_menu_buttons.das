require tests/integral_test

// Clicks the main menu buttons (except `continue_game`, and `quit_game`, which would end the process) and checks
// that each opens its window. The last window stays open for the end screenshot.

struct Button {
    index : int
    window : string
}

let buttons = fixed_array(
    Button(index = 1, window = "window_player_selection"),
    Button(index = 2, window = "window_scenario_selection_free_play"),
    Button(index = 3, window = "records_window"),
    Button(index = 5, window = "mods_window"))

[export]
function run_test() {
    for (button, i in buttons, count()) {
        if (i > 0) {
            window_show_by_id("window_main_menu")
            test_pump_frames(5)
        }
        test_mouse_click(screen_width() / 2, screen_height() / 2 - 100 + 40 * button.index + 12)
        test_pump_frames(5)
        check_log("[test-marker] window_show:{button.window}")
    }
}
