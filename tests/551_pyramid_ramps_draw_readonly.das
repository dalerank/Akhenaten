require tests/pyramid_crews

function ramps(pyramid : int) : array<int2> {
    return <- [for (part in block_states(pyramid)); part.ramps]
}

[export]
function run_test() {
    let pyramid = start_crew(BuildingType.small_stepped_pyramid).pyramid
    camera_rotate_north()
    test_camera_center_building(pyramid)
    building_at(pyramid).boost_engine_blocks(40)
    let before <- ramps(pyramid)
    var raised = 0
    for (ramp in before) {
        raised += ramp.x + ramp.y
    }
    check(raised > 0, "a ramp after 40 blocks")

    test_draw_frames(3)
    for (_ in range(2)) {
        camera_rotate_left()
        test_draw_frames(3)
    }
    camera_rotate_north()
    test_draw_frames(2)
    for (now, old, part in ramps(pyramid), before, count()) {
        check_equal(now, old, "the ramps of the part {part} after the drawing")
    }
    check_no_log("[draw-phase] pyramid_engine_update_part_ramp_image")
}
