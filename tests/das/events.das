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

function fire_event(event : ChainEvent) {
    var once = event
    once.trigger = EventTriggerType.once
    create_chain_event(once)
    city_request_execute(once.tag_id)
    test_process_events()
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
