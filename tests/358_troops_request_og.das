require tests/requests

// OG scenario_events.c:859-972, requests.c:181-199: troops that are sent travel 12 months without a route. At the deadline
// they win when their strength covers the amount, with losses by brackets, or without losses under the blessing of Seth,
// else they are lost. More than 2 months away at the deadline, they come back too late. Troops that are never sent are a
// refusal. The winners come home after the months of travel.

let TAG = 47401
let SOLDIERS = 16
let TRAVEL = 12
let RATING = Outcomes(completed = 2, refused = -3, too_late = -4, defeat = -5)

function start_battle(amount : int; blessing : int = 0) : int {
    test_reload_city_session()
    test_simtime_set(1, 0)
    test_kingdom_set_rating(50)
    test_set_seth_protect_troops(blessing)
    let company = test_land_company_create(SOLDIERS)
    check(company != 0, "a company of {SOLDIERS} infantry")
    send_request(CityRequest(tag_id = TAG, resource = Resource.troops, amount = amount, months_initial = TRAVEL,
        subtype = int(EventSubtype.distant_battle)), RATING)
    check_state(TAG, RequestState.in_progress, "at the start")
    return company
}

function run_months(first, last : int) {
    for (month in range(first, last + 1)) {
        test_simtime_set(1 + month / 12, month % 12)
        test_process_scenario_events()
    }
}

function check_battle(company : int; state : RequestState; alive : int; what : string) {
    check_state(TAG, state, what)
    check_equal(test_formation_alive_count(company), alive, "soldiers {what}")
}

function check_win() {
    let company = start_battle(10)
    test_request_dispatch_by_tag(TAG)
    check_state(TAG, RequestState.troops_away, "after the dispatch")
    check_equal(test_request_months_left(TAG), TRAVEL, "the months of travel")
    let event = test_event_id_by_tag(TAG)
    check_equal(test_formation_request_strength(event), SOLDIERS, "the strength of the troops")
    check_equal(int(get_formation(company).request_event_id), event, "the request of the company")
    run_months(1, 11)
    check_state(TAG, RequestState.troops_away, "a month before the deadline")
    check_equal(test_request_months_left(TAG), 1, "the months of travel a month before the deadline")

    let answers = test_request_cleared_seq()
    run_months(12, 12)
    check_battle(company, RequestState.troops_return, 12, "after the victory")
    let won = ClearedRequest(tag_id = TAG, resource = Resource.troops, fulfilled = 1)
    check_cleared(answers, won, "the victory")
    run_months(13, 13)
    check_state(TAG, RequestState.received, "after the troops come home")
    check_equal(test_request_is_active(TAG), 0, "the request is over")
    check_equal(int(get_formation(company).request_event_id), -1, "the request of the company at home")
    check_equal(test_kingdom_rating(), 52, "the kingdom rating after the victory")
}

function check_defeat() {
    let company = start_battle(40)
    test_request_dispatch_by_tag(TAG)
    run_months(1, 13)
    check_battle(company, RequestState.received, 0, "after the defeat")
    check_equal(test_request_cleared_fulfilled(), 0, "the defeat is no help")
    check_equal(test_kingdom_rating(), 45, "the kingdom rating after the defeat")
}

function check_blessing() {
    let company = start_battle(40, 10)
    test_request_dispatch_by_tag(TAG)
    run_months(1, 12)
    check_battle(company, RequestState.troops_return, SOLDIERS, "under the blessing of Seth")
}

function check_too_late() {
    start_battle(10)
    run_months(1, 6)
    test_request_dispatch_by_tag(TAG)
    run_months(7, 12)
    check_state(TAG, RequestState.troops_return_too_late, "when the troops are away at the deadline")
    check_equal(test_request_cleared_was_overdue(), 1, "the troops are too late")
    run_months(13, 14)
    check_state(TAG, RequestState.received, "after the late troops come home")
    check_equal(test_kingdom_rating(), 46, "the kingdom rating after the late troops")
}

function check_refused() {
    start_battle(10)
    run_months(1, 13)
    check_state(TAG, RequestState.received, "without troops")
    check_equal(test_request_cleared_fulfilled(), 0, "no troops are no help")
    check_equal(test_kingdom_rating(), 47, "the kingdom rating without troops")
}

[export]
function run_test() {
    check_win()
    check_defeat()
    check_blessing()
    check_too_late()
    check_refused()
}
