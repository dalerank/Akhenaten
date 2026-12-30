module events shared public

require tests/integral_test public

struct ChainEvent {
    tag_id : int
    kind : EventType
    amount : int
    subtype : int
    city : string
    trigger : EventTriggerType = EventTriggerType.only_via_event
}

function create_chain_event(event : ChainEvent) {
    call_record_native("city_create_chain_event", event)
}

function new_tag() : int {
    return 40000 + test_events_count()
}

function fire_event(event : ChainEvent) : int {
    var once = event
    once.trigger = EventTriggerType.once
    if (once.tag_id == 0) {
        once.tag_id = new_tag()
    }
    create_chain_event(once)
    city_request_execute(once.tag_id)
    test_process_events()
    return test_event_id_by_tag(once.tag_id)
}

function create_rating_change(tag, change : int) {
    let kind = change > 0 ? EventType.reputation_increase : EventType.reputation_decrease
    create_chain_event(ChainEvent(tag_id = tag, kind = kind, amount = abs(change)))
}

function count_messages(text_id : int) : int {
    var found = 0
    for (i in range(city_message_count())) {
        if (city_message_mm_text_id(i) == text_id) {
            found++
        }
    }
    return found
}

struct EventMessage {
    page : string = "message_template_general"
    title : PhraseMessage
    text : PhraseMessage
    reason : PhraseMessage
}

function check_new_message(messages_before : int; want : EventMessage; what : string) {
    if (!check_equal(city_message_count(), messages_before + 1, "messages after {what}")) {
        return
    }
    let page = lang_get_message_uid(want.page)
    check_not_equal(page, 0, "the id of {want.page}")
    check_equal(city_message_mm_text_id(messages_before), page, "the page of the message of {what}")
    check_equal(city_message_eventmsg_title_id(messages_before), int(want.title), "the title of the message of {what}")
    check_equal(city_message_eventmsg_body_id(messages_before), int(want.text), "the text of the message of {what}")
    check_equal(test_last_message_eventmsg_phrase_id(), int(want.reason), "the reason in the message of {what}")
}

function empire_city(name : string) : int {
    let id = test_empire_city_id(name)
    check(id >= 0, "{name} is on the map of the empire")
    return id
}

struct CityChange {
    change : EventSubtype
    city : string
    before : EmpireCity
    after : EmpireCity
}

function check_city_change(step : CityChange; message : EventMessage) {
    let id = empire_city(step.city)
    test_process_events()
    check_equal(trade_city(id).kind, step.before, "{step.city} before its change")
    let messages = city_message_count()
    fire_event(ChainEvent(kind = EventType.city_status_change, subtype = int(step.change), city = step.city))
    check_equal(trade_city(id).kind, step.after, "{step.city} after its change")
    check_new_message(messages, message, "the change of {step.city}")
}

function check_no_city_change(change : EventSubtype; city : string; kind : EmpireCity) {
    let id = empire_city(city)
    test_process_events()
    check_equal(trade_city(id).kind, kind, "{city} before the event")
    let messages = city_message_count()
    fire_event(ChainEvent(kind = EventType.city_status_change, subtype = int(change), city = city))
    check_equal(trade_city(id).kind, kind, "{city} after the event")
    check_equal(city_message_count(), messages, "messages after the event of {city}")
}
