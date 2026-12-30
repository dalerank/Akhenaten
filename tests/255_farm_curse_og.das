require tests/land

function run_days(count : int) {
    for (_ in range(count)) {
        test_update_farms()
    }
}

function check_farm(farm, curse_days : int; what : string) {
    check_equal(building_at(farm).curse_days_left, curse_days, "the days of the curse {what}")
    check_equal(building_farm_progress(farm), 0, "the growth {what}")
}

[export]
function run_test() {
    start_city()
    let farm = place_farm(BuildingType.figs_farm, map_center(), TERRAIN_FLOODPLAIN)
    set_farm_fertility(farm, 80)
    building_farm_set_progress(farm, 0)
    building_farm_set_labor_days(farm, 0)
    building_at(farm).curse_days_left = uint8(3)
    run_days(5)
    check_farm(farm, 3, "after 5 days without workers")

    building_farm_set_labor_days(farm, 40)
    run_days(3)
    check_farm(farm, 0, "after 3 days with workers")
    run_days(1)
    check(building_farm_progress(farm) > 0, "the farm grows after the curse")
}
