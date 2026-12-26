// A screen size change rebuilds the script windows. Display options sets defer_relayout so its unsaved state
// survives; that must hold while a popup is open over it too (the popup draws it underneath). Once both are
// closed the relayout runs.
// The state is the size the window was opened with: Cancel restores it. A rebuild counts the registered windows
// in the log.
// Markers:
//   [test-marker] t505_ok
//   [test-marker] t505_fail:<what>

var __t505_failed = false

function t505_fail(what) {
    __log_info_native('[test-marker] t505_fail:' + what)
    __t505_failed = true
}

function t505_rebuilds() {
    return __test_count_inlog('script windows')
}

function t505_width() {
    return __display_options_get_window_size().x
}

function t505_resize(w, h) {
    emit event_display_options_apply_resolution{ w: w, h: h }
    __test_process_events()
    // Past the relayout settle delay (300 ms).
    __test_sleep_ms(600)
}

function run_test() {
    var start = __display_options_get_window_size()

    window_show_by_id("display_options_window")
    __test_pump_frames(3)
    var rebuilds = t505_rebuilds()

    ui.show_ok("t801", "t801")
    __test_pump_frames(3)
    if (__game_window_get_id() != "window_popup_dialog_ok") {
        t505_fail('popup_not_on_top:' + __game_window_get_id())
    }

    t505_resize(start.x + 64, start.y + 48)
    __test_pump_frames(3)
    if (t505_width() != start.x + 64) {
        t505_fail('not_resized:' + t505_width())
    }
    if (t505_rebuilds() != rebuilds) {
        t505_fail('rebuilt_under_popup')
    }

    window_go_back()
    __test_pump_frames(3)
    emit display_options_window.go_back{ value: 0 }
    __test_process_events()
    __test_pump_frames(3)
    if (t505_width() != start.x) {
        t505_fail('cancel_lost_the_size:' + t505_width())
    }
    __test_sleep_ms(600)
    __test_pump_frames(3)
    if (t505_rebuilds() == rebuilds) {
        t505_fail('no_relayout_after_close')
    }

    if (!__t505_failed) {
        __log_info_native('[test-marker] t505_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return !__t505_failed && __test_find_inlog('[test-marker] t505_ok')
}
