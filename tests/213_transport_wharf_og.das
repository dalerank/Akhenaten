require tests/ships

// OG spawn_wharf: a transport wharf clears the place of its ship when another figure has it, seeks labor when few houses are
// near, and asks for a ship when it has workers but no ship.

[export]
function run_test() {
    let wharf = place_wharf(BuildingType.transport_wharf, 2, 5)
    check_wharf_walkers(wharf)
    request_ships(wharf)
    check(test_transport_ships_requested() >= 1, "transports asked for, {test_transport_ships_requested()}")
}
