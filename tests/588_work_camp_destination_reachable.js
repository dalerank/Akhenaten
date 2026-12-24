// Enhanced work camp destination-at-spawn: the labourer goes to the farm it can walk to.
// Farm A is nearer but its road is cut off from the camp road; farm B is reachable.
// The camp used to send the labourer to A, which lost its route at the camp exit and vanished.
// Marker: [test-marker] work_camp_destination_reachable:<farm id>

function test588_fail(msg) {
    __log_info_native('[test:588] FAIL: ' + msg)
    __test_signal_ready()
}

function test588_make_farm(x, y) {
    for (var dy = 0; dy < 3; dy++) {
        for (var dx = 0; dx < 3; dx++) {
            terrain.add({ x: x + dx, y: y + dy }, TERRAIN_FLOODPLAIN)
        }
    }
    return __test_building_create(BUILDING_GRAIN_FARM, x, y)
}

function test588_road(x, y) {
    terrain.add({ x: x, y: y }, TERRAIN_ROAD)
}

function run_test() {
    __log_info_native('[test:588] work camp destination at spawn skips unreachable farm')
    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    game_features.set('gameplay_change_work_camp_destination_at_spawn', true)
    game_features.set('gameplay_change_work_camp_one_worker_per_month', false)

    if (!__scenario_building_allowed(BUILDING_WORK_CAMP)) {
        __scenario_building_allow(BUILDING_WORK_CAMP, true)
    }

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0

    var camp = test_building_place(BUILDING_WORK_CAMP, cx, cy)
    if (!camp) {
        return test588_fail('place work camp')
    }
    var farm_a = test588_make_farm(cx - 8, cy + 6)
    var farm_b = test588_make_farm(cx + 10, cy + 4)
    if (!farm_a || !farm_b) {
        return test588_fail('create farms')
    }

    for (var x = cx - 1; x <= cx + 12; x++) {
        test588_road(x, cy + 2)
    }
    test588_road(cx + 11, cy + 3)
    test588_road(cx - 7, cy + 5)
    __test_update_road_network()

    __test_building_set_road_access(camp, cx, cy + 2)
    __test_building_set_workers(camp, 20)
    city.get_building(camp).spawned_worker_this_month = 0

    __test_building_road_access_set_stale(farm_a)
    __test_building_set_road_access(farm_a, cx - 7, cy + 5)
    __test_building_road_access_set_stale(farm_b)
    __test_building_set_road_access(farm_b, cx + 11, cy + 3)

    city.floods.state = FLOOD_STATE_FARMABLE
    if (!city.get_farm(farm_a).requested_workers() || !city.get_farm(farm_b).requested_workers()) {
        return test588_fail('farms do not request workers')
    }

    __test_building_set_houses_covered(camp, 300)
    var fid = 0
    for (var i = 0; i < 40 && !fid; i++) {
        __test_building_call(camp, 'spawn_figure')
        fid = __test_building_figure_id(camp, BUILDING_SLOT_SERVICE) | 0
    }
    if (!fid) {
        return test588_fail('no labourer spawned')
    }

    var dest = __figure_get_destination_building_id(fid) | 0
    __log_info_native('[test:588] farm_a=' + farm_a + ' farm_b=' + farm_b + ' dest=' + dest)
    if (dest != farm_b) {
        return test588_fail('labourer sent to ' + dest + ', want reachable farm ' + farm_b)
    }

    __log_marker('work_camp_destination_reachable:' + dest)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] work_camp_destination_reachable:')
}
