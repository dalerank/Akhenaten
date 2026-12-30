require tests/ships

// OG figure_warship_find_enemy_at: a warship prefers a loaded transport, and the soldiers go down with it. With 15% of
// its hull or less a transport evades.

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    var ship = start_sea_invasion(16)[0]
    let warship = create_figure(FigureType.warship, figure_get_tile(ship))
    check_equal(test_warship_find_enemy(warship, 30), ship, "the target of the warship")
    test_figure_set_damage(ship, 99)
    for (_ in range(50)) {
        if (is_afloat(ship)) {
            test_warship_ram(warship)
        }
    }
    check(test_figure_is_dying(ship) != 0, "the transport sinks")
    for (_ in range(300)) {
        if (test_figure_is_dying(ship) != 0) {
            test_figure_action_perform_dying(ship)
        }
    }
    check(!is_alive(ship) && test_figure_is_dying(ship) == 0, "the transport is gone")
    check_equal(test_count_enemy_figures(), 0, "soldiers of the sunk transport")

    ship = start_sea_invasion(16)[0]
    test_figure_set_damage(ship, 90)
    test_figure_action_perform(ship)
    check_equal(test_figure_get_action(ship), int(ActionEnemyTransport.evading), "the action with 10% of the hull")
    check(test_enemy_transport_has_troops(ship) != 0, "soldiers on board of the damaged transport")
}
