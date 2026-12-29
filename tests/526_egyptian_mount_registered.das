require tests/military

// The camel riders and mounted archers of Egypt are in no army, but a mission, a save or the console may bring them.

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(FigureType.enemy_egyptian_chariot)
    for (kind, x in fixed_array(FigureType.enemy_egyptian_camel, FigureType.enemy_egyptian_mounted_archer), count()) {
        check_enemy_class(kind)
        create_enemy(kind, map_center() + int2(x, 0))
    }
}
