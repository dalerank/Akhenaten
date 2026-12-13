function disaster_collapsed_mines(feature, tag) {
    test_reload_city_session('data/default.map')
    game_features.set('gameplay_change_disaster_events_use_amount', feature)
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    var mines = []
    for (var i = 0; i < 3; i++) {
        var bid = __test_building_create(BUILDING_GOLD_MINE, cx + i * 4, cy)
        if (bid) {
            mines.push(bid)
        }
    }
    if (mines.length != 3) {
        return -1
    }
    city.create_chain_event({ tag_id: tag, type: EVENT_TYPE_GOLD_MINE_COLLAPSE, amount: 3, trigger: EVENT_TRIGGER_ONCE }).execute()
    var collapsed = 0
    for (var m = 0; m < mines.length; m++) {
        if (__test_building_is_rubble(mines[m])) {
            collapsed++
        }
    }
    return collapsed
}

function run_test() {
    var og = disaster_collapsed_mines(false, 9101)
    var enhanced = disaster_collapsed_mines(true, 9102)
    __log_info_native('[test:disaster_events_amount] gold mine collapse amount 3: og=' + og + ' enhanced=' + enhanced)

    if (og == 1) {
        __log_marker('disaster_events_amount_og_one_ok')
    }
    if (enhanced == 3) {
        __log_marker('disaster_events_amount_uses_amount_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] disaster_events_amount_og_one_ok')
        && __test_find_inlog('[test-marker] disaster_events_amount_uses_amount_ok')
}
