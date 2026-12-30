require tests/city_view

[export]
function run_test() {
    test_reload_city_session()
    set_feature("gameui_visual_feedback_on_delete", true)
    let hut = create_hut()
    check(test_planner_enter_build_mode(BuildingType.clear_land), "the tool that clears land")
    look_at(hut, 5)
    test_draw_frames(3)
    test_planner_exit_build_mode()
    test_pump_frames(5)
    check_no_log("[draw-phase]")
}
