require tests/invasions

// North Dahshur, mission 15: the refused or late request for troops, event 11, lowers the kingdom rating and that sends the
// Libyans, event 30, 10 to 15 soldiers. They are announced 36 months later and attack 30 months after that. Troops that come
// in time bring no raid.

let NORTH_DAHSHUR = 15
let TROOPS_REQUEST = 11
let ASKED = 24 * 12 + 1
let MONTHS = 80

struct Answer {
    action : EventAction
    first : int
    last : int
}

let ANSWERS = fixed_array(
    Answer(action = EventAction.completed, first = 0, last = 0),
    Answer(action = EventAction.refused, first = 66, last = 67),
    Answer(action = EventAction.toolate, first = 67, last = 68)
)

function count_raids() : int {
    var raids = 0
    for (soldiers in range(10, 16)) {
        raids += test_count_inlog(" invader={int(EventInvader.enemy)} size={soldiers} ")
    }
    return raids
}

function months_to_raid(action : EventAction) : int {
    game_load_mission(NORTH_DAHSHUR, 1)
    test_simtime_set(ASKED / 12, ASKED % 12)
    test_request_answer(TROOPS_REQUEST, int(action))
    let raids = count_raids()
    for (month in range(1, MONTHS + 1)) {
        test_simtime_set((ASKED + month) / 12, (ASKED + month) % 12)
        test_clear_enemy_formations()
        test_process_scenario_events()
        test_process_invasions()
        if (count_raids() > raids) {
            return month
        }
    }
    return 0
}

[export]
function run_test() {
    for (answer in ANSWERS) {
        let months = months_to_raid(answer.action)
        check(months >= answer.first && months <= answer.last,
            "{answer.action}: a raid after {months} months, want {answer.first} to {answer.last}")
    }
}
