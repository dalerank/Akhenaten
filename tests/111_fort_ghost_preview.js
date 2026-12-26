// Fort ghost (forts.das, shared by charioteers/infantry/archers): the 3x3 fort and the 4x4 parade ground.
// Markers:
//   [test-marker] test111_max_forts
//   [test-marker] test111_clear_site
//   [test-marker] test111_blocked_ground
//   [test-marker] test111_out_of_money_blocks
//   [test-marker] test111_place_ok

var __test111_ok = false
var TEST111_FOOTPRINT = 9 + 16

function test111_fail(msg) {
    __log_info_native('[test:111] FAIL: ' + msg)
    test_planner_exit_build_mode()
    __test_signal_ready()
}

function test111_preview(tile) {
    test_planner_enter_build_mode(BUILDING_FORT_INFANTRY)
    city_planner.global_rotation = 0
    city_planner.update(tile.x, tile.y)
    var result = { state: city_planner.can_be_placed(), red: __test_planner_preview_red_tiles() }
    test_planner_exit_build_mode()
    return result
}

function run_test() {
    __log_info_native('[test:111] fort ghost preview')
    test_reload_city_session('data/default.map')
    __test_set_treasury(50000)
    if (!__scenario_building_allowed(BUILDING_FORT_INFANTRY)) {
        __scenario_building_allow(BUILDING_FORT_INFANTRY, true)
    }
    if (!__scenario_building_allowed(BUILDING_FORT_GROUND)) {
        __scenario_building_allow(BUILDING_FORT_GROUND, true)
    }

    if ((city.max_forts | 0) < 6) {
        return test111_fail('max_forts=' + city.max_forts)
    }
    __log_marker('test111_max_forts')

    var tile = test_find_buildable_tile(BUILDING_FORT_INFANTRY)
    if (!tile) {
        return test111_fail('no buildable tile')
    }

    var clear = test111_preview(tile)
    if (clear.state != CAN_PLACE || clear.red != 0) {
        return test111_fail('clear site state=' + clear.state + ' red=' + clear.red)
    }
    __log_marker('test111_clear_site')

    var road = { x: tile.x + 4, y: tile.y }
    terrain.add(road, TERRAIN_ROAD)
    var ground = test111_preview(tile)
    terrain.remove(road, TERRAIN_ROAD)
    if (ground.state != CAN_NOT_PLACE || ground.red != 1) {
        return test111_fail('road on the parade ground state=' + ground.state + ' red=' + ground.red)
    }
    __log_marker('test111_blocked_ground')

    __test_set_treasury(-5000)
    var broke = test111_preview(tile)
    __test_set_treasury(50000)
    if (broke.red != TEST111_FOOTPRINT) {
        return test111_fail('out of money should fully block, red=' + broke.red)
    }
    __log_marker('test111_out_of_money_blocks')

    var bid = test_building_place(BUILDING_FORT_INFANTRY, tile.x, tile.y)
    if (!bid) {
        return test111_fail('place fort')
    }
    __log_marker('test111_place_ok')

    __test111_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test111_ok
        && __test_find_inlog('[test-marker] test111_max_forts')
        && __test_find_inlog('[test-marker] test111_clear_site')
        && __test_find_inlog('[test-marker] test111_blocked_ground')
        && __test_find_inlog('[test-marker] test111_out_of_money_blocks')
        && __test_find_inlog('[test-marker] test111_place_ok')
}
