// Wood cutter lumberjack spawn (das/buildings/wood_cutter.das):
// OG: worker % → max jacks 1/2/3; capacity (500-stored)/25; spawn needs reachable grown timber.
// Remake feature gameplay_change_wood_cutter_single_gatherer: max 1 + any TERRAIN_TREE gate.
// Markers:
//   [test-marker] test107_empty_yard_has_capacity
//   [test-marker] test107_full_staff_max_3
//   [test-marker] test107_half_staff_max_2
//   [test-marker] test107_remake_feature_caps_1
//   [test-marker] test107_full_stock_no_capacity
//   [test-marker] test107_spawn_figure_ran

var __test107_ok = false
var __test107_feat_prev = false

function test107_fail(msg) {
    game_features.gameplay_change_wood_cutter_single_gatherer = __test107_feat_prev
    __log_info_native('[test:107] FAIL: ' + msg)
    __test_signal_ready()
}

function test107_spawned(bid, workers) {
    city.figures.remove_figures(FIGURE_LUMBERJACK)
    __test_building_set_workers(bid, workers)
    __test_building_set_figure_spawn_delay(bid, 50)
    __map_trees_set_reachable(true)
    __test_building_call(bid, 'spawn_figure')
    return city.get_building(bid).get_figures_number(FIGURE_LUMBERJACK)
}

function run_test() {
    __log_info_native('[test:107] wood cutter lumberjack spawn (OG staffing)')
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)
    __test107_feat_prev = !!game_features.gameplay_change_wood_cutter_single_gatherer
    game_features.gameplay_change_wood_cutter_single_gatherer = false

    var bid = test_building_place(BUILDING_WOOD_CUTTERS, -1, -1)
    if (!bid) {
        return test107_fail('place failed')
    }

    __test_building_set_workers(bid, 8)
    var b = city.get_building(bid)
    b.has_road_access = true
    b.figure_spawn_delay = 0

    var spawned = test107_spawned(bid, 8)
    if (spawned != 3) {
        return test107_fail('full staff should send 3 lumberjacks, got ' + spawned)
    }
    __log_marker('test107_empty_yard_has_capacity')
    __log_marker('test107_full_staff_max_3')

    spawned = test107_spawned(bid, 4)
    if (spawned != 2) {
        return test107_fail('50% staff should send 2 lumberjacks, got ' + spawned)
    }
    __log_marker('test107_half_staff_max_2')

    game_features.gameplay_change_wood_cutter_single_gatherer = true
    var near = city.get_building(bid).tile
    terrain.add({ x: near.x + 2, y: near.y }, TERRAIN_ROAD)
    terrain.add({ x: near.x + 3, y: near.y }, TERRAIN_ROAD)
    terrain.add({ x: near.x + 4, y: near.y }, TERRAIN_TREE)
    __test_building_set_road_access(bid, near.x + 2, near.y)
    __test_map_routing_update_land()
    spawned = test107_spawned(bid, 8)
    if (spawned != 1) {
        return test107_fail('remake feature should cap at 1, got ' + spawned)
    }
    game_features.gameplay_change_wood_cutter_single_gatherer = false
    __log_marker('test107_remake_feature_caps_1')

    b.consume_resource(RESOURCE_TIMBER, -500)
    spawned = test107_spawned(bid, 8)
    if (spawned != 0) {
        return test107_fail('500 timber should fill spawn capacity, got ' + spawned)
    }
    __log_marker('test107_full_stock_no_capacity')

    b.consume_resource(RESOURCE_TIMBER, b.stored_resource(RESOURCE_TIMBER))
    // OG spawn gate uses the daily city flag, not a per-tick BFS.
    if (test107_spawned(bid, 8) < 1) {
        return test107_fail('spawn with trees_reachable should create lumberjacks')
    }
    __log_marker('test107_spawn_figure_ran')

    game_features.gameplay_change_wood_cutter_single_gatherer = __test107_feat_prev
    __test107_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test107_ok
        && __test_find_inlog('[test-marker] test107_empty_yard_has_capacity')
        && __test_find_inlog('[test-marker] test107_full_staff_max_3')
        && __test_find_inlog('[test-marker] test107_half_staff_max_2')
        && __test_find_inlog('[test-marker] test107_remake_feature_caps_1')
        && __test_find_inlog('[test-marker] test107_full_stock_no_capacity')
        && __test_find_inlog('[test-marker] test107_spawn_figure_ran')
}
