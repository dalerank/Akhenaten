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
    check_image(SPEAR, int2(0, -5), 19)
    check_image(SPEAR, int2(5, -5), 24)
    check_image(SPEAR, int2(5, 0), 28)
    check_image(SPEAR, int2(0, 5), 4)
    check_image(SPEAR, int2(-5, 0), 12)
    check_image(SPEAR, int2(-5, -5), 15)
    check_image(FigureType.antelope_hunter_javelin, int2(5, 0), 28)
    camera_rotate_right()
    check_image(SPEAR, int2(0, -5), 11)
    check_image(SPEAR, int2(5, 0), 20)
    camera_rotate_north()
}
