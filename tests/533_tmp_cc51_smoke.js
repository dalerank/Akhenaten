function test533_city(name) {
    return empire.get_city(__test_empire_city_id(name))
}

function test533_sells(name, resource) {
    __test_city_set_trade(resource, TRADE_STATUS_IMPORT, 10000)
    return __test_empire_can_import_from(__test_empire_city_id(name), resource)
}

function test533_count_cities() {
    var n = 0
    for (var id = 0; id < 80; id++) {
        n += empire.get_city(id).in_use ? 1 : 0
    }
    return n
}

function test533_count_routes() {
    var n = 0
    for (var id = 0; id < 50; id++) {
        n += __empire_trade_route_num_points(id) > 0 ? 1 : 0
    }
    return n
}

function test533_start_message(name) {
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

    check("playable50", __das_call('mission_playable', 50))
    check("playable51", __das_call('mission_playable', 51))
    check("playable52", __das_call('mission_playable', 52))
    check("50.next51", __das_call('next_mission_id', 50) == 51)
    check("next52", __das_call('next_mission_id', 51) == 52)
    check("52.next_end", __das_call('next_mission_id', 52) == -1)

    __game_load_mission(51, 1)
    check("start_msg", test533_start_message("message_mission_cleopatra_alexandria"))
    check("events43", __test_events_count() == 43)
    check("cities19", test533_count_cities() == 19)
    check("routes13", test533_count_routes() == 13)

    check("ours_alex", test533_city("Alexandria").type == EMPIRE_CITY_OURS)
    check("rome_weapons", test533_sells("Rome", RESOURCE_WEAPONS))
    check("rome_sea", test533_city("Rome").is_sea_trade)
    check("enkomi_marble", test533_sells("Enkomi", RESOURCE_MARBLE))
    check("migdol_r0", test533_city("Migdol").route_id == 0)
    check("buhen_r0", test533_city("Buhen").route_id == 0)
    check("kyrene_r0", test533_city("Kyrene").route_id == 0)
    check("byblos_display", test533_city("Byblos").type == EMPIRE_CITY_FOREIGN)

    check("buildings_caesareum", __scenario_building_allowed(BUILDING_CAESAREUM))
    check("buildings_mausoleum", __scenario_building_allowed(BUILDING_MAUSOLEUM))
    check("no_library_mon", !__scenario_building_allowed(BUILDING_ALEXANDRIA_LIBRARY))
    check("no_pharos", !__scenario_building_allowed(BUILDING_PHAROS_LIGHTHOUSE))
    check("buildings_zoo", __scenario_building_allowed(BUILDING_ZOO))
    check("buildings_gold", __scenario_building_allowed(BUILDING_GOLD_MINE))
    check("no_water_lift", !__scenario_building_allowed(BUILDING_WATER_LIFT))
    check("no_academy", !__scenario_building_allowed(BUILDING_MILITARY_ACADEMY))
    check("no_warship", !__scenario_building_allowed(BUILDING_WARSHIP_WHARF))

    check("burial5", __scenario_burial_provisions_count() == 5)
    check("51.pop", __win_criteria.population.goal == 10000)
    check("51.mon", __win_criteria.monuments.goal == 24)
    check("51.year", scenario.start_year == -40)
    check("51.first", __scenario_monuments.first == 30)
    check("51.second", __scenario_monuments.second == 27)

    log_info("CC51 smoke fails=" + fails)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("CC51 smoke fails=0")
}
