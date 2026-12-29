require tests/military

// The army Pharaoh sends for a low Kingdom rating has figure types of its own, counted apart from other enemies.

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(FigureType.enemy_egyptian_spear)
    for (kind, i in ROYAL_ARMY, count()) {
        check_enemy_class(kind)
        create_enemy(kind, map_center() + int2(i, 0))
    }
    check(test_city_kingdome_soldiers() >= length(ROYAL_ARMY), "soldiers of Pharaoh, {test_city_kingdome_soldiers()}")
}
