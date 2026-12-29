require tests/monuments

let POLISHING = 24

[export]
function run_test() {
    start_monument_city()
    let pyramid = place_monument(BuildingType.small_mudbrick_pyramid, map_center() - int2(4), 16)
    check_stages(pyramid, 27, fixed_array(0, 2, 6, 12, 18, 23, 24, 25, 26))
    check_finishes(pyramid)
    check_polishing(pyramid, POLISHING)
    check_survives_save(pyramid)
    if (has_art(pyramid)) {
        for (stage in fixed_array(23, 25, FINISHED)) {
            set_stage(pyramid, stage)
            check_screenshot(SCREENSHOT_DISPLAY, "030_{stage}")
        }
    }
}
