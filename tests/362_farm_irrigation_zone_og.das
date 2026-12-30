require tests/land

let WIDE_RANGE = "gameplay_change_irrigation_range_5x5"

function check_zone(farm : int; stamp : int2; want : bool) {
    let corner = building_tile(farm)
    for (tile in tile_box(corner - int2(3), corner + int2(5))) {
        map_terrain_remove(tile, TERRAIN_IRRIGATION_RANGE)
    }
    map_terrain_add(corner + stamp, TERRAIN_IRRIGATION_RANGE)
    check_equal(building_farm_is_irrigated(farm), want, "irrigation of the farm by the tile at {stamp}")
}

[export]
function run_test() {
    start_city()
    test_prepare_terrain_patch(map_center(), 8, TERRAIN_FLOODPLAIN)
    let farm = create_building(BuildingType.grain_farm, map_center())
    set_feature(WIDE_RANGE, false)
    check_zone(farm, int2(2, 2), true)
    check_zone(farm, int2(-1, -1), false)
    check_zone(farm, int2(3, 1), false)
    set_feature(WIDE_RANGE, true)
    check_zone(farm, int2(-1, -1), true)
    check_zone(farm, int2(-2, 2), true)
    check_zone(farm, int2(3, 1), false)
}
