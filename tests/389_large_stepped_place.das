require tests/monuments

[export]
function run_test() {
    start_monument_city()
    let pyramid = place_monument(BuildingType.large_stepped_pyramid, map_center() - int2(8), 64)
    test_pump_frames(30)
    check_stage(pyramid, 6)
    if (has_art(pyramid)) {
        check_stages_drawn(pyramid, "389", fixed_array(0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 21, 24, 28, 32, 35, 36))
        check_info_window(pyramid)
    }
}
