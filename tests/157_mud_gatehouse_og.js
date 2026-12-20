// Mud gatehouse OG: Pharaoh_Model cost/damage by difficulty; size-2 footprint claims
// four GATEHOUSE tiles (road pair + flanking sides); gatehouses do not request tower
// sentries (towers do).

var __test157_ok = false

function test157_fail(msg) {
    __log_info_native('[test:157] FAIL: ' + msg)
    __test_signal_ready()
}

function run_test() {
    __log_info_native('[test:157] mud gatehouse OG')

    var expected_cost = [50, 200, 250, 300, 375]
    var expected_damage = [3, 12, 15, 18, 22]
    for (var d = 0; d < 5; d++) {
        if (__test_building_dcy(BUILDING_MUD_GATEHOUSE, 'cost', d) != expected_cost[d]) {
            test157_fail('cost[' + d + '] expected ' + expected_cost[d] + ' got ' + __test_building_dcy(BUILDING_MUD_GATEHOUSE, 'cost', d))
            return
        }
        if (__test_building_dcy(BUILDING_MUD_GATEHOUSE, 'damage_risk', d) != expected_damage[d]) {
            test157_fail('damage_risk[' + d + '] expected ' + expected_damage[d] + ' got ' + __test_building_dcy(BUILDING_MUD_GATEHOUSE, 'damage_risk', d))
            return
        }
    }
    if (__test_building_dcy(BUILDING_MUD_GATEHOUSE, 'laborers', 0) != 3 || __test_building_dcy(BUILDING_MUD_GATEHOUSE, 'fire_risk', 0) != 0) {
        test157_fail('laborers/fire mismatch')
        return
    }
    __log_marker('test157_og_model')

    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    var gate_tiles = __test_mud_gatehouse_place_2x2(cx, cy)
    if (gate_tiles != 4) {
        test157_fail('2x2 footprint must claim 4 GATEHOUSE tiles, got ' + gate_tiles)
        return
    }
    __log_marker('test157_footprint_2x2')

    __test_tower_sentry_request_clear()
    var gid = __test_building_create(BUILDING_MUD_GATEHOUSE, cx + 8, cy)
    if (!gid) {
        test157_fail('gatehouse create failed')
        return
    }
    __test_building_set_workers(gid, 3)
    __test_building_force_road_access(gid)
    __test_buildings_generate_figures()
    if (__test_tower_sentry_request_get() != 0) {
        test157_fail('gatehouse must not request tower sentry, got ' + __test_tower_sentry_request_get())
        return
    }
    __log_marker('test157_gate_no_sentry')

    __test157_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test157_ok
        && __test_find_inlog('[test-marker] test157_og_model')
        && __test_find_inlog('[test-marker] test157_footprint_2x2')
        && __test_find_inlog('[test-marker] test157_gate_no_sentry')
}
