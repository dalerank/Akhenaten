module requests shared public

require tests/events public

enum RequestState {
    in_progress = 1
    overdue = 2
    failed = 5
    received = 6
    dispatched = 8
    dispatched_late = 9
    troops_away = 10
    troops_return = 11
    troops_return_too_late = 12
}

struct CityRequest {
    tag_id : int
    resource : Resource = Resource.deben
    amount : int
    months_initial : int
    subtype : int
    city_id : int = -1
}

struct Outcomes {
    completed : int
    refused : int
    too_late : int
    defeat : int
}

function create_outcomes(tag : int; rating : Outcomes) {
    if (rating.completed != 0) {
        create_rating_change(tag + 1, rating.completed)
        city_request_set_completed_action(tag, tag + 1)
    }
    if (rating.refused != 0) {
        create_rating_change(tag + 2, rating.refused)
        city_request_set_refusal_action(tag, tag + 2)
    }
    if (rating.too_late != 0) {
        create_rating_change(tag + 3, rating.too_late)
        city_request_set_too_late_action(tag, tag + 3)
    }
    if (rating.defeat != 0) {
        create_rating_change(tag + 4, rating.defeat)
        city_request_set_defeat_action(tag, tag + 4)
    }
}

function send_request(request : CityRequest; rating : Outcomes = Outcomes()) {
    call_record_native("city_create_good_request", request)
    create_outcomes(request.tag_id, rating)
    city_request_execute(request.tag_id)
    test_process_events()
}

function check_state(tag : int; state : RequestState; when : string) {
    check_equal(test_request_state(tag), int(state), "the state of the request {when}")
}

struct ClearedRequest {
    tag_id : int
    resource : Resource = Resource.deben
    fulfilled : int
    was_overdue : int
}

function check_cleared(events_before : int; want : ClearedRequest; what : string) {
    check(test_request_cleared_seq() > events_before, "the event of {what}")
    check_equal(test_request_cleared_tag_id(), want.tag_id, "the request of {what}")
    check_equal(test_request_cleared_resource(), int(want.resource), "the resource of {what}")
    check_equal(test_request_cleared_fulfilled(), want.fulfilled, "fulfilled, {what}")
    check_equal(test_request_cleared_was_overdue(), want.was_overdue, "overdue, {what}")
}
