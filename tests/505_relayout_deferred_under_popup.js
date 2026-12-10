// A screen size change re-runs the ui_* scripts, which rebuilds their windows. Display options sets
// defer_relayout so its unsaved state survives; that must hold while a popup is open over it too (the
// popup draws it underneath). Once both are closed the relayout runs.
// display_options_snapshot is the window's script state: a re-run of its script resets it to 0x0.
// Markers:
//   [test-marker] t505_ok
//   [test-marker] t505_fail:<what>

var __t505_failed = false

function t505_fail(what) {
    __log_info_native('[test-marker] t505_fail:' + what)
    __t505_failed = true
}

function t505_snapshot_width() {
    return display_options_snapshot.window_size.x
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
    if (t505_snapshot_width() != start.x) {
        t505_fail('snapshot_init:' + t505_snapshot_width())
        __test_signal_ready()
        return
    }

    ui.show_ok("t801", "t801")
    __test_pump_frames(3)
    if (__game_window_get_id() != "window_popup_dialog_ok") {
        t505_fail('popup_not_on_top:' + __game_window_get_id())
    }

    t505_resize(start.x + 64, start.y + 48)
    if (t505_snapshot_width() != start.x) {
        t505_fail('rebuilt_under_popup:' + t505_snapshot_width())
    }

    window_go_back()
    window_go_back()
    __test_pump_frames(3)
    __test_sleep_ms(600)
    __test_pump_frames(3)
    if (t505_snapshot_width() != 0) {
        t505_fail('no_relayout_after_close:' + t505_snapshot_width())
    }

    t505_resize(start.x, start.y)

    if (!__t505_failed) {
        __log_info_native('[test-marker] t505_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return !__t505_failed && __test_find_inlog('[test-marker] t505_ok')
}
