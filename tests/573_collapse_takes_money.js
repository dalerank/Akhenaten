function collapse_cost(feature, type) {
    game_features.set('gameplay_change_random_mine_or_pit_collapses_take_money', feature)
    var bid = __test_building_create(type, -1, -1)
    if (!bid) {
        return -1
    }
    __test_run_ticks(1)
    var before = city.finance.treasury
    __test_building_destroy_by_enemy(bid)
    __test_run_ticks(1)
    return before - city.finance.treasury
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    var og = collapse_cost(false, BUILDING_COPPER_MINE)
    var enhanced = collapse_cost(true, BUILDING_COPPER_MINE)
    var enhanced_gems = collapse_cost(true, BUILDING_GEMSTONE_MINE)
    __log_info_native('[test:collapse_takes_money] copper og=' + og + ' enhanced=' + enhanced + ' gems enhanced=' + enhanced_gems)

    if (og == 0) {
        __log_marker('collapse_takes_money_og_free_ok')
    }
    if (enhanced == 250 && enhanced_gems == 250) {
        __log_marker('collapse_takes_money_charged_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] collapse_takes_money_og_free_ok')
        && __test_find_inlog('[test-marker] collapse_takes_money_charged_ok')
}
