// A small mastaba that has just started its first brick course (block engine active, no course laid yet) draws
// paving on every footprint tile: the main part used to skip it and showed three black tiles at its end.

var __test590_ok = false

function t590_fail(msg) {
    __log_info_native('[test:590] FAIL: ' + msg)
    __test_signal_ready()
}

function t590_head(bid) {
    return parseInt(__test_monument_parts(bid).split(',')[0])
}

function t590_next_phase(head) {
    __test_monument_set_all_progress(head, 200)
    __test_building_update_day(head)
}

function t590_black(head) {
    __test_camera_center_building(head)
    __test_draw_frames(3)
    return __test_monument_black_tiles(head)
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(900000)
    __camera_rotate_north()
    __scenario_building_allow(BUILDING_SMALL_MASTABA, true)
    __image_request_pak(PACK_MASTABA)
    __test_pump_frames(2)

    if (!(city.get_building_params_by_type(BUILDING_SMALL_MASTABA).first_img('base_bricks') > 0)) {
        __log_marker('mastaba_first_course_skipped:no_resource')
        __test590_ok = true
        __test_signal_ready()
        return
    }

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    var spots = [{x: cx - 12, y: cy - 6}, {x: cx + 4, y: cy - 6}]
    var rotations = [0, 2]
    var heads = []
    for (var i = 0; i < spots.length; i++) {
        city_planner.global_rotation = rotations[i]
        var bid = test_building_place(BUILDING_SMALL_MASTABA, spots[i].x, spots[i].y)
        if (!bid) {
            city_planner.global_rotation = 0
            return t590_fail('place rotation ' + rotations[i])
        }
        heads.push(t590_head(bid))
    }
    city_planner.global_rotation = 0

    for (var i = 0; i < heads.length; i++) {
        t590_next_phase(heads[i])
        t590_next_phase(heads[i])
        new Monument(heads[i]).boost_engine_blocks(4)
        var phase = __test_monument_phase(heads[i])
        if (phase != 2) {
            return t590_fail('rotation ' + rotations[i] + ' phase ' + phase + ', want 2')
        }
    }

    var views = ['north', 'left']
    for (var v = 0; v < views.length; v++) {
        if (views[v] == 'left') {
            __camera_rotate_left()
        }
        for (var i = 0; i < heads.length; i++) {
            var black = t590_black(heads[i])
            if (black != 0) {
                __camera_rotate_north()
                return t590_fail('rotation ' + rotations[i] + ' view ' + views[v] + ': ' + black + ' black tiles')
            }
        }
    }
    __camera_rotate_north()

    __log_marker('mastaba_first_course_ok')
    __test590_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test590_ok
        && (__test_find_inlog('[test-marker] mastaba_first_course_ok')
            || __test_find_inlog('[test-marker] mastaba_first_course_skipped:no_resource'))
}
