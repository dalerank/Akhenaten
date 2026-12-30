require tests/ships

// OG ship_action_start: with 15% of its hull or less a warship evades: it waits 75 ticks and sails away from a ship of the
// player within 18 tiles, or patrols when there is none. Without a hull it sinks.

let WAR_SHIP = FigureType.enemy_hittite_war_ship

function start_war() : int {
    start_lake_session(int2(24, 10))
    let center = map_center()
    set_river(center + int2(9, 5), center + int2(-9, 5))
    return create_figure(WAR_SHIP, center + int2(0, 5))
}

function damage_ship(ship, damage : int) {
    test_figure_set_damage(ship, damage)
    test_figure_action_perform(ship)
}

[export]
function run_test() {
    let ship = start_war()
    let evading = int(ActionEnemyWarship.evading)
    damage_ship(ship, 200)
    check_not_equal(test_figure_get_action(ship), evading, "the action with 20% of the hull")
    damage_ship(ship, 212)
    check_equal(test_figure_get_action(ship), evading, "the action with 15% of the hull")
    create_figure(FigureType.warship, map_center() + int2(-4, 5))
    let stopped = act_until(ship, 80, $() => test_figure_get_action(ship) != evading)
    check(!stopped, "the ship evades for 80 ticks")
    let goal = figure_get_destination_tile(ship)
    check(goal.x > map_center().x, "the ship flees to the east, {goal}")

    let lonely = start_war()
    test_figure_set_damage(lonely, 220)
    let patrols = act_until(lonely, 80, $() => test_figure_get_action(lonely) == int(ActionEnemyWarship.patrolling))
    check(patrols, "the ship patrols when nobody is near")
    damage_ship(lonely, 250)
    check(test_figure_is_dying(lonely) != 0, "the ship sinks")
}
