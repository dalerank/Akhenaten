// CITY_STATUS_CHANGE / CITY_FELL_TO_ENEMY vs OG scenario_events.c:371-470:
//   an Egyptian city becomes foreign (a trading one stays trading, its route stays open) and
//   MESSAGE_CITY_FELL_TO_ENEMY (338) is posted with phrases 126 / 127 (eg_city_falls title, announcement);
//   a city of any other type is left alone and nothing is posted.
// Every city-status message without a parent phrase uses its subtype's no_reason_A (129 + 4 * subtype).
// Abu (mission 9): Abedju is Egyptian trading, Nubt is Egyptian, Byblos is foreign.
// Markers:
//   [test-marker] city_fell_trading_ok
//   [test-marker] city_fell_egyptian_ok
//   [test-marker] city_fell_not_egyptian_ok
//   [test-marker] city_status_phrases_ok

function test372_fail(msg) {
    __log_info_native('[test:372] FAIL: ' + msg)
}

// Empire city slot == lang id of its name (group 195 old names, 21 new names).
function test372_city(name) {
    for (var id = 0; id < 80; id++) {
        if (__loc(195, id) == name || __loc(21, id) == name) {
            return empire.get_city(id)
        }
    }
    return null
}

function test372_event(tag, subtype, name) {
    city.create_chain_event({ tag_id: tag, type: EVENT_TYPE_CITY_STATUS_CHANGE, subtype: subtype, city: name,
        trigger: EVENT_TRIGGER_ONCE }).execute()
}

function test372_last_is_fall(count_before) {
    var n = __city_message_count()
    if (n != count_before + 1) {
        return false
    }
    var last = n - 1
    return __city_message_mm_text_id(last) == __lang_get_message_uid('message_template_city_fell_to_enemy')
        && __city_message_eventmsg_title_id(last) == PHRASE_eg_city_falls_title
        && __city_message_eventmsg_body_id(last) == PHRASE_eg_city_falls_initial_announcement
        && __test_last_message_eventmsg_phrase_id() == PHRASE_eg_city_falls_no_reason_A
}

function test372_describe(name, count_before) {
    var c = test372_city(name)
    var n = __city_message_count()
    var last = n - 1
    return name + ' type=' + (c ? c.type : -1) + ' open=' + (c ? c.is_open : -1) + ' msgs=' + count_before + '->' + n
        + (n > 0 ? ' mm=' + __city_message_mm_text_id(last) + ' title=' + __city_message_eventmsg_title_id(last)
            + ' body=' + __city_message_eventmsg_body_id(last) + ' phrase=' + __test_last_message_eventmsg_phrase_id()
            : '')
        + ' want mm=' + __lang_get_message_uid('message_template_city_fell_to_enemy')
}

function test372_trading() {
    var name = 'Abedju'
    var c = test372_city(name)
    if (c) {
        c.is_open = true
    }
    if (!c || c.type != EMPIRE_CITY_EGYPTIAN_TRADING || !c.is_open) {
        test372_fail('trading setup: ' + test372_describe(name, __city_message_count()))
        return
    }
    var before = __city_message_count()
    test372_event(49702, EVENT_SUBTYPE_CITY_FELL_TO_ENEMY, name)
    c = test372_city(name)
    if (c.type != EMPIRE_CITY_FOREIGN_TRADING || !c.is_open || !test372_last_is_fall(before)) {
        test372_fail('trading: ' + test372_describe(name, before))
        return
    }
    __log_marker('city_fell_trading_ok')
}

function test372_egyptian() {
    var name = 'Nubt'
    var c = test372_city(name)
    if (!c || c.type != EMPIRE_CITY_EGYPTIAN) {
        test372_fail('egyptian setup: ' + test372_describe(name, __city_message_count()))
        return
    }
    var before = __city_message_count()
    test372_event(49711, EVENT_SUBTYPE_CITY_FELL_TO_ENEMY, name)
    if (test372_city(name).type != EMPIRE_CITY_FOREIGN || !test372_last_is_fall(before)) {
        test372_fail('egyptian: ' + test372_describe(name, before))
        return
    }
    __log_marker('city_fell_egyptian_ok')
}

function test372_not_egyptian() {
    var names = ['Byblos', 'Nubt']
    for (var i = 0; i < names.length; i++) {
        var type = test372_city(names[i]).type
        var before = __city_message_count()
        test372_event(49721 + i, EVENT_SUBTYPE_CITY_FELL_TO_ENEMY, names[i])
        if (test372_city(names[i]).type != type || __city_message_count() != before) {
            test372_fail('not egyptian: ' + test372_describe(names[i], before) + ' type before=' + type)
            return
        }
    }
    __log_marker('city_fell_not_egyptian_ok')
}

// Route opened (subtype 2) and route closed (subtype 3) on Kyrene: a foreign city starts trading, then loses its route.
function test372_phrases() {
    var name = 'Kyrene'
    var want = [[EVENT_SUBTYPE_NEW_TRADE_ROUTE, PHRASE_route_opened_title, PHRASE_route_opened_no_reason_A],
        [EVENT_SUBTYPE_LOST_TRADE_ROUTE, PHRASE_route_closed_title, PHRASE_route_closed_no_reason_A]]
    for (var i = 0; i < want.length; i++) {
        var before = __city_message_count()
        test372_event(49731 + i, want[i][0], name)
        var last = __city_message_count() - 1
        if (last != before || __city_message_eventmsg_title_id(last) != want[i][1]
            || __test_last_message_eventmsg_phrase_id() != want[i][2]) {
            test372_fail('phrases subtype ' + want[i][0] + ': ' + test372_describe(name, before) + ' want title='
                + want[i][1] + ' phrase=' + want[i][2])
            return
        }
    }
    __log_marker('city_status_phrases_ok')
}

function run_test() {
    __log_info_native('[test:372] OG city fell to enemy')
    __game_load_mission(9, 1)
    test372_trading()
    test372_egyptian()
    test372_not_egyptian()
    test372_phrases()
    __test_signal_ready()
}

function check_valid() {
    var markers = ['city_fell_trading_ok', 'city_fell_egyptian_ok', 'city_fell_not_egyptian_ok', 'city_status_phrases_ok']
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:372] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
