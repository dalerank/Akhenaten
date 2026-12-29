require tests/military

// Every enemy chariot has a figure class of its own; the Hyksos and the Assyrians of missions 32 and 33 bring them.

let CHARIOTS = fixed_array(
    FigureType.enemy_egyptian_chariot, FigureType.enemy_canaanite_chariot, FigureType.enemy_kushite_chariot,
    FigureType.enemy_hittite_chariot, FigureType.enemy_persian_chariot, FigureType.enemy_assyrian_chariot,
    FigureType.enemy_libian_chariot, FigureType.enemy_nubian_chariot, FigureType.enemy_phoenician_chariot,
    FigureType.enemy_roman_chariot, FigureType.enemy_seapeople_chariot, FigureType.enemy_hyksos_chariot
)

[export]
function run_test() {
    test_ensure_city_session()
    check_enemy_class(FigureType.enemy_hyksos_swordman)
    for (chariot in CHARIOTS) {
        check_enemy_class(chariot)
    }
}
