require tests/ships

// OG ENEMY_WARSHIP_STAY_MONTHS: 4 months after its arrival an enemy warship leaves for the river exit and is gone there.

let ARRIVAL_MONTH = 10

[export]
function run_test() {
    start_lake_session()
    let center = map_center()
    let exit = center + int2(-7, 4)
    set_river(center + int2(7, 4), exit)
    test_simtime_set_month(ARRIVAL_MONTH)
    let leaving = int(ActionEnemyWarship.leaving)
    let ship = create_figure(FigureType.enemy_hittite_war_ship, center + int2(2, 4))
    for (month in range(ARRIVAL_MONTH, ARRIVAL_MONTH + 3)) {
        test_simtime_set_month(month % 12)
        test_figure_action_perform(ship)
        check_not_equal(test_figure_get_action(ship), leaving, "the action in the month {month % 12}")
    }

    test_simtime_set_month(2)
    test_figure_action_perform(ship)
    check_equal(test_figure_get_action(ship), leaving, "the action after 4 months")
    check_equal(figure_get_destination_tile(ship), exit, "the goal of the leaving warship")
    test_simtime_set_month(3)
    check(act_until(ship, 3000, $() => !is_alive(ship)), "the warship is gone")
    check_equal(test_figure_is_dying(ship), 0, "the warship does not sink")
}
