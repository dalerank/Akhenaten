require tests/display

let OPTIONS = "display_options_window"
let SETTLE_MS = 600

function rebuilds() : int {
    return test_count_inlog("script windows")
}

function settle() {
    test_sleep_ms(SETTLE_MS)
    test_pump_frames(3)
}

[export]
function run_test() {
    let start = window_size()
    window_show_by_id(OPTIONS)
    test_pump_frames(3)
    let before = rebuilds()
    ui_dialog_show_ok("t505", "t505")
    test_pump_frames(3)
    check(ui_window_is("window_popup_dialog_ok"), "the popup is over the options")

    apply_window_size(start + int2(64, 48))
    settle()
    check_equal(window_size().x, start.x + 64, "the width of the window")
    check_equal(rebuilds(), before, "the windows built under the popup")

    window_go_back()
    test_pump_frames(3)
    send_window_event(OPTIONS, "go_back")
    test_process_events()
    check_equal(window_size().x, start.x, "the width of the window after Cancel")
    settle()
    check(rebuilds() > before, "the windows are built after the options are closed")
}
