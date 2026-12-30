require tests/markets

function set_granary(id, network, distance : int) {
    var granary = building_at(id)
    granary.road_network_id = uint16(network)
    granary.distance_from_entry = int16(distance)
    granary.has_road_access = true
    test_building_set_workers(id, 20)
}

[export]
function run_test() {
    test_ensure_city_session()
    let center = map_center()
    create_building(BuildingType.house_crude_hut, center - int2(20))
    let source = create_building(BuildingType.granary, center - int2(8))
    let getter = create_building(BuildingType.granary, center + int2(4, -8))
    check_not_equal(getter, source, "the second granary")
    connect_store(source)
    connect_store(getter)
    let tile = building_tile(source)
    for (x in range(tile.x - 1, building_tile(getter).x + 4)) {
        map_terrain_add(int2(x, tile.y - 1), TERRAIN_ROAD)
    }
    test_update_road_network()
    let network = test_tile_road_network(test_grid_offset_xy(tile.x, tile.y - 1))
    set_granary(source, network, 1)
    set_granary(getter, network, 2)

    check(test_granary_add_resource(source, Resource.grain, 400) != 0, "grain in the first granary")
    check(test_granary_set_getting(getter, Resource.grain) != 0, "the second granary gets grain")
    check_equal(test_granary_find_getting_source(getter), source, "the source of grain")
    check(test_granary_set_resource(source, Resource.grain, 0) != 0, "the first granary is emptied")
    check_equal(test_granary_find_getting_source(getter), 0, "the source without grain")
}
