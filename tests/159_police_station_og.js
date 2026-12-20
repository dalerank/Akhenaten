// Police station OG model from Pharaoh_Model_*.txt: cost/fire by difficulty, damage_risk 0.
// Spawn delays 0/1/3/7/15 stay on figure_spawn_timer (architect/firehouse family).

var __test159_ok = false

function test159_fail(msg) {
    __log_info_native('[test:159] FAIL: ' + msg)
    __test_signal_ready()
}

function run_test() {
    __log_info_native('[test:159] police station OG model')
    test_reload_city_session('data/default.map')

    var expected_cost = [6, 24, 30, 36, 45]
    var expected_fire = [2, 8, 10, 12, 15]
    for (var d = 0; d < 5; d++) {
        if (__test_building_dcy(BUILDING_POLICE_STATION, 'cost', d) != expected_cost[d]) {
            test159_fail('cost[' + d + '] expected ' + expected_cost[d] + ' got ' + __test_building_dcy(BUILDING_POLICE_STATION, 'cost', d))
            return
        }
        if (__test_building_dcy(BUILDING_POLICE_STATION, 'fire_risk', d) != expected_fire[d]) {
            test159_fail('fire_risk[' + d + '] expected ' + expected_fire[d] + ' got ' + __test_building_dcy(BUILDING_POLICE_STATION, 'fire_risk', d))
            return
        }
    }
    if (__test_building_dcy(BUILDING_POLICE_STATION, 'damage_risk', 0) != 0) {
        test159_fail('damage_risk must be 0, got ' + __test_building_dcy(BUILDING_POLICE_STATION, 'damage_risk', 0))
        return
    }
    if (__test_building_dcy(BUILDING_POLICE_STATION, 'laborers', 0) != 6) {
        test159_fail('laborers expected 6 got ' + __test_building_dcy(BUILDING_POLICE_STATION, 'laborers', 0))
        return
    }
    __log_marker('test159_og_model')

    __test159_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test159_ok
        && __test_find_inlog('[test-marker] test159_og_model')
}
