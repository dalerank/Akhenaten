require tests/invasions

// OG city/kingdom.c:69-91: at kingdom rating 0 the first invasion for low favour that is not in use sends its army, with the
// text of low favour, and rests 12 months. No other one comes meanwhile. The army is called off at rating 15. In Abu,
// mission 9, two waves follow the army of Pharaoh.

let ABU = 9
let ABU_ARMY = 7015
let WAITS = int(EventTriggerType.by_favour)
let IN_USE = int(EventTriggerType.by_favour_in_use)

function start_calm_city() {
    start_invasion_session()
    test_simtime_set(1, 0)
}

function add_favour_event(invader : EventInvader; soldiers, months : int) : int {
    let id = add_invasion_event(invader, soldiers, months, 0)
    test_event_set_trigger(id, WAITS)
    return id
}

function update_favour(rating : int) {
    test_kingdom_set_rating(rating)
    test_kingdom_favour_update()
}

function run_months(year, first, last : int) {
    for (month in range(first, last + 1)) {
        run_invasion_month(year, month)
    }
}

function check_army(army, master, soldiers : int; what : string) {
    check_equal(test_events_count(), army + 1, "events after {what}")
    check_equal(test_event_parent(army), master, "the event that sends {what}")
    check_equal(test_invasion_event_amount(army), soldiers, "soldiers of {what}")
}

function check_attack(army : int; fired, enemies : bool; when : string) {
    check_equal(test_invasion_event_fired(army), fired ? 1 : 0, "the attack {when}")
    check_equal(test_count_enemy_figures() > 0, enemies, "enemies in the city {when}")
}

function check_sent() {
    start_calm_city()
    let first = add_favour_event(EventInvader.pharaoh, 12, 9)
    let second = add_favour_event(EventInvader.egypt, 20, 9)
    let army = test_events_count()
    update_favour(1)
    check_equal(test_events_count(), army, "events at rating 1")
    check_equal(test_event_trigger(first), WAITS, "the trigger of the first event at rating 1")

    update_favour(0)
    check_army(army, first, 12, "the army")
    check_equal(test_event_trigger(first), IN_USE, "the trigger of the first event")
    check_equal(test_invasion_event_warnings(army), 1, "warnings of the army")
    let low_favour = test_invasion_low_kingdom_phrase(int(EventInvader.pharaoh))
    check_equal(test_last_message_eventmsg_phrase_id(), low_favour, "the reason in the message")
    test_kingdom_favour_update()
    check_equal(test_events_count(), army + 1, "events while the first one is in use")
    check_equal(test_event_trigger(second), WAITS, "the trigger of the second event")

    run_months(1, 1, 8)
    check_attack(army, false, false, "before its month")
    run_months(1, 9, 9)
    check_attack(army, true, true, "in its month")

    for (_ in range(11)) {
        test_process_scenario_events()
    }
    check_equal(test_event_trigger(first), IN_USE, "the trigger after 11 months")
    test_process_scenario_events()
    check_equal(test_event_trigger(first), WAITS, "the trigger after 12 months")
    let next = test_events_count()
    test_kingdom_favour_update()
    check_army(next, first, 12, "the next army")
}

function check_called_off() {
    start_calm_city()
    let master = add_favour_event(EventInvader.pharaoh, 12, 3)
    let army = test_events_count()
    update_favour(0)
    check_army(army, master, 12, "the army that is called off")
    test_kingdom_set_rating(15)
    run_months(1, 1, 1)
    check_attack(army, true, false, "when it is called off")
}

function check_abu() {
    game_load_mission(ABU, 1)
    test_clear_enemy_formations()
    test_simtime_set(0, 0)
    let master = test_event_id_by_tag(ABU_ARMY)
    check(master >= 0, "the favour event of Abu")
    check_equal(test_event_trigger(master), WAITS, "the trigger of the favour event of Abu")
    let army = test_events_count()
    update_favour(0)
    check_army(army, master, 40, "the army in Abu")

    test_kingdom_set_rating(5)
    run_months(0, 1, 9)
    check_attack(army, true, true, "in Abu")
    if (check_equal(test_events_count(), army + 3, "events after the attack in Abu")) {
        check_equal(test_invasion_event_amount(army + 1), 20, "soldiers of the second wave")
        check_equal(test_invasion_event_amount(army + 2), 20, "soldiers of the third wave")
    }
}

[export]
function run_test() {
    check_sent()
    check_called_off()
    check_abu()
}
