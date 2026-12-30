require tests/land

let FARM = BuildingType.grain_farm

function prepare_farm(farm : int; road_access : int2) {
    building_at(farm).num_workers = 0
    building_at(farm).distance_from_entry = 1
    test_building_set_road_access(farm, road_access.x, road_access.y)
}

[export]
function run_test() {
    start_city(500000)
    set_city_floods_state(FloodState.farmable)
    let center = map_center()
    let camp = test_building_place(BuildingType.work_camp, center - int2(20, 0))
    check_building_placed(camp, BuildingType.work_camp)
    let street = building_tile(camp) + int2(1, 0)
    test_make_road(street.x, street.y)
    test_building_set_road_access(camp, street.x, street.y)

    let near = place_farm(FARM, center - int2(3, -1), TERRAIN_FLOODPLAIN)
    let far = place_farm(FARM, center + int2(9, 1), TERRAIN_FLOODPLAIN)
    prepare_farm(near, street + int2(80))
    prepare_farm(far, street)
    let far_corner = building_tile(far)
    test_make_road(far_corner.x, far_corner.y)
    test_make_road(far_corner.x + 1, far_corner.y)
    test_map_routing_update_land()

    let laborer = create_figure(FigureType.laborer, street)
    test_figure_set_home_slot(laborer, camp)
    check_equal(worker_find_work(laborer), far, "the farm of the laborer")
}
