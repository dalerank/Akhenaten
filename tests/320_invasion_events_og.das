require tests/invasions

// OG scenario_event_process_invasion (scenario_events.c:665): an invasion of a favour chain is announced, warned of 24, 12,
// 6 and 1 months before, attacks when its months are over, and is called off with a Kingdom rating of 15 or more. One of
// its own does nothing: the raids of a mission are started by the mission.

let ALL_WARNINGS = 31
let LAST_WARNING = 16

struct FavourInvasion {
    tag_id : int
    invader : EventInvader
    amount : int
    months_initial : int
    route : int
    delay : int
    trigger : EventTriggerType
}

function run_months(from_date, to_date : int2) {
    for (month in range(from_date.x * 12 + from_date.y, to_date.x * 12 + to_date.y + 1)) {
        run_invasion_month(month / 12, month % 12)
    }
}

function check_event(id, warnings, fired : int; what : string) {
    check_equal(test_invasion_event_warnings(id), warnings, "warnings of {what}")
    check_equal(test_invasion_event_fired(id), fired, "the attack of {what}")
}

function check_calendar_invasion() {
    start_invasion_session()
    let id = add_invasion_event(EventInvader.enemy, 12, 2)
    run_months(int2(1, 0), int2(1, 3))
    check_event(id, 0, 0, "an invasion of its own")
}

function check_favour_invasion() {
    start_invasion_session()
    let id = add_invasion_event(EventInvader.enemy, 12, 25)
    add_favour_master(id, EventInvader.enemy)
    run_months(int2(1, 0), int2(3, 0))
    check_event(id, ALL_WARNINGS, 0, "a favour invasion before its month")
    run_invasion_month(3, 1)
    check_equal(test_invasion_event_fired(id), 1, "the attack in its month")
    check(test_count_enemy_figures() > 0, "enemies in the city")
}

function check_called_off() {
    start_invasion_session()
    test_kingdom_set_rating(20)
    let id = add_invasion_event(EventInvader.pharaoh, 30, 6)
    add_favour_master(id, EventInvader.pharaoh)
    run_invasion_month(1, 0)
    check_event(id, 0, 1, "an invasion that is called off")
    check_equal(test_count_enemy_figures(), 0, "enemies of an invasion that is called off")
}

function check_created_invasion() {
    start_invasion_session()
    test_simtime_set(2, 0)
    let invasion = FavourInvasion(tag_id = 38701, invader = EventInvader.enemy, amount = 8, months_initial = 1,
        route = 1, trigger = EventTriggerType.by_favour)
    let master = call_record_native("city_create_invasion", invasion)
    check(master >= 0, "the invasion is created")
    let army = test_events_count()
    test_kingdom_set_rating(0)
    test_kingdom_favour_update()
    check_equal(test_event_parent(army), master, "the event the army comes from")
    check_equal(test_invasion_event_warnings(army), LAST_WARNING, "warnings of the army")
    run_invasion_month(2, 1)
    check_equal(test_invasion_event_fired(army), 1, "the attack of the army")
    check(test_count_enemy_figures() > 0, "enemies of the created invasion")
}

[export]
function run_test() {
    check_calendar_invasion()
    check_favour_invasion()
    check_called_off()
    check_created_invasion()
}
