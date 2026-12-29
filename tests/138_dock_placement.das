require tests/integral_test

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    check_building_placed(test_shoreline_building_place(BuildingType.dock, 3), BuildingType.dock)
}
