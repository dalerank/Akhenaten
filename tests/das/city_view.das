module city_view shared public

require tests/integral_test public

function create_hut() : int {
    camera_rotate_north()
    return create_building(BuildingType.house_crude_hut, map_center())
}

function look_at(building, frames : int) {
    test_camera_center_building(building)
    let middle = camera_offset() + camera_size_pixels() / 2
    test_mouse_move(middle.x, middle.y)
    test_pump_frames(frames)
}

function check_draw_changes_nothing() {
    check(test_state_mark(), "the state is read")
    test_draw_frames(3)
    check_equal(test_state_diff("draw"), "", "the chunks changed by drawing")
}
