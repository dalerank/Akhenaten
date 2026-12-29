require tests/monuments

let PYRAMID = BuildingType.large_stepped_pyramid
let CORNER = BuildingType.large_stepped_pyramid_corner
let WALL = BuildingType.large_stepped_pyramid_wall
let LAST_PART = 14
let FIRST_TIER_BUILT = 13

[export]
function run_test() {
    start_monument_city()
    let tile = map_center() - int2(8)
    let pyramid = place_monument(PYRAMID, tile, 64)
    var kinds : table<BuildingType; int>
    for (part in monument_parts(pyramid)) {
        kinds[building_at(part).building_type]++
    }
    check_equal(kinds[PYRAMID], 37, "the main part and the fillers")
    check_equal(kinds[CORNER], 3, "the corners")
    check_equal(kinds[WALL], 24, "the walls")

    for (corner in fixed_array(int2(0), int2(LAST_PART, 0), int2(0, LAST_PART), int2(LAST_PART))) {
        let at = tile + corner
        let kind = building_type(building_at(at.x, at.y))
        check(kind == int(PYRAMID) || kind == int(CORNER), "the building {kind} on the corner {corner}")
    }

    test_pump_frames(30)
    check_stage(pyramid, FIRST_TIER_BUILT)
    if (has_art(pyramid)) {
        check_city_screenshot(pyramid, "413_city")
        check_screenshot(SCREENSHOT_DISPLAY, "413_window")
    }
}
