require tests/land

[export]
function run_test() {
    start_city()
    let farm = place_farm(BuildingType.figs_farm, map_center(), TERRAIN_FLOODPLAIN)
    let meadow_farm = place_farm(BuildingType.figs_meadow_farm, map_center() + int2(0, 8), TERRAIN_MEADOW)
    set_farm_fertility(farm, 5)
    building_farm_set_progress(farm, 0)
    building_farm_set_labor_days(farm, 40)
    building_farm_set_progress(meadow_farm, 0)
    for (_ in range(3)) {
        test_building_set_workers(meadow_farm, 1)
        test_update_farms()
    }
    check(building_farm_progress(farm) >= 3, "the growth of a farm on poor soil in 3 days")
    check(building_farm_progress(meadow_farm) >= 3, "the growth of a farm with one worker in 3 days")
}
