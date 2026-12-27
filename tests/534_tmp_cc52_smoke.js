function test534_city(name) {
    return empire.get_city(__test_empire_city_id(name))
}

function test534_count_cities() {
    var n = 0
    for (var id = 0; id < 80; id++) {
        n += empire.get_city(id).in_use ? 1 : 0
    }
    return n
}

function test534_count_routes() {
    var n = 0
    for (var id = 0; id < 50; id++) {
        n += __empire_trade_route_num_points(id) > 0 ? 1 : 0
    }
    return n
}

function test534_start_message(name) {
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

    check("playable52", __das_call('mission_playable', 52))
    check("next_end", __das_call('next_mission_id', 52) == -1)

    __game_load_mission(52, 1)
    check("start_msg", test534_start_message("message_mission_actium"))
    check("events20", __test_events_count() == 20)
    check("cities13", test534_count_cities() == 13)
    check("routes4", test534_count_routes() == 4)

    check("ours_actium", test534_city("Actium").type == EMPIRE_CITY_OURS)
    check("athens_trade", test534_city("Athens").is_sea_trade)
    check("alex_pharaoh", test534_city("Alexandria").type == EMPIRE_CITY_PHARAOH_TRADING)
    check("waset_r0", test534_city("Waset").route_id == 0)

    check("temp_warship", __scenario_building_allowed(BUILDING_WARSHIP_WHARF))
    check("buildings_transport", __scenario_building_allowed(BUILDING_TRANSPORT_WHARF))
    check("no_granary", !__scenario_building_allowed(BUILDING_GRANARY))
    check("no_water_supply", !__scenario_building_allowed(BUILDING_WATER_SUPPLY))

    check("invasions2", __test_invasion_event_amount(12) == 19 && __test_invasion_event_amount(17) == 40)

    check("52.pop", __win_criteria.population.goal == 1000)
    check("52.kingdom", __win_criteria.kingdom.goal == 50)
    check("52.survival", __win_criteria.survival_time.enabled == true && __win_criteria.survival_time.years == 6)
    check("52.mon_off", __win_criteria.monuments.enabled == false)
    check("52.year", scenario.start_year == -35)
    check("52.first", __scenario_monuments.first == 0)

    log_info("CC52 smoke fails=" + fails)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("CC52 smoke fails=0")
}
