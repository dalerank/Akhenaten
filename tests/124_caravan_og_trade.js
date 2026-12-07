// Trade caravan capacity: OG fixed 8 loads by default, 1600 flag raises it, remake roll only under
// gameplay_change_trader_random_capacity.
// Markers:
//   [test-marker] caravan_og_capacity_fixed_ok
//   [test-marker] caravan_capacity_1600_fixed_ok
//   [test-marker] caravan_remake_capacity_roll_ok

var __test124_og_ok = false
var __test124_1600_ok = false
var __test124_remake_ok = false

function test124_spawn_caravan() {
    return test_figure_create(FIGURE_TRADE_CARAVAN)
}

function test124_all_fixed(want) {
    city.figures.remove_figures(FIGURE_TRADE_CARAVAN)
    var i
    for (i = 0; i < 80; i++) {
        var fid = test124_spawn_caravan()
        var cap = __test_trader_capacity(fid)
        if (cap != want) {
            __log_info_native('[test:124] want capacity ' + want + ' got ' + cap)
            city.figures.remove_figures(FIGURE_TRADE_CARAVAN)
            return false
        }
    }
    city.figures.remove_figures(FIGURE_TRADE_CARAVAN)
    return true
}

function test124_restore_flags() {
    game_features.set('gameplay_change_trader_capacity_1600', false)
    game_features.set('gameplay_change_trader_random_capacity', false)
}

function run_test() {
    __log_info_native('[test:124] caravan og trade capacity')
    test_reload_city_session('data/default.map')

    test124_restore_flags()
    if (!test124_all_fixed(800)) {
        __test_signal_ready()
        return
    }
    __log_marker('caravan_og_capacity_fixed_ok')
    __test124_og_ok = true

    game_features.set('gameplay_change_trader_capacity_1600', true)
    var ok1600 = test124_all_fixed(1600)
    game_features.set('gameplay_change_trader_capacity_1600', false)
    if (!ok1600) {
        __test_signal_ready()
        return
    }
    __log_marker('caravan_capacity_1600_fixed_ok')
    __test124_1600_ok = true

    game_features.set('gameplay_change_trader_random_capacity', true)
    var max_seen = 0
    var min_seen = 9999
    var batch
    var i
    for (batch = 0; batch < 100; batch++) {
        for (i = 0; i < 50; i++) {
            var fid = test124_spawn_caravan()
            var cap = __test_trader_capacity(fid)
            if (cap < 0) { continue }
            if (cap > max_seen) { max_seen = cap }
            if (cap < min_seen) { min_seen = cap }
        }
        city.figures.remove_figures(FIGURE_TRADE_CARAVAN)
        if (max_seen == 800 && min_seen < 800) {
            break
        }
    }
    test124_restore_flags()
    if (min_seen < 100 || max_seen != 800 || min_seen >= 800) {
        __log_info_native('[test:124] remake roll want min in [100,800) max==800 got min='
            + min_seen + ' max=' + max_seen)
        __test_signal_ready()
        return
    }
    __log_marker('caravan_remake_capacity_roll_ok')
    __test124_remake_ok = true

    __test_signal_ready()
}

function check_valid() {
    if (!__test124_og_ok) {
        __log_info_native('[test:124] OG fixed capacity check failed')
        return false
    }
    if (!__test124_1600_ok) {
        __log_info_native('[test:124] 1600 fixed capacity check failed')
        return false
    }
    if (!__test124_remake_ok) {
        __log_info_native('[test:124] remake capacity roll check failed')
        return false
    }
    return true
}
