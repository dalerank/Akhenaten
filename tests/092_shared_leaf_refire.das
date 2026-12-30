require tests/events

// A chain event stays after it has fired, so a second event fires it again. One that an old save holds as already fired
// comes back too. In Iunet, mission 16, event 11 answers the requests 10 and 17.

let IUNET = 16
let SHARED_EVENT = 11

function check_fires(tag, rating : int; what : string) {
    city_event_fire_chain(tag)
    test_process_scenario_events()
    check_equal(test_kingdom_rating(), rating, "the kingdom rating after {what}")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_kingdom_set_rating(50)
    create_rating_change(17701, 5)
    check_fires(17701, 55, "the first firing")
    check_fires(17701, 60, "the second firing")

    let fired = ChainEvent(tag_id = 17702, kind = EventType.reputation_increase, amount = 3,
        trigger = EventTriggerType.already_fired)
    create_chain_event(fired)
    test_kingdom_set_rating(40)
    check_fires(17702, 43, "the firing of an event that has fired in an old save")
    check_fires(17702, 46, "its second firing")

    game_load_mission(IUNET, 1)
    test_kingdom_set_rating(50)
    for (cause, month in fixed_array(10, 17), count()) {
        test_simtime_set(6, month)
        test_event_chain(SHARED_EVENT, cause)
        test_simtime_set(6, month + 1)
        test_process_scenario_events()
        check_equal(test_kingdom_rating(), 60 + month * 10, "the kingdom rating after event {cause} of Iunet")
    }
}
