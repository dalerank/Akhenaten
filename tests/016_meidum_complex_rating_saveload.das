require tests/monuments

let COMPLEX = BuildingType.stepped_pyramid_complex
let PYRAMID = BuildingType.small_stepped_pyramid

[export]
function run_test() {
    start_monument_city()
    Causeway(complex = int2(50)).prepare()
    let complex = place_monument(COMPLEX, int2(50), 100)
    test_monument_set_phase(complex, FINISHED)
    check_equal(monument_rating_for([COMPLEX, PYRAMID]), 38, "the rating of the complex")
    let pyramid = place_monument(PYRAMID, map_center(), 16)
    test_monument_set_phase(pyramid, FINISHED)
    check_equal(monument_rating_for([COMPLEX, PYRAMID]), 39, "the rating of the complex and a small pyramid")

    start_monument_city()
    let causeway = Causeway(complex = map_center() - int2(10))
    causeway.prepare()
    let unfinished = place_monument(COMPLEX, causeway.complex, 100)
    test_pump_frames(20)
    check_stage(unfinished, 18)
    check_survives_save(unfinished)
    causeway.check_built(unfinished)
}
