require tests/military

// OG figure_enemy_archer: it throws spears only in its first action, never in melee, and drowns on a flooded plain.

let ARCHER = FigureType.enemy_egyptian_archer

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(ARCHER)
    create_figure(FigureType.infantry, map_center() + int2(2, 0))
    let archer = create_figure(ARCHER, map_center())
    check(test_enemy_archer_fire_initial_missile(archer) != 0, "one spear in the first action, none in melee")
    city_remove_figures(int(ARCHER))
    check(!is_alive(create_on_flooded_ground(ARCHER)), "the archer drowns")
}
