require tests/industry

let SINGLE = "gameplay_change_wood_cutter_single_gatherer"
let TIMBER = 25

function finds_timber(road, tree : int2) : bool {
    let scout = create_figure(FigureType.lumberjack, road)
    let found = figure_at(scout).find_resource_tile(Resource.timber)
    return found.x == tree.x && found.y == tree.y
}

function check_return_home(yard : int; road : int2) {
    let before = building_at(yard).stored_resource(Resource.timber)
    let jack = create_figure(FigureType.lumberjack, road)
    test_figure_set_home(jack, yard)
    test_figure_set_action(jack, int(LumberjackAction.return_home))
    for (_ in range(64)) {
        if (is_alive(jack)) {
            test_figure_action_perform(jack)
        }
    }
    check_equal(building_at(yard).stored_resource(Resource.timber) - before, TIMBER, "timber brought home")
    check(!is_alive(jack), "the lumberjack is gone after the delivery")
}

[export]
function run_test() {
    set_feature(SINGLE, false)
    start_city()
    let yard = place_checked(BuildingType.wood_cutters)
    test_building_set_workers(yard, 8)
    let road = building_tile(yard) + int2(2, 0)
    let tree = plant_tree(yard, 0)
    check(map_terrain_is(tree, TERRAIN_TREE), "a tree beside the road")
    map_trees_set_reachable(false)
    check_equal(send_lumberjacks(yard), 0, "lumberjacks for a young tree")
    check(!finds_timber(road, tree), "no timber on a young tree")
    check(building_at(yard).citizen_found_terrain(TERRAIN_TREE), "the young tree is in reach")

    set_feature(SINGLE, true)
    check(send_lumberjacks(yard) > 0, "one gatherer a yard goes for any tree")
    set_feature(SINGLE, false)

    test_map_set_vegetation_growth(tree.x, tree.y, 255)
    test_map_routing_update_land()
    map_trees_set_reachable(true)
    check(finds_timber(road, tree), "timber on the grown tree")
    check(send_lumberjacks(yard) > 0, "lumberjacks for the grown tree")
    check_return_home(yard, road)
}
