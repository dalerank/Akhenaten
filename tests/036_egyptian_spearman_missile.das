require tests/military

// A spearman's missile starts from the spearman's own tile and knows its shooter, not from the tile of its target.

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(FigureType.enemy_egyptian_spear)
    let center = map_center()
    create_figure(FigureType.infantry, center + int2(2, 0))
    for (kind, y in fixed_array(FigureType.enemy_egyptian_spear, FigureType.enemy_kingdome_javelin), count()) {
        let spearman = create_figure(kind, center + int2(0, y))
        check(test_spearman_fire_initial_missile(spearman) != 0, "{kind} shoots from its own tile")
    }
}
