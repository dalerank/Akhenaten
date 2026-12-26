// Statue OG: small statue costs from Pharaoh_Model_*.txt, the rotate key steps one 0..15 counter
// (variant = n % 4, facing = n / 4) starting at 0, and the site refuses floodplain and the map edge band.

var __test150_ok = false

function test150_fail(msg) {
    __log_info_native('[test:150] FAIL: ' + msg)
    test_planner_exit_build_mode()
    __test_signal_ready()
}

function test150_counter() {
    return city_planner.global_rotation * 4 + city_planner.building_variant
}

function run_test() {
    game_features.set('gameplay_change_statue_variants', false)
    game_features.set('gameplay_change_guild_statue_service', false)
    __log_info_native('[test:150] statue OG')
    var flags = ['gameplay_change_statue_variants', 'gameplay_change_guild_statue_service']
    for (var i = 0; i < flags.length; i++) {
        if (game_features.default(flags[i])) {
            test150_fail(flags[i] + ' must default OFF')
            return
        }
    }

    var og = [3, 10, 12, 14, 18]
    for (var c = 0; c < og.length; c++) {
        if (__test_building_dcy(BUILDING_SMALL_STATUE, 'cost', c) != og[c]) {
            test150_fail('small statue cost[' + c + '] expected ' + og[c] + ' got ' + __test_building_dcy(BUILDING_SMALL_STATUE, 'cost', c))
            return
        }
    }
    var mog = [12, 48, 60, 72, 90]
    for (var m = 0; m < mog.length; m++) {
        if (__test_building_dcy(BUILDING_MEDIUM_STATUE, 'cost', m) != mog[m]) {
            test150_fail('medium statue cost[' + m + '] expected ' + mog[m] + ' got ' + __test_building_dcy(BUILDING_MEDIUM_STATUE, 'cost', m))
            return
        }
    }
    __log_marker('test150_cost')

    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    if (!__scenario_building_allowed(BUILDING_SMALL_STATUE)) {
        __scenario_building_allow(BUILDING_SMALL_STATUE, true)
    }

    var tile = test_find_buildable_tile(BUILDING_SMALL_STATUE)
    if (!tile || !test_planner_enter_build_mode(BUILDING_SMALL_STATUE)) {
        test150_fail('enter build mode failed')
        return
    }
    city_planner.update(tile.x, tile.y)
    if (test150_counter() != 0) {
        test150_fail('OG statue must start at counter 0, got ' + test150_counter())
        return
    }
    for (var r = 1; r <= 17; r++) {
        emit event_rotate_building { value: 1 }
        __test_process_events()
        var expected = r % 16
        if (test150_counter() != expected) {
            test150_fail('after ' + r + ' rotations expected ' + expected + ' got ' + test150_counter())
            return
        }
    }
    __log_marker('test150_rotate_counter')

    city_planner.update(tile.x, tile.y)
    if (city_planner.can_be_placed() != CAN_PLACE) {
        test150_fail('clear site must be placeable')
        return
    }
    terrain.add(tile, TERRAIN_FLOODPLAIN)
    city_planner.update(tile.x, tile.y)
    var on_flood = city_planner.can_be_placed()
    terrain.remove(tile, TERRAIN_FLOODPLAIN)
    if (on_flood == CAN_PLACE) {
        test150_fail('floodplain must refuse a statue')
        return
    }
    __log_marker('test150_floodplain')

    city_planner.update(1, 1)
    if (city_planner.can_be_placed() == CAN_PLACE) {
        test150_fail('map edge band must refuse a statue')
        return
    }
    __log_marker('test150_edge')

    test_planner_exit_build_mode()
    __test150_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test150_ok
        && __test_find_inlog('[test-marker] test150_cost')
        && __test_find_inlog('[test-marker] test150_rotate_counter')
        && __test_find_inlog('[test-marker] test150_floodplain')
        && __test_find_inlog('[test-marker] test150_edge')
}
