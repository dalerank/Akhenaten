require tests/ships

// OG warship: the action of every order, and with a low hull the ship goes to a shipwright by itself.

let ANY = -1

enum WarshipMode {
    waiting = 16
    engaging = 22
}

function check_warship(ship : int; action : WarshipAction; mode : int; what : string) {
    check_equal(test_figure_get_action(ship), int(action), "the action {what}")
    if (mode != ANY) {
        check_equal(test_warship_get_secondary_action(ship), mode, "the mode {what}")
    }
}

[export]
function run_test() {
    let yard = place_shipyard()
    let ship = test_spawn_warship_on_water()
    check(ship != 0, "a warship on the water")
    check_warship(ship, WarshipAction.waiting, int(WarshipMode.waiting), "without an order")
    test_warship_set_order(ship, int(WarshipOrder.seek_and_destroy))
    check_warship(ship, WarshipAction.hunting, int(WarshipMode.waiting), "that seeks enemies")
    test_warship_set_order(ship, int(WarshipOrder.engage_nearby))
    check_warship(ship, WarshipAction.patrolling, int(WarshipMode.engaging), "that engages enemies near it")
    test_warship_set_order(ship, int(WarshipOrder.hold_position))
    check_warship(ship, WarshipAction.docked, ANY, "that holds its position")

    test_shipyard_set_water_access_to_figure(yard, ship)
    test_warship_force_low_hull(ship)
    test_figure_action_perform(ship)
    let action = test_figure_get_action(ship)
    let repair = action == int(WarshipAction.going_to_dock) || action == int(WarshipAction.queued_at_dock)
    check(repair, "a damaged warship goes for repair, action {action}")
}
