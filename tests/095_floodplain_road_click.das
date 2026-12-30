require tests/land

[export]
function run_test() {
    start_city()
    let tile = map_center()
    test_prepare_terrain_patch(tile, 6, TERRAIN_FLOODPLAIN)
    check(map_terrain_is(tile, TERRAIN_FLOODPLAIN) && !map_terrain_is(tile, TERRAIN_WATER), "a dry floodplain at {tile}")
    drag_route(BuildingType.road, RoutedMode.road, tile, tile)
    check(map_terrain_is(tile, TERRAIN_ROAD), "a road on the floodplain")
}
