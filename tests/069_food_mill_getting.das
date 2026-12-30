require tests/industry

let MILL = BuildingType.food_mill
let FEATURE = "gameplay_enhanced_food_mill"

function switch_mills(on : bool) {
    set_feature(FEATURE, on)
    emit(event_building_menu_update(stage = "apply_enhanced"))
    test_process_events()
}

function join_network(id, network, distance, workers : int) {
    building_at(id).has_road_access = true
    building_at(id).road_network_id = uint16(network)
    building_at(id).distance_from_entry = int16(distance)
    test_building_set_workers(id, workers)
}

[export]
function run_test() {
    test_ensure_city_session()
    switch_mills(true)
    let mill = create_building(MILL)
    let granary = create_building(BuildingType.granary)
    for (x in range(3)) {
        map_terrain_add(building_tile(mill) + int2(x, 3), TERRAIN_ROAD)
    }
    let network = connect_store(granary)
    join_network(mill, network, 1, 12)
    join_network(granary, network, 2, 20)

    check(test_granary_add_resource(granary, Resource.grain, 400) != 0, "the granary takes grain")
    check(test_food_mill_set_getting(mill, Resource.grain) != 0, "the mill gets grain")
    check_equal(test_food_mill_find_getting_source(mill), granary, "the source of the grain")
    check_equal(test_food_mill_spawn_figure(mill), 1, "the carts for grain")

    switch_mills(false)
    check(!build_menu_enabled(MILL), "no mill in the menu without the feature")
    check(!scenario_building_allowed(int(MILL)), "no mill is allowed without the feature")
}
