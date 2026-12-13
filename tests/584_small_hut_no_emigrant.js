function run_test() {
    test_reload_city_session('data/default.map')
    var hut = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, -1, -1)
    if (!hut || __test_house_set_population(hut, 4) < 1) {
        __log_info_native('[test:small_hut_no_emigrant] house setup failed hut=' + hut)
        __test_signal_ready()
        return
    }

    game_features.set('gameplay_change_small_hut_not_create_emigrant', false)
    var og = __test_migration_send_emigrants(4)
    game_features.set('gameplay_change_small_hut_not_create_emigrant', true)
    var enhanced = __test_migration_send_emigrants(4)
    __log_info_native('[test:small_hut_no_emigrant] sent og=' + og + ' enhanced=' + enhanced)

    if (og == 4) {
        __log_marker('small_hut_og_emigrates_ok')
    }
    if (enhanced == 0) {
        __log_marker('small_hut_enhanced_stays_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] small_hut_og_emigrates_ok')
        && __test_find_inlog('[test-marker] small_hut_enhanced_stays_ok')
}
