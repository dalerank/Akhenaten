require tests/integral_test

function draw_building(kind : BuildingType) {
    test_camera_center_building(create_building(kind))
    test_pump_frames(10)
}

[export]
function run_test() {
    test_reload_city_session()
    set_feature("gameplay_enhanced_food_mill", true)
    draw_building(BuildingType.food_mill)
    draw_building(BuildingType.industry_office)
    check_no_log("called off the main thread")
}
