require tests/requests

// A request keeps its state, months and sender in a save, and the answer after loading still names it.

let SAVE = "test_request.svx"
let SENDER = 1

function check_request(request : CityRequest; state, months : int; what : string) {
    let tag = request.tag_id
    check_equal(test_request_is_active(tag), 1, "{what} is active")
    check_equal(test_request_resource(tag), int(request.resource), "the resource of {what}")
    check_equal(test_request_amount(tag), request.amount, "the amount of {what}")
    check_equal(test_request_months_left(tag), months, "the months of {what}")
    check_equal(test_request_state(tag), state, "the state of {what}")
    check_equal(test_request_sender_faction(tag), SENDER, "the sender of {what}")
}

function check_fulfilled(tag, late : int; what : string) {
    let answers = test_request_cleared_seq()
    test_request_force_fulfill(tag, late)
    test_process_events()
    test_process_scenario_events()
    check_cleared(answers, ClearedRequest(tag_id = tag, fulfilled = 1, was_overdue = late), what)
    check_equal(test_request_is_active(tag), 0, "{what} is over")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(500000)
    test_kingdom_set_rating(40)

    let waiting = CityRequest(tag_id = 18401, amount = 50, months_initial = 9)
    send_request(waiting, Outcomes(completed = 4))
    city_request_set_sender_faction(waiting.tag_id, SENDER)
    let state = test_request_state(waiting.tag_id)
    let months = test_request_months_left(waiting.tag_id)
    check(state >= 0 && months >= 0, "the state {state} and the months {months} of the request")
    save_and_load(SAVE)
    check_request(waiting, state, months, "the request after loading")
    let rating = test_kingdom_rating()
    check_fulfilled(waiting.tag_id, 0, "the request in time")
    check_equal(test_kingdom_rating(), rating + 4, "the kingdom rating after the finished event")

    let late = CityRequest(tag_id = 18411, amount = 35, months_initial = 3)
    send_request(late)
    test_request_force_overdue(late.tag_id, 11)
    save_and_load(SAVE)
    check_request(late, int(RequestState.overdue), 11, "the late request after loading")
    check_fulfilled(late.tag_id, 1, "the late request")
}
