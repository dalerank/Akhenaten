require tests/military

// The army of every nation (das/enemies/<nation>_army.das): its three parts are 100% together, a part with a share has a
// figure type, and each type has an enemy class.

function check_army(nation : EnemyType) {
    var total = 0
    for (part in range(1, 4)) {
        let share = test_enemy_army_value(int(nation), "percentage_type{part}")
        let kind = test_enemy_army_value(int(nation), "figure_type{part}")
        total += share
        check(share <= 0 || kind != int(FigureType.none), "part {part} of {nation} has a figure type")
        if (kind != int(FigureType.none)) {
            check_enemy_class(unsafe(reinterpret<FigureType>(int16(kind))))
        }
    }
    check_equal(total, 100, "the shares of {nation}")
}

[export]
function run_test() {
    test_ensure_city_session()
    check_enemy_class(FigureType.enemy_barbarian_sword)
    for (nation in each_enum(EnemyType.hyksos)) {
        if (nation != EnemyType.bedouin && nation != EnemyType.count) {
            check_army(nation)
        }
    }
}
