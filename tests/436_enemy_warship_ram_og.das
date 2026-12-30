require tests/ships

// OG enemy_warship_ram: before 3 straight steps a warship hits a ship on its tile for 20% of its attack, 20 less when that
// ship is docked. Then it looks for a target; the ram costs it nothing.

struct Ram {
    attacker : int
    target : int
}

function ram(target_action : WarshipAction = WarshipAction.waiting) : Ram {
    start_lake_session(int2(24, 10))
    let center = map_center()
    let goal = center + int2(9, 5)
    set_river(goal, center + int2(-9, 5))
    let battle = Ram(attacker = create_figure(FigureType.enemy_hittite_war_ship, center + int2(0, 5)),
        target = create_figure(FigureType.warship, center + int2(0, 5)))
    test_figure_set_direction(battle.target, DIR_TOP_RIGHT)
    if (target_action != WarshipAction.waiting) {
        test_figure_set_action(battle.target, int(target_action))
    }
    test_figure_set_direction(battle.attacker, DIR_BOTTOM_RIGHT)
    test_figure_set_destination(battle.attacker, goal.x, goal.y)
    test_figure_set_action(battle.attacker, int(ActionEnemyWarship.ramming))
    test_figure_action_perform(battle.attacker)
    check_equal(test_figure_get_action(battle.attacker), int(ActionEnemyWarship.attacking), "the action after the ram")
    return battle
}

[export]
function run_test() {
    let battle = ram()
    check_equal(test_figure_get_damage(battle.target), 20, "the damage of the ship that is hit")
    check_equal(test_figure_get_damage(battle.attacker), 0, "the damage of the attacker")
    check_equal(test_figure_get_damage(ram(WarshipAction.docked).target), 0, "the damage of a docked ship")
}
