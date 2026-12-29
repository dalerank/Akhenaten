// DO4: Dock per-good orders — any-match, accept-none, overlap score.
//
// Markers:
//   [test-marker] dock_orders_any_match_ok
//   [test-marker] dock_orders_none_ok
//   [test-marker] dock_orders_restore_ok
//   [test-marker] dock_orders_score_ok
//   [test-marker] dock_orders_accept_all_ok
//   [test-marker] dock_orders_weight_ok
//   [test-marker] dock_orders_ship_ok

function test517_accept_all(bid) {
    emit event_player_dock_accept_all{ bid: bid }
    __test_process_events()
}

function test517_accept_only(bid, goods) {
    emit event_player_dock_accept_none{ bid: bid }
    for (var i = 0; i < goods.length; i++) {
        emit event_player_dock_toggle_good{ bid: bid, resource: goods[i] }
    }
    __test_process_events()
}

function test517_ship_from_trading_city() {
    var ship = test_figure_create(FIGURE_TRADE_SHIP)
    for (var id = 1; ship && id < 80; id++) {
        if (__test_empire_city_trade_only(id, RESOURCE_POTTERY, 1500) >= 0) {
            __test_empire_city_add_trade(id, RESOURCE_BEER, 1500)
            __test_trade_ship_set_city(ship, id)
            return ship
        }
    }
    return 0
}

function test517_set_trade(imports_pottery, exports_beer) {
    __test_city_set_yards_stored(RESOURCE_POTTERY, 0)
    __test_city_set_yards_stored(RESOURCE_BEER, 1000)
    __test_city_set_trade(RESOURCE_POTTERY, imports_pottery ? TRADE_STATUS_IMPORT : TRADE_STATUS_NONE, 1000)
    __test_city_set_trade(RESOURCE_BEER, exports_beer ? TRADE_STATUS_EXPORT : TRADE_STATUS_NONE, 500)
}

function run_test() {
    __log_info_native('[test:517] dock orders any-match')

    test_ensure_city_session('data/default.map')
    __test_set_treasury(500000)

    if (!__scenario_building_allowed(BUILDING_DOCK)) {
        __scenario_building_allow(BUILDING_DOCK, true)
    }

    var bid = __test_building_create(BUILDING_DOCK, -1, -1)
    if (!bid) {
        __log_info_native('[test:517] dock create failed')
        __test_signal_ready()
        return
    }

    // Fresh dock = accept all → matches pottery+beer
    if (!__test_dock_any_match(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0)) {
        __log_info_native('[test:517] accept-all should match partner goods')
        __test_signal_ready()
        return
    }
    if (__test_dock_match_score(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0) !== 2) {
        __log_info_native('[test:517] accept-all score expected 2, got ' + __test_dock_match_score(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0))
        __test_signal_ready()
        return
    }
    __log_marker('dock_orders_accept_all_ok')

    test517_accept_only(bid, [])
    if (__test_dock_accepts_any_goods(bid)) {
        __log_info_native('[test:517] accept-none should clear accepts_any_goods')
        __test_signal_ready()
        return
    }
    if (__test_dock_any_match(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0)) {
        __log_info_native('[test:517] accept-none should reject ships')
        __test_signal_ready()
        return
    }
    if (__test_dock_match_score(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0) !== 0) {
        __log_info_native('[test:517] accept-none score expected 0')
        __test_signal_ready()
        return
    }
    __log_marker('dock_orders_none_ok')

    test517_accept_all(bid)
    if (!__test_dock_accepts_any_goods(bid)) {
        __log_info_native('[test:517] accept_all_goods should restore accepts_any_goods')
        __test_signal_ready()
        return
    }
    if (!__test_dock_any_match(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0)) {
        __log_info_native('[test:517] accept_all_goods should match partner goods again')
        __test_signal_ready()
        return
    }
    __log_marker('dock_orders_restore_ok')

    test517_accept_only(bid, [RESOURCE_POTTERY])
    if (!__test_dock_any_match(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0)) {
        __log_info_native('[test:517] pottery-only should any-match partner pottery+beer')
        __test_signal_ready()
        return
    }
    if (__test_dock_any_match(bid, RESOURCE_BEER, RESOURCE_LINEN, 0)) {
        __log_info_native('[test:517] pottery-only must not match beer+linen')
        __test_signal_ready()
        return
    }
    __log_marker('dock_orders_any_match_ok')

    if (__test_dock_match_score(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0) !== 1) {
        __log_info_native('[test:517] pottery-only score expected 1')
        __test_signal_ready()
        return
    }
    test517_accept_only(bid, [RESOURCE_POTTERY, RESOURCE_BEER])
    if (__test_dock_match_score(bid, RESOURCE_POTTERY, RESOURCE_BEER, 0) !== 2) {
        __log_info_native('[test:517] pottery+beer score expected 2')
        __test_signal_ready()
        return
    }
    __log_marker('dock_orders_score_ok')

    // Weighted: import match ×2, export-only ×1 — import pier beats export-only pier.
    // pottery import + beer export with both accepted → 2+1=3
    var ship = test517_ship_from_trading_city()
    if (!ship) {
        __log_info_native('[test:517] trade ship create failed')
        __test_signal_ready()
        return
    }
    test517_set_trade(true, true)
    var weighted = __test_dock_match_score_for_ship(bid, ship)
    if (weighted !== 3) {
        __log_info_native('[test:517] weighted pottery-import+beer-export expected 3, got ' + weighted)
        __test_signal_ready()
        return
    }
    test517_set_trade(false, true)
    if (__test_dock_match_score_for_ship(bid, ship) !== 1) {
        __log_info_native('[test:517] export-only beer expected weight 1')
        __test_signal_ready()
        return
    }
    test517_set_trade(true, false)
    if (__test_dock_match_score_for_ship(bid, ship) !== 2) {
        __log_info_native('[test:517] import-only pottery expected weight 2')
        __test_signal_ready()
        return
    }

    // Two docks: pottery specialist scores higher on pottery import than beer specialist.
    var dock_tile = __building_tile(bid)
    var bid2 = __test_building_create(BUILDING_DOCK, dock_tile.x + 10, dock_tile.y)
    if (!bid2 || bid2 === bid) {
        __log_info_native('[test:517] second dock create failed bid2=' + bid2 + ' bid=' + bid)
        __test_signal_ready()
        return
    }
    test517_accept_only(bid2, [RESOURCE_BEER])
    test517_accept_only(bid, [RESOURCE_POTTERY])

    test517_set_trade(true, true)
    var pottery_dock = __test_dock_match_score_for_ship(bid, ship)
    var beer_dock = __test_dock_match_score_for_ship(bid2, ship)
    if (!(pottery_dock > beer_dock)) {
        __log_info_native('[test:517] pottery dock should outscore beer dock for pottery-import+beer-export (got ' + pottery_dock + ' vs ' + beer_dock + ')')
        __test_signal_ready()
        return
    }
    __log_marker('dock_orders_weight_ok')

    // Ship integration (lite): match_score_for_ship + smart-routing free-dock filter.
    test517_accept_all(bid)
    test517_accept_only(bid2, [])
    var ship_score = __test_dock_match_score_for_ship(bid, ship)
    if (ship_score < 0) {
        __log_info_native('[test:517] match_score_for_ship failed')
        __test_signal_ready()
        return
    }

    __test_building_set_workers(bid, 12)
    __test_building_set_workers(bid2, 12)

    var prev_smart = game_features.get('gameplay_change_dock_smart_routing')
    game_features.set('gameplay_change_dock_smart_routing', true)
    test517_accept_only(bid, [])
    test517_accept_only(bid2, [])
    if (__test_map_get_free_dock(ship) !== 0) {
        __log_info_native('[test:517] smart: accept-none dock must not be chosen as free destination')
        game_features.set('gameplay_change_dock_smart_routing', prev_smart)
        __test_signal_ready()
        return
    }
    game_features.set('gameplay_change_dock_smart_routing', false)
    // OG linear list: staffed docks are eligible even with accept-none.
    var og_free = __test_map_get_free_dock(ship)
    if (og_free !== bid && og_free !== bid2) {
        __log_info_native('[test:517] OG free dock expected staffed pier, got ' + og_free)
        game_features.set('gameplay_change_dock_smart_routing', prev_smart)
        __test_signal_ready()
        return
    }
    game_features.set('gameplay_change_dock_smart_routing', prev_smart)

    // yard_proximity is defined (10000 if no road/SY); must not crash.
    if (__test_dock_yard_proximity(bid) < 0) {
        __log_info_native('[test:517] yard_proximity failed')
        __test_signal_ready()
        return
    }
    __log_marker('dock_orders_ship_ok')

    __test_signal_ready()
}

function check_valid() {
    var markers = [
        'dock_orders_accept_all_ok',
        'dock_orders_none_ok',
        'dock_orders_restore_ok',
        'dock_orders_any_match_ok',
        'dock_orders_score_ok',
        'dock_orders_weight_ok',
        'dock_orders_ship_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        var marker = '[test-marker] ' + markers[i]
        if (!__test_find_inlog(marker)) {
            __log_info_native('[test:517] missing marker: ' + marker)
            return false
        }
    }
    return true
}
