require tests/integral_test

let FEW_DRAWS = 1000

[export]
function run_test() {
    test_reload_city_session()
    let guild = create_building(BuildingType.stonemasons_guild)
    set_feature("gameui_zoom", true)
    test_camera_center_building(guild)
    zoom_set(180.)
    test_pump_frames(30)
    let draws = test_render_draws()
    if (draws >= FEW_DRAWS) {
        let from_atlas = test_render_resident_draws()
        check(from_atlas * 2 > draws, "{from_atlas} of {draws} draws come from the atlas")
    }
    zoom_set(100.)
}
