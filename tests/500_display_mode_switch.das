require tests/display

let OPTIONS = "display_options_window"
let FULLSCREEN_SIZE = "gameopt_fullscreen_resolution"

function wait_for_fullscreen() : bool {
    return wait_for_window(40, 50, $() => display_options_is_fullscreen())
}

function wait_for_size(size : int2) : bool {
    return wait_for_window(40, 50, $() => is_windowed(size))
}

function check_screen(when : string) {
    let scale = display_options_get_scale()
    let want = (display_options_get_resolution() * 100 + int2(scale - 1)) / scale
    check(abs(screen_width() - want.x) <= 1, "the width of the screen {when}: {screen_width()}, want {want.x}")
    check(abs(screen_height() - want.y) <= 1, "the height of the screen {when}: {screen_height()}, want {want.y}")
}

function check_cancel(start, picked : int2) {
    let fullscreen_size = game_feature_get_point(FULLSCREEN_SIZE)
    window_show_by_id(OPTIONS)
    test_pump_frames(3)
    display_options_set_fullscreen_resolution(start.x, start.y)
    apply_window_size(start)
    check(wait_for_size(start), "the size changes in the options")
    toggle_fullscreen()
    check(wait_for_fullscreen(), "the full screen in the options")
    send_window_event(OPTIONS, "go_back")
    check(wait_for_size(picked), "the window after Cancel, {window_size()}, want {picked}")
    check_equal(game_feature_get_point(FULLSCREEN_SIZE), fullscreen_size, "the size of the full screen after Cancel")
}

[export]
function run_test() {
    let start = window_size()
    check(!display_options_is_fullscreen(), "the game starts in a window")
    toggle_fullscreen()
    check(wait_for_fullscreen(), "the full screen")
    check_screen("in the full screen")
    toggle_fullscreen()
    check(wait_for_size(start), "the window after the full screen, {window_size()}, want {start}")
    check_screen("in the window")

    let picked = start + int2(64, 48)
    apply_window_size(picked)
    check(wait_for_size(picked), "the picked size, {window_size()}, want {picked}")
    check_screen("in the picked size")
    check_cancel(start, picked)

    apply_window_size(start)
    wait_for_size(start)
}
