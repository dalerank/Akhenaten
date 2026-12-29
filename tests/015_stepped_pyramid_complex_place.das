require tests/monuments

let COMPLEX = BuildingType.stepped_pyramid_complex
let LAST_STAGE = 36

[export]
function run_test() {
    start_monument_city()
    let causeway = Causeway(complex = map_center())
    check_not_equal(test_placement(COMPLEX, causeway.complex), CAN_PLACE, "a complex without water")
    causeway.prepare()
    let pyramid = place_monument(COMPLEX, causeway.complex, 100)
    causeway.check_built(pyramid)
    test_pump_frames(30)
    check_stage(pyramid, 6)
    if (!has_art(pyramid)) {
        check_stage(pyramid, LAST_STAGE)
        return
    }
    check_stages_drawn(pyramid, "015", fixed_array(0, 6, 12, 18, 24, 30, 35, LAST_STAGE))
    check_info_window(pyramid)
}
