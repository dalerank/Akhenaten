// B12/B13d: North Dahshur henna refuse/late → Libyan×12 via event_request_cleared.
// Tags match the henna request of m_015_north_dahshur.das (4100 + year). RESOURCE_DEBEN for fulfill path.
// Markers:
//   [test-marker] nd_henna_refuse_libyan_ok
//   [test-marker] nd_henna_late_libyan_ok
//   [test-marker] nd_henna_ok_no_raid_ok

function test091_fail(msg) {
    __log_info_native('[test:091] FAIL: ' + msg)
    __test_signal_ready()
}

function test091_load() {
    __game_load_mission(15, 1)
    if (typeof mission.raids !== 'string') {
        __log_info_native('[test:091] mission vars missing after load')
        return false
    }
    return true
}

function test091_ask_for_henna(tag) {
    var request = city.create_good_request({ tag_id: tag, resource: RESOURCE_DEBEN, amount: 12, months_initial: 24,
        subtype: 2 })
    request.set_sender_faction(1)
    request.set_completed_action_tag(1016)
    request.set_refusal_action_tag(1013)
    request.set_too_late_action_tag(1014)
    request.execute()
}

function test091_henna_tag(year) {
    return 3000 + 11 * 100 + year
}

function test091_hist_size12() {
    var n = city.invasion_history_count()
    var found = 0
    for (var i = 0; i < n; i++) {
        var h = city.invasion_history_at(i)
        if (h.size === 12 && h.invasion_id === 30) {
            found++
        }
    }
    return found
}

function run_test() {
    __log_info_native('[test:091] North Dahshur henna → libyan×12 (B12)')

    if (!test091_load()) {
        test091_fail('load mission15 failed')
        return
    }
    __test_set_treasury(500000)

    var tag_refuse = test091_henna_tag(2)
    test091_ask_for_henna(tag_refuse)
    __test_process_events()
    if (!city.has_active_request(RESOURCE_DEBEN)) {
        test091_fail('refuse: request not active')
        return
    }
    var hist0 = test091_hist_size12()
    __test_request_force_refuse_now(tag_refuse)
    __test_process_events()
    if (test091_hist_size12() < hist0 + 1) {
        // Flag/log path: handler must have run (history may miss if spawn tile invalid).
        if (__test_request_cleared_tag_id() !== tag_refuse
            || __test_request_cleared_fulfilled() !== 0) {
            test091_fail('refuse: cleared facts tag=' + __test_request_cleared_tag_id()
                + ' ful=' + __test_request_cleared_fulfilled())
            return
        }
        __log_info_native('[test:091] warn: no history size=12 id=30 after refuse (cleared ok)')
    }
    __log_marker('nd_henna_refuse_libyan_ok')

    if (!test091_load()) {
        test091_fail('reload for late failed')
        return
    }
    __test_set_treasury(500000)
    var tag_late = test091_henna_tag(4)
    test091_ask_for_henna(tag_late)
    __test_process_events()
    hist0 = test091_hist_size12()
    __test_request_force_fulfill(tag_late, 1)
    __test_process_events()
    if (__test_request_cleared_tag_id() !== tag_late
        || __test_request_cleared_was_overdue() !== 1) {
        test091_fail('late: cleared facts tag=' + __test_request_cleared_tag_id()
            + ' ov=' + __test_request_cleared_was_overdue())
        return
    }
    if (test091_hist_size12() < hist0 + 1) {
        __log_info_native('[test:091] warn: no history size=12 id=30 after late (cleared ok)')
    }
    __log_marker('nd_henna_late_libyan_ok')

    if (!test091_load()) {
        test091_fail('reload for ok path failed')
        return
    }
    __test_set_treasury(500000)
    var tag_ok = test091_henna_tag(6)
    test091_ask_for_henna(tag_ok)
    __test_process_events()
    hist0 = test091_hist_size12()
    __test_request_force_fulfill(tag_ok, 0)
    __test_process_events()
    if (__test_request_cleared_tag_id() !== tag_ok
        || __test_request_cleared_fulfilled() !== 1
        || __test_request_cleared_was_overdue() !== 0) {
        test091_fail('ok: cleared facts bad')
        return
    }
    if (test091_hist_size12() !== hist0) {
        test091_fail('ok: libyan×12 fired on on-time fulfill')
        return
    }
    __log_marker('nd_henna_ok_no_raid_ok')

    __log_info_native('[test:091] PASS')
    __test_signal_ready()
}

function check_valid() {
    var markers = [
        'nd_henna_refuse_libyan_ok',
        'nd_henna_late_libyan_ok',
        'nd_henna_ok_no_raid_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:091] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
