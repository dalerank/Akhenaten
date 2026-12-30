require tests/integral_test

function check_wheel(smooth : bool) {
    set_feature("gameui_smooth_zoom", smooth)
    zoom_set(100.)
    test_pump_frames(5)
    let middle = int2(screen_width(), screen_height()) / 2
    for (_ in range(4)) {
        test_mouse_wheel(middle.x, middle.y, 1)
    }
    test_pump_frames(30)
    check_equal(zoom_target(), 25., "the zoom at its limit, smooth {smooth}")

    for (_ in range(3)) {
        test_mouse_wheel(middle.x, middle.y, -1)
    }
    test_pump_frames(30)
    check_equal(zoom_target(), 100., "the zoom after three steps back, smooth {smooth}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_pump_frames(10)
    set_feature("gameui_zoom", true)
    check_wheel(true)
    check_wheel(false)
    zoom_set(100.)
}
