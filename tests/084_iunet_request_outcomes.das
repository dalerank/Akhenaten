require tests/invasions
require tests/events

// The answers to the requests of Iunet, mission 16, by its event table. A late meat or pottery request lowers the kingdom
// rating by event 7. That names the calendar raid of Kushites as its next event, but in OG a chain sends only chain events.
// The refused limestone lowers the rating by event 18, which sends the Egyptian army, each 2 months on. At rating 0 the own
// army of Pharaoh comes for low favour.

let IUNET = 16
let MEAT = 4
let POTTERY = 10
let LIMESTONE = 14
let FAVOUR_ARMY = 19
let FAVOUR_SOLDIERS = 15

struct Answer {
    request : int
    action : EventAction
    asked : int2
    months : int
    rating : int
    rating_after : int
    army_after : int
}

let MEAT_LATE = Answer(request = MEAT, action = EventAction.toolate, asked = int2(3, 2), months = 8, rating = 50,
    rating_after = 45)
let POTTERY_LATE = Answer(request = POTTERY, action = EventAction.toolate, asked = int2(5, 2), months = 7, rating = 50,
    rating_after = 45)
let MEAT_SENT = Answer(request = MEAT, action = EventAction.completed, asked = int2(3, 2), months = 8, rating = 50,
    rating_after = 60)
let LIMESTONE_REFUSED = Answer(request = LIMESTONE, action = EventAction.refused, asked = int2(10, 5), months = 12,
    rating = 50, rating_after = 10, army_after = 6)
let REFUSED_AT_ZERO = Answer(request = LIMESTONE, action = EventAction.refused, asked = int2(10, 5), months = 12,
    rating = 0, rating_after = 0, army_after = 6)

function count_armies(invader : EventInvader; soldiers, route : int) : int {
    return test_count_inlog(" invader={int(invader)} size={soldiers} route={route} ")
}

function count_kushites() : int {
    return count_armies(EventInvader.enemy, 10, 9)
}

function count_egyptians() : int {
    return count_armies(EventInvader.egypt, 24, 10)
}

function load_iunet(rating : int) {
    game_load_mission(IUNET, 1)
    test_kingdom_set_rating(rating)
}

function check_answer(answer : Answer) {
    let what = "after request {answer.request}, {answer.action} at rating {answer.rating}"
    load_iunet(answer.rating)
    test_simtime_set(answer.asked.x, answer.asked.y)
    test_request_answer(answer.request, int(answer.action))
    let start = answer.asked.x * 12 + answer.asked.y
    let kushites = count_kushites()
    var armies : array<int>
    for (month in range(1, answer.months + 1)) {
        let egyptians = count_egyptians()
        test_simtime_set((start + month) / 12, (start + month) % 12)
        test_process_scenario_events()
        test_process_invasions()
        if (count_egyptians() > egyptians) {
            armies.push(month)
        }
    }
    check_equal(test_kingdom_rating(), answer.rating_after, "the kingdom rating {what}")
    check_equal(count_kushites(), kushites, "raids of Kushites {what}")
    if (check_equal(length(armies), answer.army_after == 0 ? 0 : 1, "Egyptian armies {what}") && answer.army_after != 0) {
        check_equal(armies[0], answer.army_after, "the month of the Egyptian army {what}")
    }
}

function check_favour_army() {
    load_iunet(0)
    let events = test_events_count()
    test_kingdom_favour_update()
    check_equal(test_events_count(), events + 1, "events after the favour check at rating 0")
    check_equal(test_invasion_event_amount(events), FAVOUR_SOLDIERS, "soldiers of the army for low favour")
}

[export]
function run_test() {
    check_answer(MEAT_LATE)
    check_answer(POTTERY_LATE)
    check_answer(MEAT_SENT)
    check_answer(LIMESTONE_REFUSED)
    check_equal(test_event_trigger(FAVOUR_ARMY), int(EventTriggerType.by_favour), "the favour army waits")
    check_favour_army()
    check_answer(REFUSED_AT_ZERO)
}
