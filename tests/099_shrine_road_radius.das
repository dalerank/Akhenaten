require tests/integral_test

let SHRINE = BuildingType.shrine_ra
let CLEARED = 12

function add_road(tile : int2) {
    map_terrain_add(tile, TERRAIN_ROAD)
    test_update_road_network()
}

function check_shrine(tile : int2; warnings : int; what : string) {
    test_construction_warnings_reset()
    check_building_placed(test_building_place(SHRINE, tile), SHRINE)
    test_process_events()
    check_equal(test_construction_warning_count("#shrines_near_road_required"), warnings, "warnings of a shrine {what}")
    check_equal(test_construction_warning_count("#needs_road_access"), 0, "general warnings {what}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    check_equal(test_building_type_hover_road_access(SHRINE), 0, "a shrine shows the road next to it")
    check_equal(test_building_type_ghost_road_access(SHRINE), 0, "the ghost of a shrine shows the road next to it")
    let center = map_center()
    for (y in range(-CLEARED, CLEARED + 1)) {
        for (x in range(-CLEARED, CLEARED + 1)) {
            map_terrain_remove(center + int2(x, y), TERRAIN_ROAD)
        }
    }
    test_update_road_network()
    check_shrine(center, 1, "without a road")

    let two_tiles = center + int2(8, 0)
    add_road(two_tiles + int2(2, 0))
    check_shrine(two_tiles, 0, "two tiles from a road")

    let adjacent = center - int2(8, 0)
    add_road(adjacent + int2(1, 0))
    check_shrine(adjacent, 0, "next to a road")

    let blocked = center + int2(0, 6)
    add_road(blocked + int2(2, 0))
    check(test_building_place(BuildingType.roadblock, blocked + int2(2, 0)) != 0, "the roadblock is placed")
    check_shrine(blocked, 1, "two tiles from a roadblock")
}
