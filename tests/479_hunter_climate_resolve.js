// Hunting lodge default hunter type by climate / prey points (AH3).
// Markers:
//   [test-marker] hunter_climate_resolve_ok

var __test479_ok = false
var __test479_bid = 0

// e_climate: CENTRAL=0, NORTHERN=1, DESERT=2
var CLIMATE_CENTRAL = 0
var CLIMATE_NORTHERN = 1
var CLIMATE_DESERT = 2

function test479_fail(msg) {
    __log_info_native('[test:479] FAIL: ' + msg)
    // Always reload — climate/prey mutations must not leak into later tests.
    test_reload_city_session('data/default.map')
    __test_signal_ready()
}

function test479_hunter_type() {
    var types = [FIGURE_BIRDS_HUNTER, FIGURE_ANTELOPE_HUNTER, FIGURE_OSTRICH_HUNTER]
    for (var i = 0; i < types.length; i++) {
        city.figures.remove_figures(types[i])
    }
    __test_building_set_figure_spawn_delay(__test479_bid, 9)
    __test_hunting_lodge_spawn_figure(__test479_bid)
    for (i = 0; i < types.length; i++) {
        if (city.get_building(__test479_bid).get_figures_number(types[i]) > 0) {
            return types[i]
        }
    }
    return FIGURE_NONE
}

function run_test() {
    __log_info_native('[test:479] hunting lodge climate → hunter type')
    test_reload_city_session('data/default.map')
    __test479_bid = test_building_place(BUILDING_HUNTING_LODGE, -1, -1)
    if (!__test479_bid) {
        test479_fail('lodge place failed')
        return
    }
    __test_building_set_workers(__test479_bid, 6)
    __test_building_force_road_access(__test479_bid)

    // Prey points present: climate prey → hunter.
    __test_set_scenario_prey_point(0, 20, 20)

    __test_set_scenario_climate(CLIMATE_CENTRAL)
    if (test479_hunter_type() != FIGURE_BIRDS_HUNTER) {
        test479_fail('Central+prey → birds hunter, got '
            + test479_hunter_type())
        return
    }

    __test_set_scenario_climate(CLIMATE_DESERT)
    if (test479_hunter_type() != FIGURE_OSTRICH_HUNTER) {
        test479_fail('Desert+prey → ostrich hunter, got '
            + test479_hunter_type())
        return
    }

    __test_set_scenario_climate(CLIMATE_NORTHERN)
    if (test479_hunter_type() != FIGURE_ANTELOPE_HUNTER) {
        test479_fail('Northern+prey → antelope hunter, got '
            + test479_hunter_type())
        return
    }

    // Legacy (no prey points): Central → antelope; Northern crocodile → ostrich interim.
    __test_clear_scenario_prey_points()

    __test_set_scenario_climate(CLIMATE_CENTRAL)
    if (test479_hunter_type() != FIGURE_ANTELOPE_HUNTER) {
        test479_fail('Central+legacy → antelope hunter, got '
            + test479_hunter_type())
        return
    }

    __test_set_scenario_climate(CLIMATE_NORTHERN)
    if (test479_hunter_type() != FIGURE_OSTRICH_HUNTER) {
        test479_fail('Northern+legacy → ostrich interim, got '
            + test479_hunter_type())
        return
    }

    // Reload so prey-point / climate mutations do not leak into later tests.
    test_reload_city_session('data/default.map')
    __log_marker('hunter_climate_resolve_ok')
    __test479_ok = true
    __log_info_native('[test:479] PASS')
    __test_signal_ready()
}

function check_valid() {
    if (!__test479_ok) {
        __log_info_native('[test:479] run_test did not complete')
        return false
    }
    if (!__test_find_inlog('[test-marker] hunter_climate_resolve_ok')) {
        __log_info_native('[test:479] missing marker: hunter_climate_resolve_ok')
        return false
    }
    return true
}
