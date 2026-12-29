require tests/military

// OG figure_egyptian_camel: it throws spears only in its first action, never in melee, and does not drown.

let CAMEL = FigureType.enemy_egyptian_camel

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(CAMEL)
    create_figure(FigureType.infantry, map_center() + int2(2, 0))
    let camel = create_figure(CAMEL, map_center())
    check(test_enemy_archer_fire_initial_missile(camel) != 0, "one spear in the first action, none in melee")
    city_remove_figures(int(CAMEL))
    check(is_alive(create_on_flooded_ground(CAMEL)), "the camel does not drown")
}
