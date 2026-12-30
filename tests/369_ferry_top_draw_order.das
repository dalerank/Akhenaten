require tests/ferries

let SIDES = fixed_array(0, 6, 4, 2)

function stand_on(landing : int) : array<int> {
    var people : array<int>
    for (y in range(2)) {
        for (x in range(2)) {
            let walker = create_figure(FigureType.labor_seeker, building_tile(landing) + int2(x, y))
            test_figure_update_animation(walker)
            test_figure_refresh_image(walker)
            people.push(walker)
        }
    }
    return <- people
}

[export]
function run_test() {
    let landing = place_ferry_pair().north
    let people <- stand_on(landing)
    test_process_events()
    window_go_back()
    game_set_paused(true)
    camera_sidebar_collapsed(1)
    camera_rotate_north()
    for (side in SIDES) {
        check_equal(camera_orientation(), side, "the side of the camera")
        test_camera_center_building(landing)
        test_pump_frames(6)
        if (test_figure_main_image_id(people[0]) > 0) {
            game_save_screenshot_as(SCREENSHOT_DISPLAY, "369_side_{side}")
        }
        camera_rotate_left()
        test_pump_frames(4)
    }
    for (walker in people) {
        check(is_alive(walker), "the walker {walker} stands on the landing")
    }
    camera_rotate_north()
    game_set_paused(false)
}
