function run_test() {
    test_ensure_city_session('data/default.map')
    __test_set_treasury(100000)
    if (!__scenario_building_allowed(BUILDING_RECRUITER)) {
        __scenario_building_allow(BUILDING_RECRUITER, true)
    }

    game_features.set('gameplay_change_multiple_barracks', false)
    var first = test_building_place(BUILDING_RECRUITER, -1, -1)
    var og_second = test_building_place(BUILDING_RECRUITER, -1, -1)
    game_features.set('gameplay_change_multiple_barracks', true)
    var enhanced_second = test_building_place(BUILDING_RECRUITER, -1, -1)
    __log_info_native('[test:multiple_barracks] first=' + first + ' og_second=' + og_second
        + ' enhanced_second=' + enhanced_second)

    if (first && !og_second) {
        __log_marker('multiple_barracks_og_unique_ok')
    }
    if (first && enhanced_second && enhanced_second != first) {
        __log_marker('multiple_barracks_second_placed_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] multiple_barracks_og_unique_ok')
        && __test_find_inlog('[test-marker] multiple_barracks_second_placed_ok')
}
