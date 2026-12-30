require tests/requests

// OG requests.c: goods arrive 1 to 4 months after the dispatch. The event of an answered request tells if it was fulfilled
// and if it was late.

struct Answer {
    request : CityRequest = CityRequest()
    outcomes : Outcomes = Outcomes()
    overdue_months : int
    what : string
}

function send(answer : Answer) : int {
    let answers = test_request_cleared_seq()
    send_request(answer.request, answer.outcomes)
    if (answer.overdue_months != 0) {
        test_request_force_overdue(answer.request.tag_id, answer.overdue_months)
    }
    check(city_has_active_request(int(Resource.deben)), "{answer.what} is active")
    return answers
}

function check_sent(answer : Answer) {
    let answers = send(answer)
    scenario_request_dispatch(0)
    test_process_events()
    for (_ in range(4)) {
        if (test_request_cleared_seq() <= answers) {
            test_process_scenario_events()
        }
    }
    check_cleared(answers, ClearedRequest(tag_id = answer.request.tag_id, fulfilled = 1,
        was_overdue = answer.overdue_months != 0 ? 1 : 0), answer.what)
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(500000)
    check_sent(Answer(request = CityRequest(tag_id = 5710, amount = 50, months_initial = 6),
        outcomes = Outcomes(completed = 2), what = "the request in time"))
    check_sent(Answer(request = CityRequest(tag_id = 5720, amount = 40, months_initial = 1),
        outcomes = Outcomes(too_late = -5), overdue_months = 8, what = "the late request"))

    let refused = Answer(request = CityRequest(tag_id = 5730, amount = 30, months_initial = 1),
        outcomes = Outcomes(refused = -4), what = "the refused request")
    let answers = send(refused)
    test_request_force_refuse_now(refused.request.tag_id)
    check_cleared(answers, ClearedRequest(tag_id = refused.request.tag_id, was_overdue = 1), refused.what)
}
