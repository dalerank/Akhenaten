// B12/B13d: North Dahshur troops request (i=11 of m_015_north_dahshur.das) refused / late → kingdom rating −40 (i=13)
// / −20 (i=14) → Libyan×10-15 (i=30), announced 36 months later and attacking 30 months after that.
// Markers:
//   [test-marker] nd_henna_refuse_libyan_ok
//   [test-marker] nd_henna_late_libyan_ok
//   [test-marker] nd_henna_ok_no_raid_ok

var TEST091_TROOPS_REQUEST = 11

function test091_fail(msg) {
    __log_info_native('[test:091] FAIL: ' + msg)
    __test_signal_ready()
}

function test091_raids() {
    var raids = 0
    for (var size = 10; size <= 15; size++) {
        raids += __test_count_inlog(' invader=' + EVENT_INVADER_ENEMY + ' size=' + size + ' ')
    }
    return raids
}

// Answers the troops request in its month; returns the months until the Libyan raid i=30, 0 = none in 80 months.
function test091_raid_after(outcome) {
    __game_load_mission(15, 1)
    var start = 24 * 12 + 1
    __test_simtime_set(24, 1)
    __test_request_answer(TEST091_TROOPS_REQUEST, outcome)
    for (var i = 1; i <= 80; i++) {
        __test_simtime_set(((start + i) / 12) | 0, (start + i) % 12)
        __test_clear_enemy_formations()
        var raids = test091_raids()
        __test_process_scenario_events()
        __test_process_invasions()
        if (test091_raids() > raids) {
            return i
        }
    }
    return 0
}

function run_test() {
    __log_info_native('[test:091] North Dahshur troops request → libyan raid (B12)')

    var cases = [
        { marker: 'nd_henna_ok_no_raid_ok', outcome: 0, first: 0, last: 0 },
        { marker: 'nd_henna_refuse_libyan_ok', outcome: 1, first: 66, last: 67 },
        { marker: 'nd_henna_late_libyan_ok', outcome: 2, first: 67, last: 68 }
    ]
    for (var i = 0; i < cases.length; i++) {
        var months = test091_raid_after(cases[i].outcome)
        if (months < cases[i].first || months > cases[i].last) {
            test091_fail(cases[i].marker + ': raid after ' + months + ' months, want ' + cases[i].first + ' to '
                + cases[i].last)
            return
        }
        __log_marker(cases[i].marker)
    }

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
