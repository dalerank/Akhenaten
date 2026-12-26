// After Timna victory the Behdet/Abydos fork map must reopen from the next mission's briefing Back button;
// it used to reload Timna instead. The Back button of a mission outside the fork leads nowhere.
// Markers:
//   [test-marker] timna_briefing_go_back_ok

var __test130_ok = false

function test130_fail(msg) {
    __log_info_native('[test:130] FAIL: ' + msg)
    __test_signal_ready()
}

function run_test() {
    __log_info_native('[test:130] Timna briefing go_back restores choice map')

    __das_call('open_mission_fork', 5)
    __test_pump_frames(5)
    if (!ui.window_is('mission_choice_window')) {
        test130_fail('no fork map after Timna')
        return
    }

    emit mission_choice_window.choose{ param1: 0 }
    __test_pump_frames(5)
    if (!ui.window_is('mission_briefing_window') || scenario.campaign_scenario_id != 6) {
        test130_fail('Behdet briefing not opened, scenario ' + scenario.campaign_scenario_id)
        return
    }

    emit mission_briefing_window.go_back{ value: 0 }
    __test_pump_frames(5)
    if (!ui.window_is('mission_choice_window')) {
        test130_fail('go_back did not reopen the fork map')
        return
    }

    __game_load_mission(8, 1)
    __test_pump_frames(5)
    emit mission_briefing_window.go_back{ value: 0 }
    __test_pump_frames(5)
    if (!ui.window_is('mission_briefing_window')) {
        test130_fail('go_back left the briefing of a mission outside the fork')
        return
    }

    __log_marker('timna_briefing_go_back_ok')
    __test130_ok = true
    __log_info_native('[test:130] PASS')
    __test_signal_ready()
}

function check_valid() {
    return __test130_ok && __test_find_inlog('[test-marker] timna_briefing_go_back_ok')
}
