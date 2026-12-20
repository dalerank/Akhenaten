// Mud tower OG model from Pharaoh_Model_*.txt: cost/damage by difficulty,
// laborers 6, fire 0, labor seeker threshold 51 (seek_labor limit in spawn_tower).

var __test160_ok = false

function test160_fail(msg) {
    __log_info_native('[test:160] FAIL: ' + msg)
    __test_signal_ready()
}

function run_test() {
    __log_info_native('[test:160] mud tower OG')

    var expected_cost = [30, 120, 150, 180, 225]
    var expected_damage = [3, 12, 15, 18, 22]
    for (var d = 0; d < 5; d++) {
        if (__test_building_dcy(BUILDING_MUD_TOWER, 'cost', d) != expected_cost[d]) {
            test160_fail('cost[' + d + '] expected ' + expected_cost[d] + ' got ' + __test_building_dcy(BUILDING_MUD_TOWER, 'cost', d))
            return
        }
        if (__test_building_dcy(BUILDING_MUD_TOWER, 'damage_risk', d) != expected_damage[d]) {
            test160_fail('damage_risk[' + d + '] expected ' + expected_damage[d] + ' got ' + __test_building_dcy(BUILDING_MUD_TOWER, 'damage_risk', d))
            return
        }
    }
    if (__test_building_dcy(BUILDING_MUD_TOWER, 'laborers', 0) != 6) {
        test160_fail('laborers expected 6 got ' + __test_building_dcy(BUILDING_MUD_TOWER, 'laborers', 0))
        return
    }
    if (__test_building_dcy(BUILDING_MUD_TOWER, 'fire_risk', 0) != 0) {
        test160_fail('fire_risk expected 0 got ' + __test_building_dcy(BUILDING_MUD_TOWER, 'fire_risk', 0))
        return
    }
    if (city.get_building_params_by_type(BUILDING_MUD_TOWER).min_houses_coverage != 51) {
        test160_fail('min_houses_coverage expected 51 got ' + city.get_building_params_by_type(BUILDING_MUD_TOWER).min_houses_coverage)
        return
    }
    __log_marker('test160_og_model')

    __test160_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test160_ok && __test_find_inlog('[test-marker] test160_og_model')
}
