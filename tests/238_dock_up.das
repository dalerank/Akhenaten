require tests/integral_test

let DOCK_UP = BuildingType.dock_up

function start_dock_city() {
    test_reload_city_session()
    test_set_treasury(10000)
    allow_building(BuildingType.dock)
}

function check_dock(id : int) {
    check_building_placed(id, DOCK_UP)
    check(test_dock_accepts_any_goods(id), "the dock takes all goods")
}

[export]
function run_test() {
    start_dock_city()
    check(scenario_building_allowed(int(DOCK_UP)), "the second dock is allowed with the dock")
    check_dock(create_building(DOCK_UP))
    start_dock_city()
    check_dock(test_shoreline_building_place(DOCK_UP, 3))
}
