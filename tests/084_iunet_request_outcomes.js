// B13a: the outcomes of the requests of Iunet, by the event table of m_016_iunet.das. A late meat or pottery request
// lowers the kingdom rating (i=7), whose on_completed points at the calendar raid i=8; as that is not a chain-only
// event, OG sends no raid. The refused limestone request lowers the rating (i=18) and that sends the Egyptian army
// i=16, each 2 months on.
// Markers:
//   [test-marker] iunet_meat_late_no_raid_ok
//   [test-marker] iunet_pottery_late_no_raid_ok
//   [test-marker] iunet_meat_ok_leaf_only_ok
//   [test-marker] iunet_limestone_refuse_egypt_ok
//   [test-marker] iunet_favour_not_egypt24_ok
//   [test-marker] iunet_kr0_refuse_egypt24_ok

var TEST084 = { fulfilled: 0, refused: 1, late: 2, meat: 4, pottery: 10, limestone: 14, favour: 19 }

function test084_fail(msg) {
    __log_info_native('[test:084] FAIL: ' + msg)
    __test_signal_ready()
}

function test084_load(rating) {
    __game_load_mission(16, 1)
    __test_kingdom_set_rating(rating)
}

// The Kushite raid i=8 and the Egyptian army i=16 that have attacked so far.
function test084_raids() {
    return { kushite: __test_count_inlog(' invader=' + EVENT_INVADER_ENEMY + ' size=10 route=9 '),
        egyptian: __test_count_inlog(' invader=' + EVENT_INVADER_EGYPT + ' size=24 route=10 ') }
}

// Answers the request in the given month and runs the events of the months after it; returns the rating and the
// raids as [months after the answer, Egyptian].
function test084_answer(event, outcome, year, month, months) {
    var start = year * 12 + month
    var attacks = []
    __test_simtime_set(year, month)
    __test_request_answer(event, outcome)
    for (var i = 1; i <= months; i++) {
        var abs = start + i
        __test_simtime_set((abs / 12) | 0, abs % 12)
        var before = test084_raids()
        __test_process_scenario_events()
        __test_process_invasions()
        var after = test084_raids()
        if (after.kushite > before.kushite || after.egyptian > before.egyptian) {
            attacks.push({ months: i, egyptian: after.egyptian > before.egyptian })
        }
    }
    return { rating: __test_kingdom_rating(), attacks: attacks }
}

function test084_wrong(got, rating, attack_months) {
    if (got.rating != rating) {
        return 'kingdom rating ' + got.rating + ', want ' + rating
    }
    if (got.attacks.length != (attack_months ? 1 : 0)) {
        return got.attacks.length + ' raids'
    }
    if (attack_months && (got.attacks[0].months != attack_months || !got.attacks[0].egyptian)) {
        return 'the raid came after ' + got.attacks[0].months + ' months, Egyptian x24 = ' + got.attacks[0].egyptian
    }
    return ''
}

function run_test() {
    __log_info_native('[test:084] Iunet request outcomes (B13a)')

    var cases = [
        { marker: 'iunet_meat_late_no_raid_ok', event: TEST084.meat, outcome: TEST084.late, year: 3, month: 2,
            months: 8, rating: 45 },
        { marker: 'iunet_pottery_late_no_raid_ok', event: TEST084.pottery, outcome: TEST084.late, year: 5, month: 2,
            months: 7, rating: 45 },
        { marker: 'iunet_meat_ok_leaf_only_ok', event: TEST084.meat, outcome: TEST084.fulfilled, year: 3, month: 2,
            months: 8, rating: 60 },
        { marker: 'iunet_limestone_refuse_egypt_ok', event: TEST084.limestone, outcome: TEST084.refused, year: 10,
            month: 5, months: 12, rating: 10, attack: 6 }
    ]
    for (var i = 0; i < cases.length; i++) {
        var c = cases[i]
        test084_load(50)
        var wrong = test084_wrong(test084_answer(c.event, c.outcome, c.year, c.month, c.months), c.rating, c.attack)
        if (wrong) {
            test084_fail(c.marker + ': ' + wrong)
            return
        }
        __log_marker(c.marker)
    }
    if (__test_event_trigger(TEST084.favour) != EVENT_TRIGGER_BY_FAVOUR) {
        test084_fail('limestone refuse: favour event spent (should be egypt×24 only)')
        return
    }

    // --- favour≠egypt×24: KR0 sends the events[] favour army (pak i=19, Pharaoh×15) ---
    test084_load(0)
    var favour_count = __test_events_count()
    __test_kingdom_favour_update()
    if (__test_events_count() != favour_count + 1
        || __test_invasion_event_amount(favour_count) != 15) {
        test084_fail('favour: no Pharaoh×15 army at KR0 (events=' + __test_events_count() + ')')
        return
    }
    __log_marker('iunet_favour_not_egypt24_ok')

    // --- KR0 + limestone refuse still → egypt×24 ---
    test084_load(0)
    var at_zero = test084_wrong(test084_answer(TEST084.limestone, TEST084.refused, 10, 5, 12), 0, 6)
    if (at_zero) {
        test084_fail('KR0+refuse: ' + at_zero)
        return
    }
    __log_marker('iunet_kr0_refuse_egypt24_ok')

    __log_info_native('[test:084] PASS')
    __test_signal_ready()
}

function check_valid() {
    var markers = [
        'iunet_meat_late_no_raid_ok',
        'iunet_pottery_late_no_raid_ok',
        'iunet_meat_ok_leaf_only_ok',
        'iunet_limestone_refuse_egypt_ok',
        'iunet_favour_not_egypt24_ok',
        'iunet_kr0_refuse_egypt24_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:084] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
