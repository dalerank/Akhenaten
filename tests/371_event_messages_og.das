require tests/events

// OG scenario_events.c:219-251: the page, the title and the text of a message event follow its subtype. Without a reason it
// takes the default text of the subtype. The subtype 1 means a battle won here and a conquered city in a change of a city.

struct MessageRow {
    subtype : EventSubtype
    message : EventMessage = EventMessage()
}

let MESSAGES = fixed_array(
    MessageRow(
        subtype = EventSubtype.msg_city_saved,
        message = EventMessage(
            page = "message_template_city_saved",
            title = PhraseMessage.eg_city_saved_title,
            text = PhraseMessage.eg_city_saved_initial_announcement,
            reason = PhraseMessage.eg_city_saved_no_reason_a
        )
    ),
    MessageRow(
        subtype = EventSubtype.msg_battle_won,
        message = EventMessage(
            page = "message_template_distant_battle_won",
            title = PhraseMessage.battle_won_title,
            text = PhraseMessage.battle_won_initial_announcement,
            reason = PhraseMessage.battle_won_no_reason_a
        )
    ),
    MessageRow(
        subtype = EventSubtype.msg_distant_battle_lost,
        message = EventMessage(
            page = "message_template_general",
            title = PhraseMessage.battle_lost_title,
            text = PhraseMessage.battle_lost_initial_announcement,
            reason = PhraseMessage.battle_lost_no_reason_a
        )
    ),
    MessageRow(
        subtype = EventSubtype.msg_acknowledgement,
        message = EventMessage(
            page = "message_template_general",
            title = PhraseMessage.acknowledgement_title,
            text = PhraseMessage.acknowledgement_initial_announcement,
            reason = PhraseMessage.acknowledgement_no_reason_a
        )
    )
)

[export]
function run_test() {
    test_reload_city_session()
    check_equal(int(EventSubtype.msg_battle_won), 1, "the number of a battle won")
    check_equal(int(EventSubtype.foreign_city_conquered), 1, "the number of a conquered city")
    for (row in MESSAGES) {
        let messages = city_message_count()
        fire_event(ChainEvent(kind = EventType.message, subtype = int(row.subtype)))
        check_new_message(messages, row.message, "subtype {int(row.subtype)}")
    }
}
