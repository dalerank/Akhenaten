require tests/invasions

// OG formation_enemy_update (formation.c:520): the first formation of an invasion picks the target of all, they are numbered
// in the order of the update, and with nothing to attack the first one gives up after 48 updates.

let MOST_UPDATES = 60

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    test_reload_city_session()
    test_set_treasury(100000)
    place_military(BuildingType.storage_yard)
    place_military(BuildingType.granary)
    invade_west(ForeignArmy(size = 40, invasion_id = 1))
    test_enemy_formations_update()
    let ids <- enemy_formation_ids()
    check(length(ids) >= 2, "formations of the army, {length(ids)}")
    let target = int(get_formation(ids[0]).destination_building_id)
    check(target > 0, "the army has a target")
    var numbers : table<int>
    for (id in ids) {
        let m & = unsafe(get_formation(id))
        check_equal(int(m.destination_building_id), target, "the target of the formation {id}")
        let number = m.enemy_batalion_index
        check(number >= 0 && number < length(ids) && !key_exists(numbers, number), "the number {number} of {id}")
        numbers.insert(number)
    }

    test_reload_city_session()
    invade_west(ForeignArmy(size = 8, invasion_id = 1))
    let idle = enemy_formation_ids()[0]
    var updates = 0
    while (updates < MOST_UPDATES && int(get_formation(idle).ticks_without_target) <= 48) {
        test_enemy_formations_update()
        updates++
    }
    check(get_formation(idle).in_use, "the formation is still there")
    check_equal(int(get_formation(idle).ticks_without_target), 49, "updates without a target")
    check_equal(updates, 49, "updates until the formation gives up")
}
