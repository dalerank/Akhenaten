require tests/military

// A low Kingdom rating alone never raises an army as in Caesar 3: only the events of a mission do.

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    test_reload_city_session()
    test_clear_enemy_formations()
    test_kingdome_invasion_reset()
    test_kingdom_set_rating(2)
    test_process_kingdome_invasion()
    check_equal(test_kingdome_invasion_days_until(), 0, "days to an army at once")
    for (_ in range(200)) {
        test_process_kingdome_invasion()
    }
    check_equal(test_kingdome_invasion_size(), 0, "the army of Pharaoh")
    check_equal(test_city_kingdome_soldiers(), 0, "soldiers of Pharaoh in the city")
    check_equal(test_kingdome_invasion_days_until(), 0, "days to an army")
}
