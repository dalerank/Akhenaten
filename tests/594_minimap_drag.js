var __t594_failed = false

function t594_fail(what) {
    __log_info_native('[test-marker] t594_fail:' + what)
    __t594_failed = true
}

function t594_cam() {
    var p = __camera.camera_position
    return p.x + ',' + p.y
}

function t594_drag(from, to, right) {
    __test_mouse_down(from.x, from.y, right)
    __test_mouse_move(((from.x + to.x) / 2) | 0, ((from.y + to.y) / 2) | 0)
    __test_mouse_move(to.x, to.y)
    __test_pump_frames(4)
    var held = t594_cam()
    __test_mouse_up(to.x, to.y, right)
    return held
}

function t594_run() {
    if (!test_reload_city_session('data/default.map')) {
        return t594_fail('load')
    }
    __camera_rotate_north()
    __camera_sidebar_collapsed(0)
    __test_pump_frames(10)

    var off = __test_minimap_offset()
    var size = __test_minimap_size()
    if (size.x < 40 || size.y < 40) {
        return t594_fail('minimap_size:' + size.x + 'x' + size.y)
    }
    var a = {x: off.x + ((size.x / 2) & ~1), y: off.y + ((size.y / 2) & ~1)}
    var b = {x: a.x + 14, y: a.y + 10}
    var city = {x: __camera.offset.x + (__camera.size_pixels.x >> 2), y: __camera.offset.y + (__camera.size_pixels.y >> 1)}

    game_features.set('gameui_minimap_drag', false)
    __test_mouse_click(a.x, a.y)
    var cam_a = t594_cam()
    var held_off = t594_drag(a, b, false)
    var after_off = t594_cam()
    __log_info_native('[test:594] off: click=' + cam_a + ' held=' + held_off + ' released=' + after_off)
    if (held_off != cam_a || after_off != cam_a) {
        return t594_fail('off_moved:' + cam_a + '->' + held_off + '/' + after_off)
    }
    __test_mouse_click(b.x, b.y)
    var cam_b = t594_cam()
    if (cam_b == cam_a) {
        return t594_fail('same_tile:' + cam_a)
    }

    game_features.set('gameui_minimap_drag', true)
    __test_mouse_click(a.x, a.y)
    if (t594_cam() != cam_a) {
        return t594_fail('on_click_a:' + t594_cam() + '!=' + cam_a)
    }
    var held_on = t594_drag(a, b, false)
    var after_on = t594_cam()
    __log_info_native('[test:594] on: click_b=' + cam_b + ' held=' + held_on + ' released=' + after_on)
    if (held_on != cam_b || after_on != cam_b) {
        return t594_fail('on_not_followed:' + cam_b + '!=' + held_on + '/' + after_on)
    }

    var buttons = [false, true]
    for (var i = 0; i < buttons.length; i++) {
        __test_mouse_click(a.x, a.y)
        var held_outside = t594_drag(city, b, buttons[i])
        var after_outside = t594_cam()
        __log_info_native('[test:594] outside right=' + buttons[i] + ': start=' + cam_a + ' held=' + held_outside
                          + ' released=' + after_outside)
        if (held_outside != cam_a || after_outside != cam_a) {
            return t594_fail('outside_moved:right=' + buttons[i] + ':' + cam_a + '->' + held_outside + '/' + after_outside)
        }
    }
    __log_info_native('[test-marker] t594_ok')
}

function run_test() {
    t594_run()
    game_features.set('gameui_minimap_drag', false)
    __test_signal_ready()
}

function check_valid() {
    return !__t594_failed && __test_find_inlog('[test-marker] t594_ok')
}
