// EVENT_TYPE_INVASION message phrases come from the invader's config entry (das/enemies/invaders.das invader_*):
// announcement and 2-year reminder, the transport landing alert (none for Pharaoh's army) and the
// city-attacked alert, for a foreign army, Pharaoh's army and the Bedouins. Only a favour chain runs the
// OG invasion cycle: the army a favour invasion sends gives the low-kingdom text, a wave that army chains
// the no-reason text (OG invasion_phrases: scenario_event_parent_by_favour).
// Markers:
//   [test-marker] invasion_phrases_enemy_ok
//   [test-marker] invasion_phrases_pharaoh_ok
//   [test-marker] invasion_phrases_bedouins_ok

function test439_fail(msg) {
    __log_info_native('[test:439] FAIL: ' + msg)
}

function test439_session() {
    test_reload_city_session('data/default.map')
    __test_clear_enemy_formations()
    __test_set_scenario_enemy_id(ENEMY_14_BARBARIAN)
    __test_invasion_points_clear()
    __test_invasion_land_point_set(0, 0, (__scenario_map.height / 2) | 0)
    __test_kingdom_set_rating(5)
}

function test439_last() {
    var n = __city_message_count()
    if (n <= 0) {
        return { count: n }
    }
    return { count: n, title: __city_message_eventmsg_title_id(n - 1), body: __city_message_eventmsg_body_id(n - 1),
        phrase: __test_last_message_eventmsg_phrase_id() }
}

function test439_expect(what, got, title, body, phrase) {
    if (got.title != title || got.body != body || got.phrase != phrase) {
        test439_fail(what + ': title=' + got.title + '/' + title + ' body=' + got.body + '/' + body
            + ' phrase=' + got.phrase + '/' + phrase)
        return false
    }
    return true
}

// The invasion under test, chained from a favour master; as a `wave` it hangs under the army that master sent
// (in the far future, so only the wave posts messages).
function test439_event(invader, wave) {
    var id = __test_invasion_event_add(1, 0, invader, 8, 25, 1)
    var master = __test_invasion_event_add(0, 0, invader, 30, 1, 1)
    __test_event_set_trigger(master, EVENT_TRIGGER_BY_FAVOUR)
    var parent = master
    if (wave) {
        parent = __test_invasion_event_add(50, 0, invader, 30, 1, 1)
        __test_event_set_parent(parent, master)
    }
    __test_event_set_parent(id, parent)
    return id
}

function test439_run(name, invader, p, wave) {
    test439_session()
    var id = test439_event(invader, wave)
    var text = wave ? p.no_reason : p.low_kingdom
    name = name + (wave ? ' wave' : ' army')

    __test_simtime_set(1, 0)
    __test_process_invasions()
    if (!test439_expect(name + ' announcement', test439_last(), p.title, p.warnings[0], text)) {
        return false
    }
    __test_simtime_set(1, 1)
    __test_process_invasions()
    if (!test439_expect(name + ' 2-year reminder', test439_last(), p.title, p.warnings[1], text)) {
        return false
    }

    var before = __city_message_count()
    __test_invasion_landing_message(id)
    if (p.disembarked < 0) {
        if (__city_message_count() != before) {
            test439_fail(name + ' landing: posted a message, want none')
            return false
        }
    } else if (__city_message_count() != before + 1
        || !test439_expect(name + ' landing', test439_last(), p.title, p.disembarked, text)) {
        return false
    }

    __test_simtime_set(3, 1)
    __test_process_invasions()
    if (__test_invasion_event_fired(id) != 1
        || !test439_expect(name + ' attack', test439_last(), p.title, p.city_attacked, text)) {
        test439_fail(name + ' attack: fired=' + __test_invasion_event_fired(id))
        return false
    }
    return true
}

function test439_invader(name, invader, p) {
    if (test439_run(name, invader, p, false) && test439_run(name, invader, p, true)) {
        __log_marker('invasion_phrases_' + name + '_ok')
    }
}

function run_test() {
    __log_info_native('[test:439] invasion phrases by invader')
    test439_invader('enemy', EVENT_INVADER_ENEMY, {
        title: PHRASE_foreign_army_attacks_you_title,
        warnings: [PHRASE_foreign_army_attacks_you_initial_announcement, PHRASE_foreign_army_attacks_you_2year_reminder],
        city_attacked: PHRASE_foreign_army_attacks_you_city_attacked_alert,
        no_reason: PHRASE_foreign_army_attacks_you_no_reason_A,
        low_kingdom: PHRASE_foreign_army_attacks_you_no_reason_A,
        disembarked: PHRASE_foreign_army_attacks_you_disembarked_alert })
    test439_invader('pharaoh', EVENT_INVADER_PHARAOH, {
        title: PHRASE_pharaoh_attacks_you_title,
        warnings: [PHRASE_pharaoh_attacks_you_initial_announcement, PHRASE_pharaoh_attacks_you_2year_reminder],
        city_attacked: PHRASE_pharaoh_attacks_you_city_attacked_alert,
        no_reason: PHRASE_pharaoh_attacks_you_no_reason_A,
        low_kingdom: PHRASE_pharaoh_attacks_you_because_of_low_kingdom,
        disembarked: -1 })
    test439_invader('bedouins', EVENT_INVADER_BEDUINS, {
        title: PHRASE_bedouin_attacks_you_title,
        warnings: [PHRASE_bedouin_attacks_you_initial_announcement, PHRASE_bedouin_attacks_you_2year_reminder],
        city_attacked: PHRASE_bedouin_attacks_you_city_attacked_alert,
        no_reason: PHRASE_bedouin_attacks_you_no_reason_A,
        low_kingdom: PHRASE_bedouin_attacks_you_no_reason_A,
        disembarked: PHRASE_bedouin_attacks_you_disembarked_alert })
    __test_signal_ready()
}

function check_valid() {
    var markers = ['invasion_phrases_enemy_ok', 'invasion_phrases_pharaoh_ok', 'invasion_phrases_bedouins_ok']
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:439] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
