require tests/integral_test

[export]
function run_test() {
    test_reload_city_session()
    test_pump_frames(2)
    emit(event_building_menu_update(stage = "enable_all"))
    test_draw_frames(3)
    check(build_menu_count(BuildingType.menu_health) > 0, "the menu of health has buildings")
    check_no_log("ephemeral object escaped")
}
