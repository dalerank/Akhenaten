require tests/land

[export]
function run_test() {
    start_city()
    let center = map_center()
    test_prepare_terrain_patch(center, 8, TERRAIN_FLOODPLAIN)
    set_feature(FLOOD_BASINS, false)
    drag_build(BuildingType.dike, center, center)
    check(!map_terrain_is(center, TERRAIN_DIKE), "a dike without basins")

    set_feature(FLOOD_BASINS, true)
    let from = center - int2(4)
    let to = from + int2(0, 1)
    drag_route(BuildingType.dike, RoutedMode.dike, from, to)
    check_terrain(tile_box(from, to), TERRAIN_DIKE, "a dike")
    clear_and_undo(from, TERRAIN_DIKE, "the dike")
}
