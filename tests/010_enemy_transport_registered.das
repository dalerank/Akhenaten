require tests/military

// Every enemy transport ship has a figure class of its own; without one a landing army ends in an assert.

let TRANSPORTS = fixed_array(
    FigureType.enemy_transport, FigureType.enemy_egyptian_transport_ship, FigureType.enemy_barbarian_transport_ship,
    FigureType.enemy_assyrian_transport_ship, FigureType.enemy_canaanite_transport_ship,
    FigureType.enemy_hittite_transport_ship, FigureType.enemy_hyksos_transport_ship,
    FigureType.enemy_kushite_transport_ship, FigureType.enemy_libian_transport_ship,
    FigureType.enemy_nubian_transport_ship, FigureType.enemy_persian_transport_ship,
    FigureType.enemy_phoenician_transport_ship, FigureType.enemy_roman_transport_ship,
    FigureType.enemy_seapeople_transport_ship
)

[export]
function run_test() {
    test_ensure_city_session()
    check_enemy_class(FigureType.enemy_hyksos_swordman)
    for (ship in TRANSPORTS) {
        check_enemy_class(ship)
    }
}
