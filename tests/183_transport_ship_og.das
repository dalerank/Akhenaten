require tests/ships

// OG transport ship: its company drowns with it, it evades by order and where it finds no berth, and with 15% of its hull
// or less it goes to a shipwright, which repairs it like a warship.

let SHIP = FigureType.transport_ship

function check_action(ship : int; want : TransportShipAction; what : string) {
    check_equal(figure_get_action_state(ship), int(want), what)
}

function check_drowns() {
    let transport = create_player_transport(4)
    check(test_formation_alive_count(transport.company) >= 1, "soldiers before the voyage")
    board(transport)
    test_figure_kill(transport.ship)
    check_equal(test_formation_alive_count(transport.company), 0, "soldiers after the ship sinks")
    check_equal(transport_ship_has_troops(transport.ship), 0, "soldiers on board of a sunk ship")
}

function check_evades() {
    let by_order = create_player_transport(2).ship
    transport_ship_set_evade(by_order)
    check_action(by_order, TransportShipAction.evading, "the ship evades by order")

    let ship = create_player_transport(1).ship
    let water = player_transport_water()
    transport_ship_move_to(ship, water.x + 2, water.y)
    check_action(ship, TransportShipAction.sailing, "the ship sails")
    test_figure_action_perform(ship)
    test_transport_ship_snap_to_destination(ship)
    test_figure_set_action(ship, int(TransportShipAction.sailing))
    test_figure_action_perform(ship)
    check_action(ship, TransportShipAction.evading, "the ship arrives where it has no berth")
}

function check_seeks_repair() {
    let yard = place_shipyard()
    let ship = create_figure(SHIP, map_center())
    test_figure_set_home(ship, yard)
    test_figure_set_action(ship, int(TransportShipAction.sailing))
    test_figure_set_damage(ship, 220)
    test_figure_action_perform(ship)
    check_action(ship, TransportShipAction.going_to_shipwright, "a ship with 220 of 250 points of damage")
}

[export]
function run_test() {
    check_drowns()
    check_evades()
    check_seeks_repair()
    let yard = place_shipyard()
    let ship = create_figure(SHIP, map_center())
    test_figure_set_home(ship, yard)
    check_repair(yard, ship)
}
