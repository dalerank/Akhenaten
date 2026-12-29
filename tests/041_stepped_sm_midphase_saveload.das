require tests/monuments

function check_save_while_building(kind : BuildingType; parts, stage : int) {
    start_monument_city()
    let pyramid = place_monument(kind, map_center() - int2(8), parts)
    test_pump_frames(20)
    check_stage(pyramid, stage)
    check_survives_save(pyramid)
}

[export]
function run_test() {
    check_save_while_building(BuildingType.medium_stepped_pyramid, 36, 18)
    check_save_while_building(BuildingType.small_stepped_pyramid, 16, 10)
}
