require tests/display

function view_after(size : int2) : int2 {
    apply_window_size(size)
    test_pump_frames(10)
    return camera_size_pixels()
}

[export]
function run_test() {
    test_reload_city_session()
    test_pump_frames(5)
    let start = window_size()
    let view = camera_size_pixels()
    check_equal(view_after(start + int2(200, 100)), view + int2(200, 100), "the view of the bigger window")
    check_equal(view_after(start), view, "the view of the window as it was")
}
