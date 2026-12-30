require tests/industry

function make_farm(corner, road : int2) : int {
    for (tile in tile_box(corner, corner + int2(2))) {
        map_terrain_add(tile, TERRAIN_FLOODPLAIN)
    }
    map_terrain_add(road, TERRAIN_ROAD)
    let farm = create_building(BuildingType.grain_farm, corner)
    test_building_road_access_set_stale(farm)
    test_building_set_road_access(farm, road.x, road.y)
    return farm
}

[export]
function run_test() {
    start_city(100000)
    set_feature("gameplay_change_work_camp_destination_at_spawn", true)
    set_feature("gameplay_change_work_camp_one_worker_per_month", false)
    let center = map_center()
    let camp = place_checked(BuildingType.work_camp, center)
    for (x in range(-1, 13)) {
        map_terrain_add(center + int2(x, 2), TERRAIN_ROAD)
    }
    let cut_off = make_farm(center + int2(-8, 6), center + int2(-7, 5))
    let reachable = make_farm(center + int2(10, 4), center + int2(11, 3))
    test_update_road_network()
    test_building_set_road_access(camp, center.x, center.y + 2)
    test_building_set_workers(camp, 20)
    building_at(camp).spawned_worker_this_month = false
    set_city_floods_state(FloodState.farmable)
    for (farm in fixed_array(cut_off, reachable)) {
        check(farm_requested_workers(farm), "the farm {farm} asks for workers")
    }

    test_building_set_houses_covered(camp, 300)
    for (_ in range(40)) {
        if (test_building_figure_id(camp, int(BuildingSlot.service)) == 0) {
            test_building_call(camp, "spawn_figure")
        }
    }
    let laborer = test_building_figure_id(camp, int(BuildingSlot.service))
    check(laborer != 0, "a laborer leaves the camp")
    check_equal(figure_get_destination_building_id(laborer), reachable, "the farm of the laborer")
}
