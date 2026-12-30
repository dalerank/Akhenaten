require tests/ships

// OG legion_requests: a company on board goes to a battle of the Kingdom by ship, leaves the map at the river entry, comes
// back after the battle and lands.

let EVENT = 42

function check_action(ship : int; want : TransportShipAction; what : string) {
    check_equal(figure_get_action_state(ship), int(want), what)
}

function arrive(ship : int) {
    test_transport_ship_snap_to_destination(ship)
    for (_ in range(10)) {
        test_figure_action_perform(ship)
    }
}

[export]
function run_test() {
    let transport = create_player_transport(4)
    let ship = transport.ship
    let company = transport.company
    let entry = player_transport_water() + int2(1, 0)
    set_river(entry, int2(-1))
    board(transport)

    get_formation(company).empire_service = true
    test_legion_dispatch_to_request(EVENT)
    check_equal(int(get_formation(company).request_event_id), EVENT, "the event of the company")
    check_equal(test_transport_ship_request_event_id(ship), EVENT, "the event of the ship")
    check_action(ship, TransportShipAction.going_to_request, "the ship leaves for the battle")
    check(test_formation_request_strength(EVENT) > 0, "the strength of the company")
    arrive(ship)
    check_action(ship, TransportShipAction.away_on_request, "the ship is away")
    check(transport_ship_has_troops(ship) != 0, "the company is on board while away")

    test_legion_return_from_request(EVENT)
    check_action(ship, TransportShipAction.returning_from_request, "the ship comes back")
    check_equal(int(get_formation(company).request_event_id), -1, "the event of the company after the battle")
    arrive(ship)
    check_equal(transport_ship_has_troops(ship), 0, "soldiers on board after the return")
    check(test_formation_alive_count(company) >= 1, "the company is home")
}
