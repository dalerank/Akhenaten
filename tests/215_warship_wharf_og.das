require tests/ships

// OG spawn_wharf: a warship wharf clears the place of its ship when another figure has it, seeks labor when few houses are
// near, and asks for a ship when it has workers but no ship.

[export]
function run_test() {
    let wharf = place_wharf(BuildingType.warship_wharf, 3, 15)
    check_wharf_walkers(wharf)
    request_ships(wharf)
    check(test_warships_requested() >= 1, "warships asked for, {test_warships_requested()}")
}
