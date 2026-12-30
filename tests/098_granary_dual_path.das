require tests/integral_test

let SITE = int2(-10, -10)

function lay_roads(from, to : int2) {
    for (y in range(from.y, to.y + 1)) {
        for (x in range(from.x, to.x + 1)) {
            map_terrain_add(int2(x, y), TERRAIN_ROAD)
        }
    }
}

function clear_roads(from, to : int2) {
    for (y in range(from.y, to.y + 1)) {
        for (x in range(from.x, to.x + 1)) {
            map_terrain_remove(int2(x, y), TERRAIN_ROAD)
        }
    }
}

[export]
function run_test() {
    test_ensure_city_session()
    let tile = map_center() + SITE
    let granary = create_building(BuildingType.granary, tile)
    clear_roads(tile + int2(-10, -2), tile + int2(10, 5))
    lay_roads(tile + int2(-1, 0), tile + int2(-1, 3))
    lay_roads(tile + int2(-8, 1), tile + int2(-2, 2))
    lay_roads(tile + int2(4, 0), tile + int2(4, 3))
    lay_roads(tile + int2(5, 1), tile + int2(7, 2))
    test_update_road_network()
    test_check_kingdome_access()
    check(building_at(granary).has_road_access, "the granary has a road")

    let west_tile = test_grid_offset_xy(tile.x - 3, tile.y + 1)
    let east_tile = test_grid_offset_xy(tile.x + 5, tile.y + 1)
    let west = test_tile_road_network(west_tile)
    let east = test_tile_road_network(east_tile)
    check(west > 0 && east > 0 && west != east, "two road networks, {west} and {east}")
    check_equal(test_granary_touches_network(granary, west), 1, "the granary is on the western network")
    check_equal(test_granary_touches_network(granary, east), 1, "the granary is on the eastern network")

    let east_end = test_granary_access_on_network(granary, east, east_tile)
    check(east_end >= 0, "the way from the east has an end")
    check_equal(test_tile_road_network(east_end), east, "the network where the way from the east ends")
    check_not_equal(east_end, test_building_road_access_tile(granary), "the end of the way from the east")
    check_equal(test_granary_access_on_network(granary, east, east_tile), east_end, "the end of the same way again")
    let west_end = test_granary_access_on_network(granary, west, west_tile)
    check(west_end >= 0, "the way from the west has an end")
    check_equal(test_tile_road_network(west_end), west, "the network where the way from the west ends")
}
