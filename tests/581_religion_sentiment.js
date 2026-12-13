function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_god_status(GOD_RA, 1)

    game_features.set('gameplay_change_religion_coverage_influence_sentiment', false)
    var og = __test_sentiment_religion_contribution()
    game_features.set('gameplay_change_religion_coverage_influence_sentiment', true)
    var enhanced = __test_sentiment_religion_contribution()
    __log_info_native('[test:religion_sentiment] no temples: og=' + og + ' enhanced=' + enhanced)

    if (og == 0) {
        __log_marker('religion_sentiment_og_none_ok')
    }
    if (enhanced == -3) {
        __log_marker('religion_sentiment_uncovered_gods_lower_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] religion_sentiment_og_none_ok')
        && __test_find_inlog('[test-marker] religion_sentiment_uncovered_gods_lower_ok')
}
