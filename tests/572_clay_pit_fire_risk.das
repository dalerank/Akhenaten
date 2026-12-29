require tests/integral_test

// gameplay_change_fire_risk_clay_pit_reduced halves the daily fire risk of a clay pit.

let FEATURE = "gameplay_change_fire_risk_clay_pit_reduced"

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(100000)
    let pit = create_building(BuildingType.clay_pit)

    set_feature(FEATURE, false)
    check_equal(test_building_fire_risk_increase(pit, 20), 20, "the fire risk in OG")
    set_feature(FEATURE, true)
    check_equal(test_building_fire_risk_increase(pit, 20), 10, "the fire risk with the feature")
}
