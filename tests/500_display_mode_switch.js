// Display options apply live: fullscreen <-> windowed, a picked resolution resizes the window, and Cancel
// puts back the window mode and both sizes the window was opened with.
// Markers:
//   [test-marker] t500_ok
//   [test-marker] t500_fail:<what>

var __t500_failed = false

function t500_fail(what) {
    __log_info_native('[test-marker] t500_fail:' + what)
    __t500_failed = true
}

function t500_wait(pred) {
    for (var i = 0; i < 40; i++) {
        __test_process_events()
        if (pred()) {
            return true
        }
        __test_sleep_ms(50)
    }
    return pred()
}

function t500_state() {
    var s = __display_options_get_window_size()
    var o = game_features.gameopt_display_size
    return s.x + 'x' + s.y + ' fs=' + __display_options_is_fullscreen() + ' saved=' + o.x + 'x' + o.y
}

function t500_window_is(w, h) {
    var s = __display_options_get_window_size()
    return s.x == w && s.y == h
}

// The game renders at the window size divided by the interface scale.
function t500_screen_follows_window() {
    var s = __display_options_get_resolution()
    var scale = __display_options_get_scale()
    return Math.abs(sw(0) - Math.ceil(s.x * 100 / scale)) <= 1 && Math.abs(sh(0) - Math.ceil(s.y * 100 / scale)) <= 1
}

function t500_toggle() {
    emit event_app_toggle_fullscreen{ value: 0 }
}

function run_test() {
    var start = __display_options_get_window_size()
    __log_info_native('[test:500] start ' + start.x + 'x' + start.y + ' fs=' + __display_options_is_fullscreen())
    if (__display_options_is_fullscreen()) {
        t500_fail('starts_fullscreen')
        __test_signal_ready()
        return
    }

    t500_toggle()
    if (!t500_wait(function() { return __display_options_is_fullscreen() })) {
        t500_fail('enter_fullscreen')
    } else if (!t500_screen_follows_window()) {
        t500_fail('fullscreen_screen_size')
    }

    t500_toggle()
    if (!t500_wait(function() { return !__display_options_is_fullscreen() && t500_window_is(start.x, start.y) })) {
        t500_fail('leave_fullscreen:' + t500_state())
    } else if (!t500_screen_follows_window()) {
        t500_fail('windowed_screen_size')
    }

    var picked = { x: start.x + 64, y: start.y + 48 }
    emit event_display_options_apply_resolution{ w: picked.x, h: picked.y }
    if (!t500_wait(function() { return t500_window_is(picked.x, picked.y) })) {
        t500_fail('apply_resolution')
    } else if (!t500_screen_follows_window()) {
        t500_fail('resolution_screen_size')
    }

    // Cancel: open the window, change mode and sizes live, then go back through its Cancel handler.
    var fs_res = game_features.gameopt_fullscreen_resolution
    var orig_fs_res = { x: fs_res.x, y: fs_res.y }
    window_show_by_id("display_options_window")
    __test_pump_frames(3)
    __display_options_set_fullscreen_resolution(start.x, start.y)
    emit event_display_options_apply_resolution{ w: start.x, h: start.y }
    t500_wait(function() { return t500_window_is(start.x, start.y) })
    t500_toggle()
    t500_wait(function() { return __display_options_is_fullscreen() })

    emit display_options_window.go_back{ value: 0 }
    __test_pump_frames(3)
    if (!t500_wait(function() { return !__display_options_is_fullscreen() && t500_window_is(picked.x, picked.y) })) {
        var s = __display_options_get_window_size()
        t500_fail('cancel_restore:' + s.x + 'x' + s.y + ' fs=' + __display_options_is_fullscreen())
    }
    fs_res = game_features.gameopt_fullscreen_resolution
    if (fs_res.x != orig_fs_res.x || fs_res.y != orig_fs_res.y) {
        t500_fail('cancel_fullscreen_resolution:' + fs_res.x + 'x' + fs_res.y)
    }

    emit event_display_options_apply_resolution{ w: start.x, h: start.y }
    t500_wait(function() { return t500_window_is(start.x, start.y) })

    if (!__t500_failed) {
        __log_info_native('[test-marker] t500_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return !__t500_failed && __test_find_inlog('[test-marker] t500_ok')
}
