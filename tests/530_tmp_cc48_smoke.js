function test530_city(name) {
    return empire.get_city(__test_empire_city_id(name))
}

function test530_sells(name, resource) {
    __test_city_set_trade(resource, TRADE_STATUS_IMPORT, 10000)
    return __test_empire_can_import_from(__test_empire_city_id(name), resource)
}

function test530_count_cities() {
    var n = 0
    for (var id = 0; id < 80; id++) {
        n += empire.get_city(id).in_use ? 1 : 0
    }
    return n
}

function test530_count_routes() {
    var n = 0
    for (var id = 0; id < 50; id++) {
        n += __empire_trade_route_num_points(id) > 0 ? 1 : 0
    }
    return n
}

function test530_start_message(name) {
    __test_process_events()
    var uid = __lang_get_message_uid(name)
    for (var i = 0; i < __city_message_count(); i++) {
        if (__city_message_mm_text_id(i) == uid) {
            return true
        }
    }
    return false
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

    check("playable48", __das_call('mission_playable', 48))
    check("next49", __das_call('next_mission_id', 48) == 49)

    __game_load_mission(48, 1)
    check("start_msg", test530_start_message("message_mission_alexandria_2"))
    check("events40", __test_events_count() == 40)
    check("cities19", test530_count_cities() == 19)
    check("routes13", test530_count_routes() == 13)

    check("ours_alex", test530_city("Alexandria").type == EMPIRE_CITY_OURS)
    check("byblos_open", test530_city("Byblos").is_open)
    check("byblos_oil", test530_sells("Byblos", RESOURCE_OIL))
    check("knossos_r0", test530_city("Knossos").type == EMPIRE_CITY_FOREIGN && test530_city("Knossos").route_id == 0)
    check("bubastis_r0", test530_city("Bubastis").route_id == 0)
    check("tyre_r0", test530_city("Tyre").route_id == 0)
    check("migdol_r0", test530_city("Migdol").route_id == 0)
    check("waset_r0", test530_city("Waset").route_id == 0)
    check("on_r14", test530_city("On").type == EMPIRE_CITY_EGYPTIAN && test530_city("On").route_id == 14)
    check("bahariya_r6", test530_city("Bahariya Oasis").route_id == 6)

    check("route1_sea", __empire_trade_route_num_points(1) > 0 && test530_city("Byblos").is_sea_trade)
    check("route14_on", __empire_trade_route_num_points(14) > 0)
    check("no_orphan15", __empire_trade_route_num_points(15) == 0)

    check("buildings_mausoleum", __scenario_building_allowed(BUILDING_MAUSOLEUM))
    check("no_library_mon", !__scenario_building_allowed(BUILDING_ALEXANDRIA_LIBRARY))
    check("no_pharos", !__scenario_building_allowed(BUILDING_PHAROS_LIGHTHOUSE))

    check("48.pop", __win_criteria.population.goal == 4000)
    check("48.mon", __win_criteria.monuments.enabled == true && __win_criteria.monuments.goal == 14)
    check("48.year", scenario.start_year == -331)
    check("48.first", __scenario_monuments.first == 25)
    check("48.second", __scenario_monuments.second == 0)
    check("maus_weight", __das_call("monument_weight", BUILDING_MAUSOLEUM) == 5)
    check("maus_covers_goal", __das_call("monument_rating_of", __das_call("monument_weight", BUILDING_MAUSOLEUM), 0) >= 14)

    log_info("CC48 smoke fails=" + fails)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("CC48 smoke fails=0")
}
