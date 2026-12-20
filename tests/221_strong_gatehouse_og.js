// Strong gatehouse (BUILDING_GATEHOUSE / id 171): config cost/labor, size-2 footprint claims
// four GATEHOUSE tiles; gatehouses do not request tower sentries.

var __test221_ok = false

function test221_fail(msg) {
    __log_info_native('[test:221] FAIL: ' + msg)
    __test_signal_ready()
}

function run_test() {
    __log_info_native('[test:221] strong gatehouse OG')

    if (BUILDING_GATEHOUSE != 171) {
        test221_fail('BUILDING_GATEHOUSE id expected 171 got ' + BUILDING_GATEHOUSE)
        return
    }

    var expected_cost = [60, 90, 150, 250, 300]
    for (var d = 0; d < 5; d++) {
        if (__test_building_dcy(BUILDING_GATEHOUSE, 'cost', d) != expected_cost[d]) {
            test221_fail('cost[' + d + '] expected ' + expected_cost[d]
                + ' got ' + __test_building_dcy(BUILDING_GATEHOUSE, 'cost', d))
            return
        }
    }
    if (__test_building_dcy(BUILDING_GATEHOUSE, 'laborers', 0) != 9 || __test_building_dcy(BUILDING_GATEHOUSE, 'fire_risk', 0) != 0) {
        test221_fail('laborers/fire mismatch')
        return
    }
    if (__test_building_dcy(BUILDING_GATEHOUSE, 'damage_risk', 0) != 2) {
        test221_fail('damage_risk[0] expected 2 got ' + __test_building_dcy(BUILDING_GATEHOUSE, 'damage_risk', 0))
        return
    }
    __log_marker('test221_og_model')

    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    var gate_tiles = __test_gatehouse_place_2x2(BUILDING_GATEHOUSE, cx, cy)
    if (gate_tiles != 4) {
        test221_fail('2x2 footprint must claim 4 GATEHOUSE tiles, got ' + gate_tiles)
        return
    }
    __log_marker('test221_footprint_2x2')

    __test_tower_sentry_request_clear()
    var gid = __test_building_create(BUILDING_GATEHOUSE, cx + 8, cy)
    if (!gid) {
        test221_fail('gatehouse create failed')
        return
    }
    var b = city.get_building(gid)
    if (!b || b.type != BUILDING_GATEHOUSE) {
        test221_fail('created type expected BUILDING_GATEHOUSE got ' + (b ? b.type : 'null'))
        return
    }
    __test_building_set_workers(gid, 9)
    __test_building_force_road_access(gid)
    __test_buildings_generate_figures()
    if (__test_tower_sentry_request_get() != 0) {
        test221_fail('gatehouse must not request tower sentry, got ' + __test_tower_sentry_request_get())
        return
    }
    __log_marker('test221_gate_no_sentry')

    __test221_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test221_ok
        && __test_find_inlog('[test-marker] test221_og_model')
        && __test_find_inlog('[test-marker] test221_footprint_2x2')
        && __test_find_inlog('[test-marker] test221_gate_no_sentry')
}
