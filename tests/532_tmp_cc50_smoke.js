function test532_city(name) {
    return empire.get_city(__test_empire_city_id(name))
}

function test532_sells(name, resource) {
    __test_city_set_trade(resource, TRADE_STATUS_IMPORT, 10000)
    return __test_empire_can_import_from(__test_empire_city_id(name), resource)
}

function test532_count_cities() {
    var n = 0
    for (var id = 0; id < 80; id++) {
        n += empire.get_city(id).in_use ? 1 : 0
    }
    return n
}

function test532_count_routes() {
    var n = 0
    for (var id = 0; id < 50; id++) {
        n += __empire_trade_route_num_points(id) > 0 ? 1 : 0
    }
    return n
}

function test532_start_message(name) {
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

    check("playable49", __das_call('mission_playable', 49))
    check("playable50", __das_call('mission_playable', 50))
    check("49.next50", __das_call('next_mission_id', 49) == 50)
    check("next51", __das_call('next_mission_id', 50) == 51)

    __game_load_mission(50, 1)
    check("start_msg", test532_start_message("message_mission_maritis"))
    check("events25", __test_events_count() == 25)
    check("cities7", test532_count_cities() == 7)
    check("routes6", test532_count_routes() == 6)

    check("ours_maritis", test532_city("Maritis").type == EMPIRE_CITY_OURS)
    check("alex_no_trade", test532_city("Alexandria").type == EMPIRE_CITY_PHARAOH)
    check("gaza_display", test532_city("Gaza").type == EMPIRE_CITY_FOREIGN)
    check("tyre_sea", test532_city("Tyre").is_sea_trade)
    check("migdol_weapons", test532_sells("Migdol", RESOURCE_WEAPONS))

    var fired = 0
    for (var e = 0; e < __test_events_count(); e++) {
        fired += __test_event_trigger(e) == EVENT_TRIGGER_ALREADY_FIRED ? 1 : 0
    }
    check("already_fired4", fired == 4)
    var empty_slots = [3, 4, 13]
    for (var s = 0; s < empty_slots.length; s++) {
        check("invasions_are_raids " + empty_slots[s], __test_invasion_event_amount(empty_slots[s]) == 0)
    }

    check("buildings_fort", __scenario_building_allowed(BUILDING_FORT_INFANTRY))
    check("buildings_zoo", __scenario_building_allowed(BUILDING_ZOO))
    check("no_library", !__scenario_building_allowed(BUILDING_ALEXANDRIA_LIBRARY))
    check("no_pharos", !__scenario_building_allowed(BUILDING_PHAROS_LIGHTHOUSE))
    check("no_caesareum", !__scenario_building_allowed(BUILDING_CAESAREUM))
    check("no_mausoleum", !__scenario_building_allowed(BUILDING_MAUSOLEUM))
    check("no_warship", !__scenario_building_allowed(BUILDING_WARSHIP_WHARF))
    check("no_recruiter", !__scenario_building_allowed(BUILDING_RECRUITER))

    check("50.pop", __win_criteria.population.goal == 1000)
    check("50.mon_off", __win_criteria.monuments.enabled == false)
    check("50.survival", __win_criteria.survival_time.enabled == true && __win_criteria.survival_time.years == 7)
    check("50.year", scenario.start_year == -50)
    check("50.first", __scenario_monuments.first == 0)
    check("50.second", __scenario_monuments.second == 0)
    check("50.alt_predator", scenario.alt_predator_type == true)

    log_info("CC50 smoke fails=" + fails)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("CC50 smoke fails=0")
}
