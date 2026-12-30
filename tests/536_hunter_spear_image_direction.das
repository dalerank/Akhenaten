require tests/integral_test

let SPEAR = FigureType.hunter_spear
let FROM = int2(40)

function check_image(missile : FigureType; way : int2; image : int) {
    let to = FROM + way
    check_equal(test_missile_image_frame(missile, FROM.x, FROM.y, to.x, to.y), image, "the image of {missile} to {way}")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_scenario_climate(CLIMATE_DESERT)
    camera_rotate_north()
    check_image(SPEAR, int2(0, -5), 3)
    check_image(SPEAR, int2(5, -5), 7)
    check_image(SPEAR, int2(5, 0), 11)
    check_image(SPEAR, int2(0, 5), 19)
    check_image(SPEAR, int2(-5, 0), 27)
    check_image(SPEAR, int2(-5, -5), 31)
    check_image(FigureType.antelope_hunter_javelin, int2(5, 0), 11)
    camera_rotate_right()
    check_image(SPEAR, int2(0, -5), 27)
    check_image(SPEAR, int2(5, 0), 3)
    camera_rotate_north()
}
