require tests/display

let SAVED_SIZE = "gameopt_display_size"

function wait_for_size(size : int2) : bool {
    return wait_for_window(100, 10, $() => is_windowed(size))
}

[export]
function run_test() {
    let start = window_size()
    toggle_fullscreen()
    check(wait_for_window(100, 10, $() => display_options_is_fullscreen()), "the full screen")
    toggle_fullscreen()
    check(wait_for_size(start), "the window after the full screen, {window_size()}, want {start}")

    let dragged = start - int2(96, 64)
    test_window_os_resize(dragged.x, dragged.y)
    wait_for_size(dragged)
    test_sleep_ms(200)
    check_equal(window_size(), dragged, "the window that the player dragged")
    check_equal(game_feature_get_point(SAVED_SIZE), dragged, "the saved size")

    apply_window_size(start)
    wait_for_size(start)
}
