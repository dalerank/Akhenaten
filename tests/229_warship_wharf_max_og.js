// OG warship wharf placement: max 6 wharves + open-water site check.
// Markers:
//   [test-marker] warship_wharf_og_place_six
//   [test-marker] warship_wharf_og_refuse_seventh
//   [test-marker] warship_wharf_og_refuse_inland

var __test229_ok = false

function test229_fail(msg) {
    __log_info_native('[test:229] ' + msg)
    __test_signal_ready()
}

function test229_can_place(x, y) {
    if (!test_planner_enter_build_mode(BUILDING_WARSHIP_WHARF)) {
        return -1
    }
    city_planner.update(x, y)
    var result = city_planner.can_be_placed()
    test_planner_exit_build_mode()
    return result
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    test_prepare_shoreline_patch(cx, cy, 7, 3)
    if (test229_can_place(cx - 1, cy - 2) != CAN_PLACE) {
        test229_fail('the shore must take the first warship wharf')
        return
    }

    // Bypass planner so we can seed six wharves without shoreline geometry.
    for (var i = 0; i < 6; i++) {
        var bid = __test_building_create(BUILDING_WARSHIP_WHARF, 20 + i * 4, 20)
        if (!bid) {
            test229_fail('create ' + (i + 1) + ' failed')
            return
        }
    }
    if (city.count_total_buildings(BUILDING_WARSHIP_WHARF) < 6) {
        test229_fail('expected 6 warship wharves, got '
            + city.count_total_buildings(BUILDING_WARSHIP_WHARF))
        return
    }
    __log_info_native('[test-marker] warship_wharf_og_place_six')

    if (test229_can_place(cx - 1, cy - 2) != CAN_NOT_PLACE) {
        test229_fail('full complement must refuse 7th warship wharf')
        return
    }
    __log_info_native('[test-marker] warship_wharf_og_refuse_seventh')

    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    test_prepare_shoreline_patch(cx, cy, 7, 3)
    __test_set_scenario_river_points(-1, -1, -1, -1)
    if (test229_can_place(cx - 1, cy - 2) != CAN_NOT_PLACE) {
        test229_fail('inland site must refuse warship wharf')
        return
    }
    __log_info_native('[test-marker] warship_wharf_og_refuse_inland')

    __test229_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test229_ok
        && __test_find_inlog('[test-marker] warship_wharf_og_place_six')
        && __test_find_inlog('[test-marker] warship_wharf_og_refuse_seventh')
        && __test_find_inlog('[test-marker] warship_wharf_og_refuse_inland')
}
