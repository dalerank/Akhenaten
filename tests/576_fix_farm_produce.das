require tests/integral_test

// OG rounds the progress of a farm down to whole tens of percent, gameplay_fix_farm_produce_quantity does not.

let FEATURE = "gameplay_fix_farm_produce_quantity"

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let farm = test_farm_place(BuildingType.grain_farm, TERRAIN_MEADOW)
    check_building_placed(farm, BuildingType.grain_farm)
    building_farm_set_progress(farm, 1990)

    set_feature(FEATURE, false)
    check_equal(building_farm_expected_produce(farm), 792, "the harvest in OG")
    set_feature(FEATURE, true)
    check_equal(building_farm_expected_produce(farm), 796, "the harvest with the feature")
}
