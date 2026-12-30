require tests/integral_test

let MILL = BuildingType.food_mill
let FEATURE = "gameplay_enhanced_food_mill"

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    set_feature(FEATURE, false)
    emit(event_use_building(kind = MILL, en = false))
    test_process_events()
    check(!build_menu_enabled(MILL), "no mill in the menu without the feature")

    set_feature(FEATURE, true)
    emit(event_building_menu_update(stage = "apply_enhanced"))
    test_process_events()
    check(build_menu_enabled(MILL), "the feature puts the mill in the menu")
    check(scenario_building_allowed(int(MILL)), "the feature allows the mill")
    check_building_placed(test_building_place(MILL), MILL)
}
