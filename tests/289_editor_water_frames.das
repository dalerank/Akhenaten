require tests/integral_test

let WATER_RADIUS = 3
let MAX_FRAMES = 150

function paint_water(center : int2) : int {
    var image = 0
    for (y in range(center.y - WATER_RADIUS, center.y + WATER_RADIUS + 1)) {
        for (x in range(center.x - WATER_RADIUS, center.x + WATER_RADIUS + 1)) {
            map_terrain_add(int2(x, y), TERRAIN_WATER)
            image = test_set_water_image(x, y)
        }
    }
    return image
}

[export]
function run_test() {
    check(game_init_editor(), "the editor starts")
    check(editor_is_active(), "the editor is active")

    let center = map_center()
    let first = paint_water(center)
    if (first == 0) {
        return
    }
    camera_go_to_bookmark_tile(center)

    var advanced = false
    for (_ in range(MAX_FRAMES)) {
        if (!advanced) {
            test_pump_frames(1)
            test_sleep_ms(20)
            advanced = map_image_at(center) != first
        }
    }
    check(advanced, "the water is animated")
    test_pump_frames(1)
    check_equal(test_pending_water_frames(), 0, "the water frames that wait after a frame")
}
