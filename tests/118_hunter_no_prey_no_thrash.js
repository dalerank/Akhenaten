// Hunter with no reachable prey must not thrash RECALCULATE every frame.
// OG figure_hunter_action: LOOK_FOR_PREY without prey walks home (RETURN_HOME) and leaves there.

var __test118_ok = false

function run_test() {
    __log_info_native('[test:118] hunter no-prey no thrash')
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    var tile = { x: 20, y: 20 }
    var bid = __test_building_create(BUILDING_HUNTING_LODGE, tile.x, tile.y)
    if (!bid) {
        __log_info_native('[test:118] lodge create failed')
        __test_signal_ready()
        return
    }

    var hunter = test_figure_create(FIGURE_OSTRICH_HUNTER, tile.x + 2, tile.y)
    if (!hunter) {
        __log_info_native('[test:118] hunter create failed')
        __test_signal_ready()
        return
    }

    test_figure_set_home(hunter, bid)
    __test_figure_set_action(hunter, ACTION_8_RECALCULATE)

    var flips = 0
    var prev = __figure_get_action_state(hunter)
    var saw_return = false

    for (var i = 0; i < 40; i++) {
        __test_pump_frames(1)
        if (!__figure_is_valid(hunter)) {
            saw_return = true
            break
        }
        var a = __figure_get_action_state(hunter)
        if (a == ACTION_19_OSTRICH_HUNTER_RETURN_HOME) {
            saw_return = true
        }
        if (a != prev && (a == ACTION_8_RECALCULATE || prev == ACTION_8_RECALCULATE)) {
            flips++
        }
        prev = a
    }

    // Thrash would be ~1 flip/frame (~40). Healthy roam/pause is far fewer.
    if (flips > 20 || !saw_return) {
        __log_info_native('[test:118] FAIL: action flips=' + flips
            + ' last=' + prev + ' return=' + saw_return)
        __test_signal_ready()
        return
    }

    __log_marker('test118_hunter_no_prey_stable')
    __test118_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test118_ok
        && __test_find_inlog('[test-marker] test118_hunter_no_prey_stable')
}
