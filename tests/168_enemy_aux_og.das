require tests/military

// OG figure_enemy_fast_sword: the first action makes it visible and waits 50 ticks; it drowns on a flooded plain.

let SWORDSMAN = FigureType.enemy_barbarian_sword

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(SWORDSMAN)
    let swordsman = create_figure(SWORDSMAN, map_center())
    test_figure_set_action(swordsman, int(ActionEnemyFastSword.initial))
    test_figure_set_wait_ticks(swordsman, 1)
    test_figure_set_visible(swordsman, 0)
    check_equal(test_figure_is_visible(swordsman), 0, "the swordsman is hidden before its first action")
    test_figure_action_perform(swordsman)
    check_equal(test_figure_get_wait_ticks(swordsman), 50, "the wait after the first action")
    check_equal(test_figure_is_visible(swordsman), 1, "the swordsman is visible after its first action")
    city_remove_figures(int(SWORDSMAN))
    check(!is_alive(create_on_flooded_ground(SWORDSMAN)), "the swordsman drowns")
}
