require tests/military

// Every enemy warship has a figure class of its own; without one a sea invasion ends in an assert.

let WARSHIPS = fixed_array(
    FigureType.enemy_warship, FigureType.enemy_assyrian_war_ship, FigureType.enemy_canaanite_war_ship,
    FigureType.enemy_egyptian_galera, FigureType.enemy_egyptian_warship, FigureType.enemy_hittite_war_ship,
    FigureType.enemy_hyksos_war_ship, FigureType.enemy_kushite_war_ship, FigureType.enemy_libian_war_ship,
    FigureType.enemy_nubian_war_ship, FigureType.enemy_persian_war_ship, FigureType.enemy_phoenician_war_ship,
    FigureType.enemy_roman_war_ship, FigureType.enemy_seapeople_war_ship
)

[export]
function run_test() {
    test_ensure_city_session()
    check_enemy_class(FigureType.enemy_hyksos_swordman)
    for (ship in WARSHIPS) {
        check_enemy_class(ship)
    }
}
