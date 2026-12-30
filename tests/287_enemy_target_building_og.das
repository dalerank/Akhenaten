require tests/invasions

// OG formation_enemy_set_target_building (formation_enemy.c:185): the first type of the list of targets wins, however far it
// is. For an army that wants food a far granary goes before a near bazaar.

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    test_reload_city_session()
    test_set_treasury(100000)
    let y = map_center().y
    let bazaar = test_building_place(BuildingType.bazaar, int2(12, y))
    let granary = test_building_place(BuildingType.granary, int2(40, y))
    check(bazaar != 0 && granary != 0, "the bazaar and the granary are placed")
    invade_west(ForeignArmy(size = 8, invasion_id = 1, invasion_attack_target = EventAttack.food))
    test_run_ticks(50)
    test_enemy_formations_update()
    let army = enemy_formation_ids()[0]
    check_equal(int(get_formation(army).destination_building_id), granary, "the target of the army")
}
