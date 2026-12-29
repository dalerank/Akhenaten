require tests/monuments

// A small mastaba is ten linked 2x2 parts. Its image_stick is an image that exists (#431), every part has an image in every
// phase up to the finished one, it takes its bricks, opens its info window and comes out on both screenshots.

let MASTABA = BuildingType.small_mastaba
let PART_KINDS = fixed_array(BuildingType.small_mastaba, BuildingType.small_mastaba_side,
    BuildingType.small_mastaba_wall, BuildingType.small_mastaba_entrance)
let PARTS = 10
let LAST_PHASE = 8
let FINISHED = -1
let BRICKS = 4800
let WINDOW_SHOT = 1
let CITY_SHOT = 0

function check_images(parts : array<int>; phase : int) {
    for (part in parts) {
        check(test_building_current_image(part) > 0, "the image of the part {part} in the phase {phase}")
    }
}

function check_phases(mastaba : int; parts : array<int>; has_art : bool) {
    for (phase in range(1, LAST_PHASE + 1)) {
        test_monument_set_phase(mastaba, phase)
        test_pump_frames(2)
        check_equal(test_monument_phase(mastaba), phase == LAST_PHASE ? FINISHED : phase, "the phase {phase}")
        if (has_art) {
            check_images(parts, phase)
        }
    }
}

function check_bricks(mastaba : int) {
    test_monument_set_phase(mastaba, BLOCK_PHASE)
    check(test_monument_add_resource(mastaba, Resource.bricks, BRICKS), "the mastaba takes bricks")
    check(test_monument_resource_pct(mastaba, Resource.bricks) >= 100, "the bricks are complete")
}

function check_screenshots(mastaba : int; has_art : bool) {
    test_camera_center_building(mastaba)
    test_process_events()
    window_go_back()
    test_pump_frames(10)
    for (kind, name in fixed_array(WINDOW_SHOT, CITY_SHOT), fixed_array("349_window", "349_city")) {
        game_save_screenshot_as(kind, name)
        test_pump_frames(2)
        if (has_art) {
            check_log("{name}.png")
        }
    }
    check_no_log("Unable to write screenshot to")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(500000)
    image_request_pak(Pack.mastaba)
    image_request_pak(Pack.general)
    test_pump_frames(4)

    let mastaba = test_building_place(MASTABA, map_center() - int2(5, 2))
    if (!check_building_placed(mastaba, MASTABA)) {
        return
    }
    let parts <- monument_parts(mastaba)
    check_equal(length(parts), PARTS, "parts")
    for (kind in PART_KINDS) {
        check_equal(building_params(kind).building_size, 2, "the size of {kind}")
    }

    let has_art = image_id("pharaoh_general/plazatiles_00064") > 0
    if (has_art) {
        check(building_params(MASTABA).first_image("image_stick") > 0, "image_stick")
    }
    check_phases(mastaba, parts, has_art)
    check_bricks(mastaba)

    with_info_window(mastaba) {
        check_equal(int(object_info_bid()), mastaba, "the building of the info window")
    }

    test_monument_set_phase(mastaba, LAST_PHASE)
    check_equal(test_monument_phase(mastaba), FINISHED, "the phase of the finished mastaba")
    test_pump_frames(2)
    check_screenshots(mastaba, has_art)
}
