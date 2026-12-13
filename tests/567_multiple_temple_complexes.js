function run_test() {
    test_ensure_city_session('data/default.map')
    __test_set_treasury(1000000)
    var types = [BUILDING_TEMPLE_COMPLEX_PTAH, BUILDING_TEMPLE_COMPLEX_RA, BUILDING_TEMPLE_COMPLEX_OSIRIS,
        BUILDING_TEMPLE_COMPLEX_SETH, BUILDING_TEMPLE_COMPLEX_BAST]
    for (var i = 0; i < types.length; i++) {
        __scenario_building_allow(types[i], true)
    }

    game_features.set('gameplay_change_multiple_temple_complexes', false)
    var first = test_building_place(BUILDING_TEMPLE_COMPLEX_PTAH, -1, -1)
    var og_second = test_building_place(BUILDING_TEMPLE_COMPLEX_RA, -1, -1)
    __log_info_native('[test:multiple_temple_complexes] og: first=' + first + ' second=' + og_second)
    if (first && !og_second) {
        __log_marker('multiple_temple_complexes_og_one_ok')
    }

    game_features.set('gameplay_change_multiple_temple_complexes', true)
    var placed = 1
    for (var t = 1; t < types.length; t++) {
        var bid = test_building_place(types[t], -1, -1)
        __log_info_native('[test:multiple_temple_complexes] enhanced: type=' + types[t] + ' bid=' + bid)
        if (bid && __building_type(bid) == types[t]) {
            placed++
        }
    }
    if (first && placed == types.length) {
        __log_marker('multiple_temple_complexes_all_five_placed_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] multiple_temple_complexes_og_one_ok')
        && __test_find_inlog('[test-marker] multiple_temple_complexes_all_five_placed_ok')
}
