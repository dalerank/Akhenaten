require tests/requests

// OG scenario_events.c:705-857, requests.c:105-136: goods arrive 1 to 4 months after the dispatch and only the next event
// rewards them. A request without an answer in time costs 3 kingdom rating and waits 24 more months. The answer then is too
// late, no answer is a refusal.

let RATING = Outcomes(completed = 2, too_late = -1, refused = -4)

function months_in_state(tag : int; state : RequestState; most : int) : int {
    for (months in range(most)) {
        if (test_request_state(tag) != int(state)) {
            return months
        }
        test_process_scenario_events()
    }
    return most
}

function start_request(tag, months : int) {
    test_set_treasury(10000)
    test_kingdom_set_rating(50)
    send_request(CityRequest(tag_id = tag, amount = 100, months_initial = months), RATING)
}

function check_in_time() {
    let tag = 47301
    start_request(tag, 12)
    check_state(tag, RequestState.in_progress, "at the start")
    check_equal(test_request_months_left(tag), 12, "the months of the request")
    test_request_dispatch_by_tag(tag)
    test_process_events()
    check_state(tag, RequestState.dispatched, "after the dispatch")
    let travel = test_request_months_left(tag)
    check(travel >= 1 && travel <= 4, "the goods travel {travel} months")
    check_equal(test_treasury(), 9900, "the treasury after the dispatch")

    let answers = test_request_cleared_seq()
    check_equal(months_in_state(tag, RequestState.dispatched, 6), travel, "the months until the goods arrive")
    check_state(tag, RequestState.received, "after the goods arrive")
    check_cleared(answers, ClearedRequest(tag_id = tag, fulfilled = 1), "the request in time")
    check_equal(test_kingdom_rating(), 52, "the kingdom rating after the goods arrive")
}

function check_too_late() {
    let tag = 47311
    start_request(tag, 2)
    test_process_scenario_events()
    test_process_scenario_events()
    check_state(tag, RequestState.overdue, "after its months")
    check_equal(test_request_months_left(tag), 24, "the months of an overdue request")
    check_equal(test_kingdom_rating(), 47, "the kingdom rating with an overdue request")

    let answers = test_request_cleared_seq()
    test_request_dispatch_by_tag(tag)
    check_state(tag, RequestState.dispatched_late, "after the late dispatch")
    months_in_state(tag, RequestState.dispatched_late, 6)
    test_process_scenario_events()
    check_state(tag, RequestState.received, "after the late goods arrive")
    check_cleared(answers, ClearedRequest(tag_id = tag, fulfilled = 1, was_overdue = 1), "the late request")
    check_equal(test_kingdom_rating(), 46, "the kingdom rating after the late goods")
}

function check_ignored() {
    let tag = 47321
    start_request(tag, 1)
    test_process_scenario_events()
    check_state(tag, RequestState.overdue, "after its month")
    check_equal(test_kingdom_rating(), 47, "the kingdom rating with a request that is ignored")

    let answers = test_request_cleared_seq()
    check_equal(months_in_state(tag, RequestState.overdue, 30), 24, "the months of the ignored request")
    test_process_scenario_events()
    check_state(tag, RequestState.failed, "that is ignored")
    check_equal(test_request_is_active(tag), 0, "the ignored request is over")
    check_cleared(answers, ClearedRequest(tag_id = tag, was_overdue = 1), "the ignored request")
    check_equal(test_kingdom_rating(), 43, "the kingdom rating after the ignored request")
}

[export]
function run_test() {
    test_reload_city_session()
    check_in_time()
    check_too_late()
    check_ignored()
}
