require tests/monuments

// A small mastaba that starts its first course of bricks (the block engine runs, no course is laid) draws paving on every
// tile: the main part skipped it and three black tiles showed at its end.

let MASTABA = BuildingType.small_mastaba
let ROTATIONS = fixed_array(0, 2)
let DONE = 200

function place_rotated(tile : int2; rotation : int) : int {
    city_planner().global_rotation = rotation
    let mastaba = test_building_place(MASTABA, tile)
    city_planner().global_rotation = 0
    check_building_placed(mastaba, MASTABA)
    return mastaba
}

function start_first_course(mastaba : int) {
    for (_ in range(BLOCK_PHASE)) {
        test_monument_set_all_progress(mastaba, DONE)
        test_building_update_day(mastaba)
    }
    building_at(mastaba).boost_engine_blocks(4)
    check_equal(test_monument_phase(mastaba), BLOCK_PHASE, "the phase of the mastaba {mastaba}")
}

function check_no_black_tiles(mastabas : array<int>; view : string) {
    for (mastaba, rotation in mastabas, ROTATIONS) {
        test_camera_center_building(mastaba)
        test_draw_frames(3)
        check_equal(test_monument_black_tiles(mastaba), 0, "black tiles of the rotation {rotation}, view {view}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(900000)
    camera_rotate_north()
    image_request_pak(Pack.mastaba)
    test_pump_frames(2)

    var mastabas : array<int>
    for (rotation, x in ROTATIONS, fixed_array(-12, 4)) {
        let mastaba = place_rotated(map_center() + int2(x, -6), rotation)
        mastabas.push(int(building_at(mastaba).main_part().id))
    }
    for (mastaba in mastabas) {
        start_first_course(mastaba)
    }
    if (building_params(MASTABA).first_image("base_bricks") <= 0) {
        return
    }

    check_no_black_tiles(mastabas, "north")
    camera_rotate_left()
    check_no_black_tiles(mastabas, "left")
    camera_rotate_north()
}
