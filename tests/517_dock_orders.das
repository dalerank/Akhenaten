require tests/integral_test

let SMART_ROUTING = "gameplay_change_dock_smart_routing"
let POTTERY = Resource.pottery
let BEER = Resource.beer

function accept_all(dock : int) {
    emit(event_player_dock_accept_all(bid = dock))
    test_process_events()
}

function accept_only(dock : int; goods : array<Resource>) {
    emit(event_player_dock_accept_none(bid = dock))
    for (resource in goods) {
        emit(event_player_dock_toggle_good(bid = dock, resource = resource))
    }
    test_process_events()
}

function check_accepts(dock : int; first, second : Resource; goods : int; what : string) {
    check_equal(test_dock_match_score(dock, int(first), int(second), 0), goods, "goods a dock takes, {what}")
    check_equal(test_dock_any_match(dock, int(first), int(second), 0), goods > 0, "a dock takes a ship, {what}")
}

function create_trade_ship() : int {
    let ship = create_figure(FigureType.trade_ship)
    for (city in range(1, 80)) {
        if (test_empire_city_trade_only(city, POTTERY, 1500) >= 0) {
            test_empire_city_add_trade(city, BEER, 1500)
            test_trade_ship_set_city(ship, city)
            return ship
        }
    }
    check(false, "a city that trades")
    return ship
}

function set_trade(import_pottery, export_beer : bool) {
    test_city_set_yards_stored(POTTERY, 0)
    test_city_set_yards_stored(BEER, 1000)
    test_city_set_trade(POTTERY, int(import_pottery ? TradeStatus.import : TradeStatus.none), 1000)
    test_city_set_trade(BEER, int(export_beer ? TradeStatus.export : TradeStatus.none), 500)
}

function check_orders(dock : int) {
    check_accepts(dock, POTTERY, BEER, 2, "a new dock")
    accept_only(dock, [])
    check(!test_dock_accepts_any_goods(dock), "a dock without goods")
    check_accepts(dock, POTTERY, BEER, 0, "without goods")
    accept_all(dock)
    check(test_dock_accepts_any_goods(dock), "a dock with all goods")
    check_accepts(dock, POTTERY, BEER, 2, "with all goods")
    accept_only(dock, [POTTERY])
    check_accepts(dock, POTTERY, BEER, 1, "with pottery only")
    check_accepts(dock, BEER, Resource.linen, 0, "with pottery only, for beer and linen")
    accept_only(dock, [POTTERY, BEER])
    check_accepts(dock, POTTERY, BEER, 2, "with pottery and beer")
}

function check_scores(dock, second, ship : int) {
    for (imports, exports, score in fixed_array(true, false, true), fixed_array(true, true, false), fixed_array(3, 1, 2)) {
        set_trade(imports, exports)
        check_equal(dock_score_for_ship(dock, ship), score, "the score, pottery comes in {imports}, beer goes out {exports}")
    }
    accept_only(second, [BEER])
    accept_only(dock, [POTTERY])
    set_trade(true, true)
    check_equal(dock_score_for_ship(dock, ship), 2, "the score of the dock for pottery")
    check_equal(dock_score_for_ship(second, ship), 1, "the score of the dock for beer")
}

function check_routing(dock, second, ship : int) {
    accept_all(dock)
    check(dock_score_for_ship(dock, ship) >= 0, "the score of a dock with all goods")
    for (id in fixed_array(dock, second)) {
        test_building_set_workers(id, 12)
        accept_only(id, [])
    }
    set_feature(SMART_ROUTING, true)
    check_equal(ship_to_free_dock(ship), 0, "the dock of a ship when no dock takes goods")
    set_feature(SMART_ROUTING, false)
    let free = ship_to_free_dock(ship)
    check(free == dock || free == second, "OG: the dock of a ship when no dock takes goods, {free}")
    check(dock_yard_distance(dock) >= 0, "the way from the dock to a yard")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(500000)
    allow_building(BuildingType.dock)
    let dock = create_building(BuildingType.dock)
    check_orders(dock)
    let ship = create_trade_ship()
    let second = create_building(BuildingType.dock, building_tile(dock) + int2(10, 0))
    check_not_equal(second, dock, "the second dock")
    check_scores(dock, second, ship)
    check_routing(dock, second, ship)
}
