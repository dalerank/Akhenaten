var house_interior_draw_failed = false

function house_interior_draw_fail(what) {
    __log_info_native('[test-marker] house_interior_draw_fail:' + what)
    house_interior_draw_failed = true
}

function house_interior_draw_run() {
    if (!test_reload_city_session('data/default.map')) {
        return house_interior_draw_fail('load')
    }
    __camera_rotate_north()
    var bid = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, (__scenario_map.width / 2) | 0, (__scenario_map.height / 2) | 0)
    if (!bid) {
        return house_interior_draw_fail('place')
    }
    __test_camera_center_building(bid)
    __test_mouse_move(__camera.offset.x + (__camera.size_pixels.x >> 1), __camera.offset.y + (__camera.size_pixels.y >> 1))
    __test_pump_frames(10)

    __test_state_mark()
    __test_draw_frames(3)
    var changed = __test_state_diff('house_interior_draw')
    if (changed != '') {
        return house_interior_draw_fail('draw_changed:' + changed)
    }
    __log_info_native('[test-marker] house_interior_draw_ok')
}

function run_test() {
    var interior = game_features.get('gameui_house_interior')
    game_features.set('gameui_house_interior', true)
    house_interior_draw_run()
    game_features.set('gameui_house_interior', interior)
    __test_signal_ready()
}

function check_valid() {
    return !house_interior_draw_failed && __test_find_inlog('[test-marker] house_interior_draw_ok')
}
