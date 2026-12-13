function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)
    if (!__scenario_building_allowed(BUILDING_GRAIN_FARM)) {
        __scenario_building_allow(BUILDING_GRAIN_FARM, true)
    }
    var farm = test_farm_place(BUILDING_GRAIN_FARM, TERRAIN_MEADOW)
    if (!farm) {
        __log_info_native('[test:fix_farm_produce] farm placement failed')
        __test_signal_ready()
        return
    }
    __building_farm_set_progress(farm, 1990)

    game_features.set('gameplay_fix_farm_produce_quantity', false)
    var og = __building_farm_expected_produce(farm)
    game_features.set('gameplay_fix_farm_produce_quantity', true)
    var fixed = __building_farm_expected_produce(farm)
    __log_info_native('[test:fix_farm_produce] progress 1990: og=' + og + ' fixed=' + fixed)

    if (og == 792) {
        __log_marker('fix_farm_produce_og_rounds_down_ok')
    }
    if (fixed == 796) {
        __log_marker('fix_farm_produce_full_progress_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] fix_farm_produce_og_rounds_down_ok')
        && __test_find_inlog('[test-marker] fix_farm_produce_full_progress_ok')
}
