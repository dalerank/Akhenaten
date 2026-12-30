require tests/city_view

let DRAG = "gameui_minimap_drag"

struct Drag {
    held : int2
    released : int2
}

function drag(from, to : int2; right : bool) : Drag {
    test_mouse_down(from.x, from.y, right)
    test_mouse_move((from.x + to.x) / 2, (from.y + to.y) / 2)
    test_mouse_move(to.x, to.y)
    test_pump_frames(4)
    let held = camera_camera_position()
    test_mouse_up(to.x, to.y, right)
    return Drag(held = held, released = camera_camera_position())
}

function click(at : int2) : int2 {
    test_mouse_click(at.x, at.y)
    return camera_camera_position()
}

function check_drag(got : Drag; want : int2; what : string) {
    check_equal(got.held, want, "the camera while the mouse is held, {what}")
    check_equal(got.released, want, "the camera after the mouse is released, {what}")
}

[export]
function run_test() {
    test_reload_city_session()
    camera_rotate_north()
    camera_sidebar_collapsed(0)
    test_pump_frames(10)
    let size = test_minimap_size()
    check(size.x >= 40 && size.y >= 40, "the size of the minimap, {size}")
    let first = test_minimap_offset() + size / 4 * 2
    let second = first + int2(14, 10)

    set_feature(DRAG, false)
    let at_first = click(first)
    check_drag(drag(first, second, false), at_first, "without the feature")
    let at_second = click(second)
    check_not_equal(at_second, at_first, "the camera after a click on another place")

    set_feature(DRAG, true)
    check_equal(click(first), at_first, "the camera after a click")
    check_drag(drag(first, second, false), at_second, "on the minimap")

    let in_city = camera_offset() + camera_size_pixels() / int2(4, 2)
    for (right in fixed_array(false, true)) {
        click(first)
        check_drag(drag(in_city, second, right), at_first, "from the city, right button {right}")
    }
}
