require tests/invasions

// OG invasion_phrases: the messages of an invasion follow its invader. An army sent for low favour gives that reason, a wave
// that comes after it none, and the army of Pharaoh has no message for a landing.

struct InvaderTexts {
    invader : EventInvader
    title : PhraseMessage
    announcement : PhraseMessage
    reminder : PhraseMessage
    landing : int
    attack : PhraseMessage
    low_kingdom : PhraseMessage
    no_reason : PhraseMessage
}

let TEXTS = fixed_array(
    InvaderTexts(
        invader = EventInvader.enemy,
        title = PhraseMessage.foreign_army_attacks_you_title,
        announcement = PhraseMessage.foreign_army_attacks_you_initial_announcement,
        reminder = PhraseMessage.foreign_army_attacks_you_2year_reminder,
        landing = int(PhraseMessage.foreign_army_attacks_you_disembarked_alert),
        attack = PhraseMessage.foreign_army_attacks_you_city_attacked_alert,
        low_kingdom = PhraseMessage.foreign_army_attacks_you_no_reason_a,
        no_reason = PhraseMessage.foreign_army_attacks_you_no_reason_a
    ),
    InvaderTexts(
        invader = EventInvader.pharaoh,
        title = PhraseMessage.pharaoh_attacks_you_title,
        announcement = PhraseMessage.pharaoh_attacks_you_initial_announcement,
        reminder = PhraseMessage.pharaoh_attacks_you_2year_reminder,
        landing = -1,
        attack = PhraseMessage.pharaoh_attacks_you_city_attacked_alert,
        low_kingdom = PhraseMessage.pharaoh_attacks_you_because_of_low_kingdom,
        no_reason = PhraseMessage.pharaoh_attacks_you_no_reason_a
    ),
    InvaderTexts(
        invader = EventInvader.beduins,
        title = PhraseMessage.bedouin_attacks_you_title,
        announcement = PhraseMessage.bedouin_attacks_you_initial_announcement,
        reminder = PhraseMessage.bedouin_attacks_you_2year_reminder,
        landing = int(PhraseMessage.bedouin_attacks_you_disembarked_alert),
        attack = PhraseMessage.bedouin_attacks_you_city_attacked_alert,
        low_kingdom = PhraseMessage.bedouin_attacks_you_no_reason_a,
        no_reason = PhraseMessage.bedouin_attacks_you_no_reason_a
    )
)

struct MessageCheck {
    title : PhraseMessage
    reason : PhraseMessage
    who : string
}

function last_is(want : MessageCheck; body : int; what : string) {
    let last = city_message_count() - 1
    check_equal(city_message_eventmsg_title_id(last), int(want.title), "the title of {what}, {want.who}")
    check_equal(city_message_eventmsg_body_id(last), body, "the text of {what}, {want.who}")
    check_equal(test_last_message_eventmsg_phrase_id(), int(want.reason), "the reason of {what}, {want.who}")
}

function add_army(invader : EventInvader; is_wave : bool) : int {
    let army = add_invasion_event(invader, 8, 25)
    if (!is_wave) {
        add_favour_master(army, invader)
        return army
    }
    let first = add_invasion_event(invader, 30, 1, 50)
    add_favour_master(first, invader)
    test_event_set_parent(army, first)
    return army
}

function check_texts(texts : InvaderTexts; is_wave : bool) {
    start_invasion_session()
    let army = add_army(texts.invader, is_wave)
    let messages = MessageCheck(title = texts.title, reason = is_wave ? texts.no_reason : texts.low_kingdom,
        who = "{texts.invader} {is_wave ? "wave" : "army"}")
    run_invasion_month(1, 0)
    messages.last_is(int(texts.announcement), "the announcement")
    run_invasion_month(1, 1)
    messages.last_is(int(texts.reminder), "the reminder")

    let before = city_message_count()
    test_invasion_landing_message(army)
    check_equal(city_message_count(), before + (texts.landing < 0 ? 0 : 1), "messages after the landing, {messages.who}")
    if (texts.landing >= 0) {
        messages.last_is(texts.landing, "the landing")
    }
    run_invasion_month(3, 1)
    check_equal(test_invasion_event_fired(army), 1, "the attack comes, {messages.who}")
    messages.last_is(int(texts.attack), "the attack")
}

[export]
function run_test() {
    for (texts in TEXTS) {
        check_texts(texts, false)
        check_texts(texts, true)
    }
}
