require tests/events

// The warnings of an invasion survive a save. A message event takes its reason from the event, or the default text of its
// subtype when it has none.

let SAVE = "test_invasion_warnings.svx"
let WARNING = 1
let MONTHS = 17
let POSITION = 11

function check_warning(when : string) {
    check_equal(test_invasion_warning_months_to_go(WARNING), MONTHS, "the months of the warning {when}")
    check_equal(test_invasion_warning_handled(WARNING), 1, "the handled warning {when}")
    check_equal(test_invasion_warning_pos_x(WARNING), POSITION, "the position of the warning {when}")
}

function reason_of_acknowledgement(reason : int) : int {
    let tag = new_tag()
    create_chain_event(ChainEvent(tag_id = tag, kind = EventType.message, subtype = int(EventSubtype.msg_acknowledgement),
        trigger = EventTriggerType.once))
    if (reason >= 0) {
        city_request_set_reasons(tag, reason, -1, -1, -1)
    }
    city_request_execute(tag)
    return test_last_message_eventmsg_phrase_id()
}

[export]
function run_test() {
    test_ensure_city_session()
    test_invasion_warning_force(WARNING, MONTHS, 2, 1)
    check_warning("before the save")
    check(test_save_memory(SAVE), "the city is saved")
    test_invasion_warning_force(WARNING, MONTHS - 1, 2, 0)
    check(test_load_memory(SAVE), "the city is loaded")
    test_drop_memory_save(SAVE)
    check_warning("after loading")

    let own = int(PhraseMessage.acknowledgement_reason_b)
    check_equal(reason_of_acknowledgement(own), own, "the reason of the event")
    let usual = int(PhraseMessage.acknowledgement_no_reason_a)
    check_equal(reason_of_acknowledgement(-1), usual, "the reason of an event without one")
}
