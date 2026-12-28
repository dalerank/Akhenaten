// Magistrate OG service and walk (service.c:661, walkers.c law_walker_action with is_constable 0): crime within 2
// tiles drops by the courthouse reduction (500) but not below the base of the house level, inhabited houses within 2 tiles get courthouse access 96 (empty
// ones and other buildings do not), min_max_seen is the highest crime seen and no houses count. The walker goes
// created -> roaming 640 -> returning to a road near home -> entering -> gone.

var __test423_ok = false
var TEST423_CRUDE_HUT_CRIME_BASE = [1, 22, 25, 35, 35]

function test423_fail(msg) {
    __log_info_native('[test:423] FAIL: ' + msg)
    __test_signal_ready()
}

function test423_courthouse() {
    var bid = test_building_place(BUILDING_COURTHOUSE, -1, -1)
    if (!bid) {
        return 0
    }
    var bt = __building_tile(bid)
    for (var dx = -3; dx < 7; dx++) {
        terrain.add({ x: bt.x + dx, y: bt.y + 3 }, TERRAIN_ROAD)
    }
    __test_update_road_network()
    __test_building_set_road_access(bid, bt.x, bt.y + 3)
    __test_building_set_workers(bid, 10)
    return bid
}

function test423_spawn(bid) {
    city.figures.remove_figures(FIGURE_MAGISTRATE)
    __test_figures_update()
    city.get_building(bid).figure_spawn_delay = 0
    __test_building_spawn_figure(bid)
    return __test_building_figure_id(bid, 0)
}

function test423_service(bid) {
    var fid = test423_spawn(bid)
    if (!fid) {
        test423_fail('no magistrate spawned')
        return false
    }
    var mt = __figure_get_tile(fid)
    var near_id = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, mt.x + 1, mt.y + 1)
    var empty_id = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, mt.x - 1, mt.y + 1)
    var far_id = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, mt.x + 1, mt.y + 4)
    if (!near_id || !empty_id || !far_id) {
        test423_fail('house create failed')
        return false
    }
    __test_house_set_population(near_id, 10)
    __test_house_set_population(far_id, 10)
    var base = TEST423_CRUDE_HUT_CRIME_BASE[__game_difficulty()]
    city.get_house(near_id).crime_risk = 160
    city.get_house(empty_id).crime_risk = 170
    city.get_house(far_id).crime_risk = 40
    city.get_house(near_id).magistrate = 0
    city.get_house(empty_id).magistrate = 0
    city.get_house(far_id).magistrate = 0

    var houses = __test_figure_provide_service(fid)
    if (houses != 0) {
        test423_fail('OG magistrate counts no houses, got ' + houses)
        return false
    }
    if (city.get_house(near_id).crime_risk != base || city.get_house(empty_id).crime_risk != base) {
        test423_fail('crime within 2 tiles must drop by 500 to the house base ' + base)
        return false
    }
    if (city.get_house(far_id).crime_risk != 40) {
        test423_fail('crime 4 tiles away must stay 40, got ' + city.get_house(far_id).crime_risk)
        return false
    }
    if (city.get_figure(fid).min_max_seen != 170) {
        test423_fail('min_max_seen must be the highest crime seen (170), got ' + city.get_figure(fid).min_max_seen)
        return false
    }
    if (city.get_house(near_id).magistrate != 96) {
        test423_fail('inhabited house near the magistrate must get access 96, got ' + city.get_house(near_id).magistrate)
        return false
    }
    if (city.get_house(empty_id).magistrate != 0) {
        test423_fail('empty house must not get courthouse access, got ' + city.get_house(empty_id).magistrate)
        return false
    }
    if (city.get_house(far_id).magistrate != 0) {
        test423_fail('house 4 tiles away must not get courthouse access')
        return false
    }
    __test_figure_provide_service(fid)
    if (city.get_figure(fid).min_max_seen != base) {
        test423_fail('min_max_seen is set each pass (OG), got ' + city.get_figure(fid).min_max_seen)
        return false
    }
    __log_marker('test423_coverage')
    return true
}

function test423_walk(bid) {
    var fid = test423_spawn(bid)
    if (!fid || __figure_get_action_state(fid) != 70) {
        test423_fail('magistrate expected in ACTION_70')
        return false
    }

    var returned_at = -1
    var entered = false
    var gone = false
    for (var t = 1; t <= 2000; t++) {
        __test_figure_action_perform(fid)
        if (!__figure_is_valid(fid) || __figure_get_type(fid) != FIGURE_MAGISTRATE) {
            gone = true
            break
        }
        var st = __figure_get_action_state(fid)
        if (t == 1 && st != 72) {
            test423_fail('created magistrate must start roaming on the first tick, state ' + st)
            return false
        }
        if (st == 74 || st == 75) {
            test423_fail('OG magistrate never heads for a fort, state ' + st)
            return false
        }
        if (st == 73 && returned_at < 0) {
            returned_at = t
        }
        if (st == 71) {
            entered = true
        }
    }
    if (returned_at != 641) {
        test423_fail('OG law walker roams 640 ticks before returning, returned at tick ' + returned_at)
        return false
    }
    if (!entered || !gone) {
        test423_fail('magistrate must enter the courthouse and disappear (entered ' + entered + ', gone ' + gone + ')')
        return false
    }
    __log_marker('test423_walk')
    return true
}

function run_test() {
    __log_info_native('[test:423] magistrate service OG')
    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)

    var bid = test423_courthouse()
    if (!bid) {
        test423_fail('courthouse place failed')
        return
    }
    if (!test423_service(bid) || !test423_walk(bid)) {
        return
    }

    __test423_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test423_ok
        && __test_find_inlog('[test-marker] test423_coverage')
        && __test_find_inlog('[test-marker] test423_walk')
}
