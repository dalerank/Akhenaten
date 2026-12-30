require tests/ships

// In four missions an army by sea finds water at the first sea point and comes in transports.

function check_fleet(mission : int; enemy : EnemyType; invasion_id : int; target : EventAttack) {
    game_load_mission(mission, 1)
    let army = ForeignArmy(enemy = enemy, size = 8, invasion_id = invasion_id, invasion_attack_target = target,
        via_sea = 1, sea_point = 0, invader = int(EventInvader.enemy))
    start_foreign_army_invasion(army)
    check(test_count_enemy_transports() >= 1, "transports of {enemy} in the mission {mission}")
}

[export]
function run_test() {
    check_fleet(36, EnemyType.seapeople, 990, EventAttack.vaults)
    check_fleet(52, EnemyType.roman, 991, EventAttack.troops)
    check_fleet(30, EnemyType.nubian, 993, EventAttack.random)
    check_fleet(29, EnemyType.canaanite, 994, EventAttack.random)
}
