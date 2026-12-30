require tests/pyramid_crews

[export]
function run_test() {
    start_monument_city()
    set_feature("gameplay_change_work_camp_distance_scaled_farm_workers", false)
    let camp = place_staffed(BuildingType.work_camp, int2(50, 70))
    let farm = test_farm_place(BuildingType.grain_farm, TERRAIN_FLOODPLAIN)
    check_building_placed(farm, BuildingType.grain_farm)
    check_equal(building_at(farm).num_workers, 0, "the workers of a new farm")
    check_equal(building_at(farm).max_workers, 10, "the workers of a full farm")
    let laborer = create_laborer(camp, building_tile(farm))
    check_equal(worker_force_farm_arrival(laborer, farm), 10, "the workers a laborer brings")
    check_equal(building_at(farm).num_workers, 10, "the workers of the farm")
}
