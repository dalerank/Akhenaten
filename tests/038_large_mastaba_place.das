require tests/monuments

let MASTABA = BuildingType.large_mastaba
let PARTS = 36
let BUILDING_STAGE = 4
let LAST_STAGE = 8
let BRICKS = 13600

function place_turned(turns : int) : int {
    start_monument_city()
    image_request_pak(Pack.mastaba)
    image_request_pak(Pack.general)
    camera_rotate_north()
    for (_ in range(turns)) {
        camera_rotate_left()
    }
    let tile = map_center() - int2(4, 9)
    var id = 0
    if (check(test_planner_enter_build_mode(MASTABA) && planner_accepts(tile), "a site after {turns} turns")) {
        id = construct(tile, tile)
    }
    test_planner_exit_build_mode()
    if (!check(building_at(id) != null, "a mastaba after {turns} turns")) {
        panic("no monument to test")
    }
    return int(building_at(id).main_part().id)
}

function check_parts(mastaba, turns : int) {
    var kinds : table<BuildingType; int>
    for (part in monument_parts(mastaba)) {
        kinds[building_at(part).building_type]++
    }
    check_equal(length(monument_parts(mastaba)), PARTS, "the parts after {turns} turns")
    check(kinds[MASTABA] > 0, "the main part after {turns} turns")
    check(kinds[BuildingType.large_mastaba_entrance] > 0, "the entrance after {turns} turns")
    if (turns >= 2) {
        check(kinds[BuildingType.large_mastaba_side] > 0, "a side after {turns} turns")
    }
}

[export]
function run_test() {
    for (kind in fixed_array(MASTABA, BuildingType.large_mastaba_side, BuildingType.large_mastaba_wall,
            BuildingType.large_mastaba_entrance)) {
        check_equal(building_params(kind).building_size, 2, "the size of {kind}")
    }
    for (turns in range(1, 4)) {
        check_parts(place_turned(turns), turns)
    }

    let mastaba = place_turned(0)
    check_parts(mastaba, 0)
    test_pump_frames(2)
    check_stage(mastaba, BUILDING_STAGE)
    check_survives_save(mastaba)

    test_monument_set_phase(mastaba, BLOCK_PHASE)
    check(test_monument_add_resource(mastaba, Resource.bricks, BRICKS), "the mastaba takes bricks")
    check(test_monument_resource_pct(mastaba, Resource.bricks) >= 100, "the bricks are complete")
    check_info_window(mastaba)

    test_monument_set_phase(mastaba, LAST_STAGE)
    check_equal(test_monument_phase(mastaba), FINISHED, "the stage of the finished mastaba")
    check_equal(monument_rating_for([MASTABA]), 21, "the rating of a large mastaba")
    test_camera_center_building(mastaba)
    test_pump_frames(4)
    if (has_art(mastaba)) {
        check_screenshot(SCREENSHOT_DISPLAY, "038_finished")
    }
}
