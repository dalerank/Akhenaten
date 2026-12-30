require tests/ships

// OG figure_type.h: the ships of Egypt have the numbers 100 and 101, 51 is the barbarian archer. Every nation has a warship
// and a transport.

let WARSHIP = 100
let TRANSPORT = 101

function count_type(kind : int) : int {
    return test_count_figures(unsafe(reinterpret<FigureType>(int16(kind))))
}

[export]
function run_test() {
    check_equal(int(FigureType.enemy_egyptian_warship), WARSHIP, "the type of the warship")
    check_equal(int(FigureType.enemy_egyptian_transport_ship), TRANSPORT, "the type of the transport")
    for (nation in each_enum(EnemyType.hyksos)) {
        if (nation != EnemyType.bedouin && nation != EnemyType.count) {
            check(test_enemy_army_value(int(nation), "warship") > 0, "the warship of {nation}")
            check(test_enemy_army_value(int(nation), "transport") > 0, "the transport of {nation}")
        }
    }
    check_equal(test_enemy_army_value(int(EnemyType.egyptian), "warship"), WARSHIP, "the warship of Egypt")
    check_equal(test_enemy_army_value(int(EnemyType.egyptian), "transport"), TRANSPORT, "the transport of Egypt")

    start_fleet(EnemyType.egyptian, 32, 2)
    check_equal(count_type(WARSHIP), 2, "warships of the invasion")
    check_equal(count_type(TRANSPORT), 2, "transports of the invasion")
    check_equal(count_type(51), 0, "figures of the type 51")
    check_equal(count_type(141), 0, "figures of the type 141")
}
