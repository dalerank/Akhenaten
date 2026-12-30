require tests/military

[export]
function run_test() {
    test_ensure_city_session()
    check_enemy_class(FigureType.enemy_egyptian_spear)
    check_enemy_class(FigureType.enemy_egyptian_fast_sword)
    check_enemy_class(FigureType.enemy_egyptian_sword)
    check_enemy_class(FigureType.enemy_egyptian_heavy_sword)
    check_enemy_class(FigureType.enemy_egyptian_axe)
}
