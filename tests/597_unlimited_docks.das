require tests/integral_test

// OG allows 10 docks, gameplay_change_unlimited_docks any number.

let FEATURE = "gameplay_change_unlimited_docks"
let DOCK = BuildingType.dock
let OG_DOCKS = 10

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let center = map_center()
    test_prepare_shoreline_patch(center, 7, 3)
    let shore = center - int2(1, 2)

    set_feature(FEATURE, false)
    for (i in range(OG_DOCKS)) {
        check_equal(test_placement(DOCK, shore), CAN_PLACE, "a dock after {i} docks in OG")
        create_building(DOCK, int2(20 + i * 4, 20))
    }
    check_equal(city_count_total_buildings(int(DOCK)), OG_DOCKS, "docks in the city")
    check_equal(test_placement(DOCK, shore), CAN_NOT_PLACE, "an eleventh dock in OG")

    set_feature(FEATURE, true)
    check_equal(test_placement(DOCK, shore), CAN_PLACE, "an eleventh dock with the feature")
}
