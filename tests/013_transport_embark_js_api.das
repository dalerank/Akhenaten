require tests/ships

// The player's transport takes a company on board, sails and lands it by itself where it arrives.

[export]
function run_test() {
    let transport = create_player_transport(4)
    let ship = transport.ship
    board(transport)
    let water = player_transport_water()
    transport_ship_sail_to(ship, water.x + 2, water.y)
    test_transport_ship_snap_to_destination(ship)
    check(act_until(ship, 20, $() => transport_ship_has_troops(ship) == 0), "the company lands")
}
