module display shared public

require tests/integral_test public

function window_size() : int2 {
    return display_options_get_window_size()
}

function is_windowed(size : int2) : bool {
    return !display_options_is_fullscreen() && window_size() == size
}

function apply_window_size(size : int2) {
    emit(event_display_options_apply_resolution(w = size.x, h = size.y))
    test_process_events()
}

function toggle_fullscreen() {
    emit(event_app_toggle_fullscreen(value = 0))
}

function wait_for_window(tries, step_ms : int; ready : block<() : bool>) : bool {
    for (_ in range(tries)) {
        test_process_events()
        if (invoke(ready)) {
            return true
        }
        test_sleep_ms(step_ms)
    }
    return invoke(ready)
}
