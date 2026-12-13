function run_test() {
    test_ensure_city_session('data/default.map')
    __test_set_treasury(1000000)
    var allow = [BUILDING_RECRUITER, BUILDING_FORT_INFANTRY, BUILDING_FORT_GROUND]
    for (var a = 0; a < allow.length; a++) {
        if (!__scenario_building_allowed(allow[a])) {
            __scenario_building_allow(allow[a], true)
        }
    }

    game_features.set('gameplay_enable_extra_forts', false)
    var og_max = city.max_forts
    var placed = 0
    for (var i = 0; i < og_max; i++) {
        if (test_building_place(BUILDING_FORT_INFANTRY, -1, -1)) {
            placed++
        }
    }
    var og_extra = test_building_place(BUILDING_FORT_INFANTRY, -1, -1)

    game_features.set('gameplay_enable_extra_forts', true)
    var enhanced_max = city.max_forts
    var enhanced_extra = test_building_place(BUILDING_FORT_INFANTRY, -1, -1)
    __log_info_native('[test:extra_forts] og_max=' + og_max + ' placed=' + placed + ' og_extra=' + og_extra
        + ' enhanced_max=' + enhanced_max + ' enhanced_extra=' + enhanced_extra + ' forts=' + city.num_forts)

    if (og_max == 6 && placed == 6 && !og_extra) {
        __log_marker('extra_forts_og_limit_ok')
    }
    if (enhanced_max == 10 && enhanced_extra && city.num_forts == 7) {
        __log_marker('extra_forts_seventh_fort_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] extra_forts_og_limit_ok')
        && __test_find_inlog('[test-marker] extra_forts_seventh_fort_ok')
}
