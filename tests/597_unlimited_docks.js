var __test597_ok = false

function test597_can_place(x, y) {
    if (!test_planner_enter_build_mode(BUILDING_DOCK)) {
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

    game_features.set('gameplay_change_unlimited_docks', false)
    var before = []
    for (var i = 0; i < 10; i++) {
        before.push(test597_can_place(cx - 1, cy - 2) == CAN_PLACE)
        __test_building_create(BUILDING_DOCK, 20 + i * 4, 20)
    }
    var docks = city.count_total_buildings(BUILDING_DOCK)
    var og_extra = test597_can_place(cx - 1, cy - 2)

    game_features.set('gameplay_change_unlimited_docks', true)
    var enhanced_extra = test597_can_place(cx - 1, cy - 2)

    __log_info_native('[test:597] docks=' + docks + ' before=' + before.join() + ' og_extra=' + og_extra
        + ' enhanced_extra=' + enhanced_extra)
    __test597_ok = docks == 10 && before.indexOf(false) < 0 && og_extra == CAN_NOT_PLACE && enhanced_extra == CAN_PLACE
    __test_signal_ready()
}

function check_valid() {
    return __test597_ok
}
