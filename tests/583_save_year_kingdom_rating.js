function kingdom_year_delta(feature) {
    game_features.set('gameplay_save_year_kingdome_rating', feature)
    __test_finance_last_year_set('tribute_not_paid_last_year', 0)
    __test_finance_last_year_set('tribute_not_paid_total_years', 0)
    __test_finance_last_year_set('income_total', 1000)
    __test_finance_last_year_set('expenses_total', 1000)
    __test_kingdom_set_rating(50)
    __test_city_ratings_update(1)
    return __test_kingdom_rating() - 50
}

function run_test() {
    test_ensure_city_session('data/default.map')
    var open_play0 = scenario.is_open_play
    scenario.is_open_play = false
    __test_simtime_set_month(1)

    var og = kingdom_year_delta(false)
    var enhanced = kingdom_year_delta(true)
    scenario.is_open_play = open_play0
    __log_info_native('[test:save_year_kingdom_rating] yearly delta: og=' + og + ' enhanced=' + enhanced)

    if (enhanced - og == 1) {
        __log_marker('save_year_kingdom_rating_no_yearly_decay_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] save_year_kingdom_rating_no_yearly_decay_ok')
}
