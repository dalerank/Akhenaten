require tests/integral_test

function check_moves(dock, workers : int; moves : bool) {
    test_building_set_workers(dock, workers)
    building_at(dock).play_animation = !moves
    test_building_call(dock, "update_animation")
    check_equal(building_at(dock).play_animation, moves, "the dock moves with {workers} workers")
}

function check_people(dock, ship : int; action : TradeShipAction; animation : string) {
    test_figure_set_action(ship, int(action))
    test_building_call(dock, "update_graphic")
    let key = string(test_building_anim_key(dock))
    check(starts_with(key, animation), "the people of the dock with a ship {action}: {key}, want {animation}")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(500000)
    allow_building(BuildingType.dock)
    let dock = create_building(BuildingType.dock)
    check_equal(test_dock_trade_ship(dock), 0, "the ship of a new dock")
    let ship = create_figure(FigureType.trade_ship)
    test_dock_set_trade_ship(dock, ship)
    check_equal(test_dock_trade_ship(dock), ship, "the ship of the dock")
    check_moves(dock, 0, false)
    check_moves(dock, 12, true)
    check_people(dock, ship, TradeShipAction.going_to_dock, "wait")
    check_people(dock, ship, TradeShipAction.moored, "work")
    check_people(dock, ship, TradeShipAction.leaving, "wait")
}
