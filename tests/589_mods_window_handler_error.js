// Mods window: String.prototype.repeat exists (the tester's mods_window_update died on ".".repeat), and a
// handler that fails is logged and dropped while the other handlers keep running.
// Markers:
//   [test-marker] mods_window_handler_error_ok

[es=(mods_window, ui_draw_foreground)]
function t589_mods_window_draw_failing(window) {
    if (!t589_armed) {
        return
    }
    t589_failing_calls++
    t589_dots = '.'.repeat(3)
    t589_function_that_is_gone()
}

[es=(mods_window, ui_draw_foreground)]
function t589_mods_window_draw_counter(window) {
    if (t589_armed) {
        t589_frames++
    }
}

var t589_armed = false
var t589_failing_calls = 0
var t589_frames = 0
var t589_dots = ''

function t589_fail(msg) {
    __log_info_native('[test:589] FAIL: ' + msg)
}

function run_test() {
    __test_js_hotreload_handlers_stack_ok(1)
    window_show_by_id('mods_window')
    __test_pump_frames(2)
    t589_armed = true
    __test_pump_frames(5)
    t589_armed = false
    window_show_by_id('window_main_menu')
    __test_pump_frames(2)

    if (t589_dots !== '...') {
        t589_fail('String.prototype.repeat gave "' + t589_dots + '", other handler frames ' + t589_frames)
    } else if (t589_failing_calls != 1) {
        t589_fail('failing handler called ' + t589_failing_calls + ' times, want 1')
    } else if (t589_frames < 4) {
        t589_fail('other mods window handler ran in ' + t589_frames + ' of 5 frames')
    } else {
        __log_marker('mods_window_handler_error_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] mods_window_handler_error_ok')
        && __test_find_inlog('JS handler t589_mods_window_draw_failing of ')
}
