require tests/invasions

// Enhanced: the armies Pharaoh sends for low favour add up, some of a big one are mounted, and the end of the last one
// leaves the Kingdom rating as it was.

function royal_soldiers() : int {
    var soldiers = 0
    for (kind in ROYAL_ARMY) {
        soldiers += test_count_figures(kind)
    }
    return soldiers
}

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    test_ensure_city_session()
    test_kingdome_invasion_reset()
    test_clear_enemy_formations()
    let rating = city_rating_kingdom()

    send_royal_army(50, 26)
    let first_size = test_kingdome_invasion_size()
    check(first_size >= 10, "soldiers of the first army, {first_size}")
    check(test_count_figures(FigureType.enemy_kingdome_mounted) > 0, "mounted soldiers of the first army")
    send_royal_army(20, 27, 2)
    check(test_kingdome_invasion_size() > first_size, "soldiers of both armies, {test_kingdome_invasion_size()}")

    remove_royal_army()
    test_figures_update()
    check_equal(test_city_kingdome_soldiers(), 0, "the counted soldiers of Pharaoh")
    check_equal(royal_soldiers(), 0, "soldiers of Pharaoh on the map")
    test_kingdome_set_kills_to_size()
    test_process_kingdome_invasion()
    check_equal(test_kingdome_invasion_favour_only(), 0, "the armies are over")
    check_equal(test_kingdome_invasion_size(), 0, "the size after the end")
    check_equal(city_rating_kingdom(), rating, "the Kingdom rating")
}
