require tests/military

// The ghost of a fort covers the 3x3 fort and its 4x4 parade ground; only blocked tiles are red, without money all are.

let FORT = BuildingType.fort_infantry
let FOOTPRINT = 9 + 16

function check_ghost(tile : int2; state, red : int; what : string) {
    test_planner_enter_build_mode(FORT)
    city_planner().global_rotation = 0
    city_planner_update(tile.x, tile.y)
    check_equal(city_planner_can_be_placed(), state, "the state {what}")
    check_equal(test_planner_preview_red_tiles(), red, "red tiles {what}")
    test_planner_exit_build_mode()
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(50000)
    allow_building(FORT)
    allow_building(BuildingType.fort_ground)
    check(city().max_forts >= 6, "forts of a city, {city().max_forts}")

    let tile = test_find_buildable_tile(FORT)
    check(tile.x >= 0, "there is a place for a fort")
    check_ghost(tile, CAN_PLACE, 0, "on clear ground")
    let road = tile + int2(4, 0)
    map_terrain_add(road, TERRAIN_ROAD)
    check_ghost(tile, CAN_NOT_PLACE, 1, "with a road on the parade ground")
    map_terrain_remove(road, TERRAIN_ROAD)

    test_set_treasury(-5000)
    check_ghost(tile, CAN_NOT_PLACE, FOOTPRINT, "without money")
    test_set_treasury(50000)
    check(test_building_place(FORT, tile) != 0, "the fort is placed")
}
