function test529_city(name) {
    return empire.get_city(__test_empire_city_id(name))
}

function test529_count_cities() {
    var n = 0
    for (var id = 0; id < 80; id++) {
        n += empire.get_city(id).in_use ? 1 : 0
    }
    return n
}

function test529_count_routes() {
    var n = 0
    for (var id = 0; id < 50; id++) {
        n += __empire_trade_route_num_points(id) > 0 ? 1 : 0
    }
    return n
}

function run_test() {
    var fails = 0
    function check(name, cond) {
        if (!cond) {
            log_info("FAIL: " + name)
            fails = fails + 1
        } else {
            log_info("ok: " + name)
        }
    }

    __game_load_mission(46, 1)
    check("events46", __test_events_count() == 6)
    check("cities46", test529_count_cities() == 22)
    check("routes46", test529_count_routes() == 3)
    check("46.surv", __win_criteria.survival_time.years == 7)
    check("46.enkomi", test529_city("Enkomi").in_use)
    check("46.timna", test529_city("Timna").in_use)
    check("46.migdol", test529_city("Migdol").in_use)

    __game_load_mission(47, 1)
    check("events47", __test_events_count() == 20)
    check("cities47", test529_count_cities() == 25)
    check("routes47", test529_count_routes() == 3)
    check("47.surv", __win_criteria.survival_time.years == 10)
    check("47.enkomi", test529_city("Enkomi").in_use)
    check("47.athens", test529_city("Athens").in_use)
    check("47.tanis", test529_city("Tanis").in_use)
    check("47.no_spill", __das_call('next_mission_id', 47) == -1)

    log_info("AC redefine smoke fails=" + fails)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("AC redefine smoke fails=0")
}
