// The house info panel names a nearby building that drags desirability down. Houses of the same or a
// higher level never count (OG: only lower-level houses and non-house buildings), even though every low
// house has a negative desirability of its own.
// Markers:
//   [test-marker] t538_ok
//   [test-marker] t538_fail:<what>

var __t538_failed = false

function t538_fail(what) {
    __log_info_native('[test-marker] t538_fail:' + what)
    __t538_failed = true
}

function t538_serve(house) {
    house.has_water_access = 1
    house.has_well_access = 1
    house.water_supply = 1
    house.entertainment = 100
    house.bazaar_access = 1
    house.fancy_bazaar_access = 1
    house.education = 3
    house.num_gods = 3
    house.dentist = 100
    house.magistrate = 100
    house.health = 100
    for (var i = 0; i < 4; i++) {
        house.set_food(i, 100)
        house.set_inv(i, 20)
    }
    house.current_desirability = house.model.evolve_desirability - 1
}

function t538_reason_next_to(name, neighbour_type, x, y) {
    var house = __test_building_create(BUILDING_HOUSE_MEAGER_SHANTY, x, y)
    var neighbour = __test_building_create(neighbour_type, x + 1, y)
    if (!house || !neighbour) {
        t538_fail(name + ':place')
        return ""
    }
    __test_house_set_population(house, 5)
    t538_serve(city.get_house(house))
    __test_show_tile_info(house)
    __test_pump_frames(3)
    var reason = __test_info_ui_text('evolve_reason')
    window_go_back()
    __test_pump_frames(2)
    __log_info_native('[test:538] ' + name + ' reason=' + reason)
    return reason
}

function run_test() {
    if (!test_reload_city_session('data/default.map')) {
        t538_fail('map_load')
        __test_signal_ready()
        return
    }

    var x = ((__scenario_map.width / 2) | 0) - 20
    var y = (__scenario_map.height / 2) | 0

    var low = __loc("#cannot_evolve_cause_low_desirability")
    var same = t538_reason_next_to('same_level', BUILDING_HOUSE_MEAGER_SHANTY, x, y)
    if (same != low) {
        t538_fail('same_level:' + same)
    }
    var higher = t538_reason_next_to('higher_level', BUILDING_HOUSE_COMMON_SHANTY, x + 15, y)
    if (higher != low) {
        t538_fail('higher_level:' + higher)
    }
    var lower = t538_reason_next_to('lower_level', BUILDING_HOUSE_STURDY_HUT, x + 30, y)
    if (lower.indexOf(__loc(41, BUILDING_HOUSE_STURDY_HUT)) < 0) {
        t538_fail('lower_level:' + lower)
    }

    test_reload_city_session('data/default.map')
    if (!__t538_failed) {
        __log_info_native('[test-marker] t538_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return !__t538_failed && __test_find_inlog('[test-marker] t538_ok')
}
