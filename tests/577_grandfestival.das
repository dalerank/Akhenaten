require tests/integral_test

// A grand festival lets its god bless the city again with gameplay_change_grandfestival, not in OG.

function blessing_done_after_festival(feature : bool) : int {
    set_feature("gameplay_change_grandfestival", feature)
    test_set_god_blessing_done(God.god_ra, true)
    festival().planned_god = int(God.god_ra)
    festival().planned_size = int(FestivalType.grand)
    hold_festival()
    return test_god_blessing_done(God.god_ra)
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(1000000)
    camera_rotate_north()
    test_set_god_status(God.god_ra, 1)

    let center = map_center()
    for (x in range(-10, 11)) {
        map_terrain_add(center + int2(x, 0), TERRAIN_ROAD)
    }
    for (y in range(-2, 3)) {
        map_terrain_add(center + int2(2, y), TERRAIN_ROAD)
    }
    let square = test_building_place(BuildingType.festival_square, center - int2(0, 2))
    check_building_placed(square, BuildingType.festival_square)
    test_run_ticks(1)

    check_equal(blessing_done_after_festival(false), 1, "Ra has blessed the city, OG")
    check_equal(blessing_done_after_festival(true), 0, "Ra has blessed the city, with the feature")
}
