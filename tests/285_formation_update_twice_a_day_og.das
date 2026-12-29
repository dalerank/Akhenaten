require tests/integral_test

// Formation update cadence vs OG (tick.c): formation_update_all runs at tick 5 (with the deployed-morale check)
// and at tick 29 of every day, so an enemy formation's wait counter grows by 2 per day.

let TICKS_PER_DAY = 50

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    test_reload_city_session()

    start_foreign_army_invasion(ForeignArmy(enemy = EnemyType.barbarian, size = 8, invasion_id = 1, tilex = 2,
        tiley = map_center().y))
    let army = test_first_enemy_formation()
    if (!check(army != 0, "an enemy formation")) {
        return
    }

    let before = test_formation_wait_ticks(army)
    test_run_ticks(TICKS_PER_DAY)
    check_equal(test_formation_wait_ticks(army) - before, 2, "wait ticks per day")
}
