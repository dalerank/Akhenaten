function test531_city(name) {
    return empire.get_city(__test_empire_city_id(name))
}

function test531_sells(name, resource) {
    __test_city_set_trade(resource, TRADE_STATUS_IMPORT, 10000)
    return __test_empire_can_import_from(__test_empire_city_id(name), resource)
}

function test531_count_cities() {
    var n = 0
    for (var id = 0; id < 80; id++) {
        n += empire.get_city(id).in_use ? 1 : 0
    }
    return n
}

function test531_count_routes() {
    var n = 0
    for (var id = 0; id < 50; id++) {
        n += __empire_trade_route_num_points(id) > 0 ? 1 : 0
    }
    return n
}

function test531_start_message(name) {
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
    check("playable49", __das_call('mission_playable', 49))
    check("48.next49", __das_call('next_mission_id', 48) == 49)
    check("next50", __das_call('next_mission_id', 49) == 50)

    __game_load_mission(49, 1)
    check("start_msg", test531_start_message("message_mission_ptolemy_alexandria"))
    check("events45", __test_events_count() == 45)
    check("cities18", test531_count_cities() == 18)
    check("routes14", test531_count_routes() == 14)

    check("ours_alex", test531_city("Alexandria").type == EMPIRE_CITY_OURS)
    check("enkomi_marble", test531_sells("Enkomi", RESOURCE_MARBLE))
    check("enkomi_sea", test531_city("Enkomi").is_sea_trade)
    check("knossos_r0", test531_city("Knossos").type == EMPIRE_CITY_FOREIGN && test531_city("Knossos").route_id == 0)
    check("migdol_r0", test531_city("Migdol").route_id == 0)
    check("waset_r0", test531_city("Waset").route_id == 0)
    check("on_r14", test531_city("On").type == EMPIRE_CITY_EGYPTIAN && test531_city("On").route_id == 14)
    check("bahariya_trade", test531_city("Bahariya Oasis").type == EMPIRE_CITY_FOREIGN_TRADING)

    check("buildings_library", __scenario_building_allowed(BUILDING_ALEXANDRIA_LIBRARY))
    check("buildings_pharos", __scenario_building_allowed(BUILDING_PHAROS_LIGHTHOUSE))
    check("buildings_zoo", __scenario_building_allowed(BUILDING_ZOO))
    check("buildings_gold", __scenario_building_allowed(BUILDING_GOLD_MINE))
    check("buildings_chariot", __scenario_building_allowed(BUILDING_CHARIOTS_WORKSHOP))
    check("buildings_senet", __scenario_building_allowed(BUILDING_SENET_HOUSE))
    check("no_water_lift", !__scenario_building_allowed(BUILDING_WATER_LIFT))
    check("no_academy", !__scenario_building_allowed(BUILDING_MILITARY_ACADEMY))
    check("no_warship", !__scenario_building_allowed(BUILDING_WARSHIP_WHARF))

    check("49.pop", __win_criteria.population.goal == 7000)
    check("49.mon", __win_criteria.monuments.goal == 28)
    check("49.year", scenario.start_year == -305)
    check("49.first", __scenario_monuments.first == 29)
    check("49.second", __scenario_monuments.second == 28)

    log_info("CC49 smoke fails=" + fails)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("CC49 smoke fails=0")
}
