function migration_with(feature, unemployment) {
    game_features.set('gameplay_change_migration_unemployment', feature)
    __test_sentiment_set(80)
    __city_labor.unemployment_percentage = unemployment
    var total = __test_migration_update_status()
    return { total: total, by_unemployment: __test_migration_percentage_by_unemployment() }
}

function run_test() {
    test_reload_city_session('data/default.map')

    var og = migration_with(false, 45)
    var enhanced = migration_with(true, 45)
    var enhanced_full = migration_with(true, 0)
    __log_info_native('[test:migration_unemployment] og=' + og.total + '/' + og.by_unemployment
        + ' enhanced=' + enhanced.total + '/' + enhanced.by_unemployment
        + ' enhanced_no_unemployment=' + enhanced_full.total + '/' + enhanced_full.by_unemployment)

    if (og.by_unemployment == 0 && og.total == 100) {
        __log_marker('migration_unemployment_og_sentiment_only_ok')
    }
    if (enhanced.by_unemployment < 0 && enhanced.total < og.total && enhanced_full.total == 100) {
        __log_marker('migration_unemployment_lowers_immigration_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] migration_unemployment_og_sentiment_only_ok')
        && __test_find_inlog('[test-marker] migration_unemployment_lowers_immigration_ok')
}
