require tests/land

[export]
function run_test() {
    start_city()
    let from = map_center()
    let to = from + int2(0, 5)
    drag_route(BuildingType.road, RoutedMode.road, from, to)
    check_terrain(tile_box(from, to), TERRAIN_ROAD, "a road")
}
