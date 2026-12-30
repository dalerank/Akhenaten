require tests/state_hash

let TICKS = 300
let TICKS_PER_DRAW = 5

function staff(bazaar : int) {
    test_building_set_workers(bazaar, 20)
}

function start_city() : int {
    test_crt_srand(1)
    test_libc_srand(1)
    test_reload_city_session()
    test_process_events()
    let bazaar = test_building_place(BuildingType.bazaar)
    check(bazaar != 0, "the bazaar is placed")
    staff(bazaar)
    create_figure(FigureType.labor_seeker, map_center())
    create_figure(FigureType.labor_seeker, map_center() + int2(2, 1))
    test_camera_center_building(bazaar)
    test_process_events()
    return bazaar
}

function check_draw(when : string) {
    test_state_mark()
    test_draw_frames(2)
    check_equal(test_state_diff("315"), "", "the chunks changed by drawing {when}")
}

function check_animation(bazaar : int) {
    let watcher = create_figure(FigureType.labor_seeker, building_tile(bazaar))
    check(figure_follow_start(watcher), "the view follows a figure")
    let frame = test_building_sprite_frame(bazaar)
    if (frame > 0) {
        test_draw_frames(1)
        check_equal(test_building_sprite_frame(bazaar), frame, "the frame of the bazaar after a draw")
        staff(bazaar)
        test_run_ticks(1)
        check_not_equal(test_building_sprite_frame(bazaar), frame, "the frame of the bazaar after a tick")
    }
    figure_follow_stop()
}

function run_city(drawn : bool) : string {
    let bazaar = start_city()
    if (drawn) {
        check_draw("before the first tick")
    }
    for (tick in range(TICKS)) {
        staff(bazaar)
        check_equal(test_run_ticks(1), 1, "the ticks of the run")
        if (drawn && tick % TICKS_PER_DRAW == TICKS_PER_DRAW - 1) {
            check_draw("after the tick {tick}")
        }
    }
    let state = test_state_hash()
    if (drawn) {
        check_animation(bazaar)
    }
    return state
}

[export]
function run_test() {
    let headless = run_city(false)
    let drawn = run_city(true)
    check_same_state(headless, drawn, "drawing")
}
