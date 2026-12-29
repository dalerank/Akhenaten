require tests/monuments

[export]
function run_test() {
    start_monument_city()
    let pyramid = place_monument(BuildingType.medium_stepped_pyramid, map_center() - int2(6), 36)
    test_pump_frames(30)
    check_stage(pyramid, 6)
    if (has_art(pyramid)) {
        check_stages_drawn(pyramid, "399", range(6, 13))
    }
}
