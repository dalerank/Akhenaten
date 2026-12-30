require tests/city_view

[export]
function run_test() {
    test_reload_city_session()
    set_feature("gameui_visual_feedback_on_delete", true)
    let hut = create_hut()
    check(test_planner_enter_build_mode(BuildingType.clear_land), "the tool that clears land")
    look_at(hut, 10)
    let cursor = city_planner_end()
    check_equal(building_at(cursor.x, cursor.y), hut, "the building under the cursor")

    map_property_clear_constructing_and_deleted()
    check_draw_changes_nothing()
    test_planner_exit_build_mode()
}
