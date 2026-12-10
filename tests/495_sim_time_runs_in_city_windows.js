// The simulation clock runs only while a city window (or the build/overlay menu over it) is current:
// an open advisor stops the day, going back to the city starts it again.
// Markers:
//   [test-marker] t495_city_runs
//   [test-marker] t495_advisor_stops
//   [test-marker] t495_build_menu_runs
//   [test-marker] t495_city_runs_again

var __t495_ok = false

function t495_fail(msg) {
    __log_info_native('[test:495] FAIL: ' + msg)
    game.paused = false
    ui.window_city_show()
    __test_signal_ready()
}

function t495_ticks_over(frames) {
    var before = __game_simtime_absolute_tick(true)
    __test_pump_frames(frames)
    return __game_simtime_absolute_tick(true) - before
}

function run_test() {
    __log_info_native('[test:495] sim time runs in city windows')
    test_ensure_city_session('data/default.map')
    game.paused = false
    ui.window_city_show()
    __test_pump_frames(3)

    var ran = t495_ticks_over(10)
    if (ran <= 0) {
        return t495_fail('city window ran ' + ran + ' ticks')
    }
    __log_marker('t495_city_runs')

    city.set_advisor_available(ADVISOR_LABOR, 1)
    if (!window_advisors_show_advisor(ADVISOR_LABOR)) {
        return t495_fail('labor advisor did not open')
    }
    __test_pump_frames(2)
    ran = t495_ticks_over(10)
    if (ran != 0) {
        return t495_fail('advisor window ran ' + ran + ' ticks, window ' + __game_window_get_id())
    }
    __log_marker('t495_advisor_stops')

    ui.window_city_show()
    __test_pump_frames(2)
    window_show_by_id('build_menu_widget')
    __test_pump_frames(2)
    if (!ui.window_is('build_menu_widget')) {
        return t495_fail('build menu did not open')
    }
    ran = t495_ticks_over(10)
    if (ran <= 0) {
        return t495_fail('build menu ran ' + ran + ' ticks')
    }
    __log_marker('t495_build_menu_runs')

    window_go_back()
    __test_pump_frames(2)
    ran = t495_ticks_over(10)
    if (ran <= 0) {
        return t495_fail('city after build menu ran ' + ran + ' ticks')
    }
    __log_marker('t495_city_runs_again')

    __t495_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __t495_ok
        && __test_find_inlog('[test-marker] t495_city_runs')
        && __test_find_inlog('[test-marker] t495_advisor_stops')
        && __test_find_inlog('[test-marker] t495_build_menu_runs')
        && __test_find_inlog('[test-marker] t495_city_runs_again')
}
