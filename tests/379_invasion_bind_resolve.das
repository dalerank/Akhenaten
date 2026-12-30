require tests/events
require tests/invasions

// The event bound to an invasion comes when the army is beaten, not when it arrives. The history keeps every invasion.

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    test_ensure_city_session()
    test_clear_enemy_formations()
    let rating = city_rating_kingdom()
    let history = city_invasion_history_count()
    create_chain_event(ChainEvent(tag_id = 5001, kind = EventType.reputation_increase, amount = 3))
    let army = ForeignArmy(size = 10, invasion_id = 7, want_destroy_buildings = 10, on_completed_tag = 5001)
    check(invade_west(army) > 0, "the invasion starts")
    test_pump_frames(4)
    check(test_count_enemy_figures() > 0, "enemies of the invasion")
    check_equal(city_rating_kingdom(), rating, "the Kingdom rating while the army is there")
    check(city_invasion_history_count() > history, "invasions in the history, {history} before")

    test_process_invasion_binds()
    test_clear_enemy_formations()
    test_pump_frames(2)
    test_process_invasion_binds()
    check_equal(city_rating_kingdom(), rating + 3, "the Kingdom rating after the army")
}
