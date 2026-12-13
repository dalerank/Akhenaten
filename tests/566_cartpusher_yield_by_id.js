var ACTION_9_CARTPUSHER_DELIVERING_TO_WAREHOUSE_T566 = 9

var t566_ok = false

function t566_finish() {
    game_features.set('gameplay_change_cartpushers_yield_by_id', false)
    __test_signal_ready()
}

function t566_fail(msg) {
    __log_info_native('[test:566] FAIL: ' + msg)
    t566_finish()
}

function t566_road(x0, x1, y) {
    if (!test_planner_enter_build_mode(BUILDING_ROAD)) {
        return false
    }
    city_planner.update(x1, y)
    city_planner.construction_start(x0, y)
    city_planner.construction_update(x1, y)
    city_planner.construction_finalize()
    test_planner_exit_build_mode()
    __test_update_road_network()
    return __test_tile_road_network(__test_grid_offset_xy(x0, y)) > 0 && __test_tile_road_network(__test_grid_offset_xy(x1, y)) > 0
}

function t566_setup(feature_on, straw_state) {
    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    __scenario_building_allow(BUILDING_STORAGE_YARD, true)
    __scenario_building_allow(BUILDING_GRAIN_FARM, true)
    game_features.set('gameplay_change_cartpushers_yield_by_id', feature_on)

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
            terrain.add({ x: cx + dx, y: cy + dy }, TERRAIN_FLOODPLAIN)
        }
    }
    var farm = test_building_place(BUILDING_GRAIN_FARM, cx - 1, cy - 1)
    if (!farm || !t566_road(cx - 1, cx + 10, cy + 2)) {
        return null
    }
    var yard = test_building_place(BUILDING_STORAGE_YARD, cx + 4, cy - 1)
    if (!yard) {
        return null
    }
    __test_check_kingdome_access()
    __test_building_set_workers(yard, 6)
    __test_storage_yard_set_state(yard, RESOURCE_GRAIN, STORAGE_STATE_ACCEPT)
    __test_storage_yard_set_state(yard, RESOURCE_STRAW, straw_state)

    __building_farm_set_progress(farm, 1000)
    __test_farm_harvest_and_clear_osiris(farm)
    var grain = city.get_building(farm).get_figure(BUILDING_SLOT_CARTPUSHER)
    var straw = city.get_building(farm).get_figure(BUILDING_SLOT_CARTPUSHER_2)
    if (!grain || !grain.valid || !straw || !straw.valid || grain.id >= straw.id) {
        return null
    }
    return { yard: yard, grain: grain, straw: straw }
}

function t566_send(cart, yard) {
    cart.destination_building_id = yard
    __test_figure_set_action(cart.id, ACTION_9_CARTPUSHER_DELIVERING_TO_WAREHOUSE_T566)
}

function t566_waiting_straw(feature_on) {
    var s = t566_setup(feature_on, STORAGE_STATE_REFUSE)
    if (!s) {
        return 'waiting straw setup, feature=' + feature_on
    }
    t566_send(s.grain, s.yard)
    __test_run_ticks(1500)
    var grain = __test_yards_stored(RESOURCE_GRAIN)
    __log_info_native('[test:566] waiting straw feature=' + feature_on + ' yard_grain=' + grain
        + ' straw_action=' + __test_figure_get_action(s.straw.id))
    if (grain <= 0) {
        return 'grain cart frozen by the waiting straw cart, feature=' + feature_on
    }
    return ''
}

function t566_walking_pair(feature_on) {
    var s = t566_setup(feature_on, STORAGE_STATE_ACCEPT)
    if (!s) {
        return 'walking pair setup, feature=' + feature_on
    }
    t566_send(s.grain, s.yard)
    t566_send(s.straw, s.yard)
    var start = JSON.stringify(__figure_get_tile(s.grain.id))
    var grain_left = -1
    var straw_left = -1
    for (var t = 1; t <= 60; t++) {
        __test_run_ticks(1)
        if (grain_left < 0 && __figure_is_valid(s.grain.id) && JSON.stringify(__figure_get_tile(s.grain.id)) != start) {
            grain_left = t
        }
        if (straw_left < 0 && __figure_is_valid(s.straw.id) && JSON.stringify(__figure_get_tile(s.straw.id)) != start) {
            straw_left = t
        }
    }
    __test_run_ticks(1500)
    var grain = __test_yards_stored(RESOURCE_GRAIN)
    var straw = __test_yards_stored(RESOURCE_STRAW)
    __log_info_native('[test:566] walking pair feature=' + feature_on + ' grain_left=' + grain_left + ' straw_left=' + straw_left
        + ' yard_grain=' + grain + ' yard_straw=' + straw)
    if (grain <= 0 || straw <= 0) {
        return 'walking pair did not deliver, feature=' + feature_on
    }
    if (grain_left < 0 || straw_left < 0) {
        return 'walking pair did not leave the farm tile, feature=' + feature_on
    }
    if (feature_on && grain_left <= straw_left) {
        return 'lower-id walking cart did not yield'
    }
    if (!feature_on && grain_left != straw_left) {
        return 'carts must leave together with the option off'
    }
    return ''
}

function run_test() {
    __log_info_native('[test:566] cartpushers yield by id')
    var err = t566_waiting_straw(false) || t566_waiting_straw(true)
    if (err) {
        return t566_fail(err)
    }
    __log_marker('t566_waiting_cart_does_not_freeze')
    err = t566_walking_pair(false) || t566_walking_pair(true)
    if (err) {
        return t566_fail(err)
    }
    __log_marker('t566_walking_carts_yield')
    t566_ok = true
    __log_info_native('[test:566] PASS')
    t566_finish()
}

function check_valid() {
    return t566_ok
        && __test_find_inlog('[test-marker] t566_waiting_cart_does_not_freeze')
        && __test_find_inlog('[test-marker] t566_walking_carts_yield')
}
