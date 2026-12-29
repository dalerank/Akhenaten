require tests/events
require tests/invasions

// Enhanced: an enemy army takes a bribe and leaves. It costs the treasury and 2 of the Kingdom rating, and the event of a
// won battle does not come. The army of Pharaoh takes none.

let BRIBE = "gameplay_enhanced_invasion_bribe"
let TREASURY = 50000

[export]
function run_test() {
    test_ensure_city_session()
    test_clear_enemy_formations()
    test_set_treasury(TREASURY)
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    set_feature(BRIBE, false)
    let stubborn = invade_west(ForeignArmy(size = 6, invasion_id = 41))
    check(stubborn > 0, "an invasion starts")
    check_equal(invasion_bribe_try(stubborn), 0, "a bribe with the feature off")
    check(test_count_enemy_figures() > 0, "the army stays")
    test_clear_enemy_formations()

    set_feature(BRIBE, true)
    create_chain_event(ChainEvent(tag_id = 13801, kind = EventType.reputation_increase, amount = 5))
    let rating = city_rating_kingdom()
    let greedy = invade_west(ForeignArmy(size = 8, invasion_id = 42, on_completed_tag = 13801))
    let cost = invasion_bribe_cost(greedy)
    check(cost > 0, "the bribe costs money")
    check_equal(invasion_bribe_allowed(greedy), 1, "the army may be bribed")
    check(test_count_enemy_figures() > 0, "the second army is there")
    check_equal(invasion_bribe_try(greedy), 1, "a bribe")
    test_pump_frames(2)
    test_process_invasion_binds()
    check_equal(test_count_enemy_figures(), 0, "enemies after the bribe")
    check_equal(test_treasury(), TREASURY - cost, "the treasury after the bribe")
    check_equal(city_rating_kingdom(), rating - 2, "the Kingdom rating, without the reward for a won battle")

    let royal = send_royal_army(8, 24)
    check(test_city_kingdome_soldiers() > 0, "soldiers of Pharaoh")
    check_equal(invasion_bribe_allowed(royal), 0, "the army of Pharaoh may be bribed")
    check_equal(invasion_bribe_try(royal), 0, "a bribe for Pharaoh")
    remove_royal_army()
}
