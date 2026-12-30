require tests/land

let WORKSHOP = BuildingType.paint_workshop

function check_menu(henna, paint, want : bool) {
    city_resource_set_produce(int(Resource.henna), henna)
    city_resource_set_produce(int(Resource.paint), paint)
    scenario_building_allow(int(WORKSHOP), true)
    emit(event_building_menu_update(stage = "stage_normal"))
    test_process_events()
    check_equal(build_menu_enabled(WORKSHOP), want, "the paint maker in the menu, henna {henna}, paint {paint}")
}

[export]
function run_test() {
    start_city()
    check_menu(true, false, true)
    check_menu(false, false, city_resource_can_import(int(Resource.henna), false))
    check_menu(false, true, true)
}
