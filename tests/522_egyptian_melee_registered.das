require tests/military

// The swordsmen and axemen of Egypt are in no army, but a mission, a save or the console may bring them: each has an enemy
// class.

[export]
function run_test() {
    test_ensure_city_session()
    check_enemy_class(FigureType.enemy_egyptian_spear)
    check_enemy_class(FigureType.enemy_egyptian_fast_sword)
    check_enemy_class(FigureType.enemy_egyptian_sword)
    check_enemy_class(FigureType.enemy_egyptian_heavy_sword)
    check_enemy_class(FigureType.enemy_egyptian_axe)
}
