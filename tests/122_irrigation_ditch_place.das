require tests/land

let DITCH = BuildingType.irrigation_ditch

[export]
function run_test() {
    start_city()
    let center = map_center()
    test_prepare_shoreline_patch(center, 6, 2)
    let inland = center - int2(0, 8)
    check_equal(test_placement(DITCH, inland), CAN_PLACE, "a ditch on dry land")
    check(test_planner_enter_build_mode(DITCH), "the build mode of a ditch")
    city_planner_construction_start(inland.x, inland.y)
    check(city_planner_in_progress(), "a ditch starts on dry land")
    test_planner_exit_build_mode()

    let from = center + int2(-2, -1)
    let to = center + int2(2, -1)
    let ditch <- tile_box(from, to)
    check(test_planner_enter_build_mode(DITCH), "the build mode of a ditch")
    check(find_build_route(RoutedMode.canals, tile_at(from)), "a ditch can start at {from}")
    city_planner_update(to.x, to.y)
    city_planner_construction_start(from.x, from.y)
    check(city_planner_in_progress(), "a ditch starts at the shore")
    city_planner_construction_update(to.x, to.y)
    check(city_planner_construction_update_items() >= 1, "tiles of the previewed ditch")
    check_terrain(ditch, TERRAIN_CANAL, "a previewed canal")
    city_planner_construction_finalize()
    test_planner_exit_build_mode()
    check_terrain(ditch, TERRAIN_CANAL, "a canal")
}
