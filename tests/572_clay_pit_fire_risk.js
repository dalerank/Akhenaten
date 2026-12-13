function run_test() {
    test_ensure_city_session('data/default.map')
    __test_set_treasury(100000)
    var pit = __test_building_create(BUILDING_CLAY_PIT, -1, -1)

    game_features.set('gameplay_change_fire_risk_clay_pit_reduced', false)
    var og = __test_building_fire_risk_increase(pit, 20)
    game_features.set('gameplay_change_fire_risk_clay_pit_reduced', true)
    var enhanced = __test_building_fire_risk_increase(pit, 20)
    __log_info_native('[test:clay_pit_fire_risk] pit=' + pit + ' og=' + og + ' enhanced=' + enhanced)

    if (pit && og == 20) {
        __log_marker('clay_pit_fire_risk_og_full_ok')
    }
    if (pit && enhanced == 10) {
        __log_marker('clay_pit_fire_risk_halved_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] clay_pit_fire_risk_og_full_ok')
        && __test_find_inlog('[test-marker] clay_pit_fire_risk_halved_ok')
}
