// BUILDING_DOCK: trade ship slot, workers→play_animation,
// wait/work ambient switch (OG draw_dock_anim).
// Markers:
//   [test-marker] dock_og_trade_ship_ok
//   [test-marker] dock_og_anim_workers_ok
//   [test-marker] dock_og_anim_wait_work_ok

var __test167_ok = false

function test167_fail(msg) {
    __log_info_native('[test:167] ' + msg)
    __test_signal_ready()
}

function test167_anim_kind(key) {
    if (!key) {
        return ''
    }
    if (key.indexOf('wait') == 0) {
        return 'wait'
    }
    if (key.indexOf('work') == 0) {
        return 'work'
    }
    if (key == 'none') {
        return 'none'
    }
    return key
}

function run_test() {
    __log_info_native('[test:167] dock og trade ship / ambient')
    test_ensure_city_session('data/default.map')
    __test_set_treasury(500000)

    if (!__scenario_building_allowed(BUILDING_DOCK)) {
        __scenario_building_allow(BUILDING_DOCK, true)
    }

    var bid = __test_building_create(BUILDING_DOCK, -1, -1)
    if (!bid) {
        return test167_fail('dock create failed')
    }

    if (__test_dock_trade_ship(bid) != 0) {
        return test167_fail('fresh dock should have no trade ship')
    }

    var ship = test_figure_create(FIGURE_TRADE_SHIP)
    if (!ship) {
        return test167_fail('trade ship create failed')
    }
    __test_dock_set_trade_ship(bid, ship)
    if (__test_dock_trade_ship(bid) != ship) {
        return test167_fail('trade_ship assign failed got ' + __test_dock_trade_ship(bid))
    }
    __log_marker('dock_og_trade_ship_ok')

    var dock = city.get_building(bid)
    __test_building_set_workers(bid, 0)
    dock.play_animation = true
    __test_building_call(bid, 'update_animation')
    if (dock.play_animation) {
        return test167_fail('0 workers should clear play_animation')
    }

    __test_building_set_workers(bid, 12)
    dock.play_animation = false
    __test_building_call(bid, 'update_animation')
    if (!dock.play_animation) {
        return test167_fail('staffed dock should set play_animation')
    }
    __log_marker('dock_og_anim_workers_ok')

    // Ambient: no moored ship → wait_*; moored → work_*
    var states = [
        [ACTION_111_TRADE_SHIP_GOING_TO_DOCK, 'wait'],
        [ACTION_112_TRADE_SHIP_MOORED, 'work'],
        [ACTION_115_TRADE_SHIP_LEAVING, 'wait']
    ]
    for (var i = 0; i < states.length; i++) {
        __test_figure_set_action(ship, states[i][0])
        __test_building_call(bid, 'update_graphic')
        var key = __test_building_anim_key(bid)
        if (test167_anim_kind(key) != states[i][1]) {
            return test167_fail('ship action ' + states[i][0] + ' want ' + states[i][1] + '_*, got ' + key)
        }
    }
    __log_marker('dock_og_anim_wait_work_ok')

    __test167_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test167_ok
        && __test_find_inlog('[test-marker] dock_og_trade_ship_ok')
        && __test_find_inlog('[test-marker] dock_og_anim_workers_ok')
        && __test_find_inlog('[test-marker] dock_og_anim_wait_work_ok')
}
