require tests/ships

[export]
function run_test() {
    let wharf = place_wharf(BuildingType.transport_wharf, 2, 5)
    check_wharf_walkers(wharf)
    request_ships(wharf)
    check(test_transport_ships_requested() >= 1, "transports asked for, {test_transport_ships_requested()}")
}
