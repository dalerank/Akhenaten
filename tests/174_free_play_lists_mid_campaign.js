// Free play lists remake mission*.js configs (Pharaoh + Cleopatra), not campaign.txt alone.

function run_test() {
    emit window_main_menu.free_play{ value: 0 }
    __test_pump_frames(5)
    __test_draw_frames(2)

    var rows = __test_window_list_size('window_scenario_selection', 'scenario_map_list')
    __log_info_native('[test:174] free_play rows=' + rows)
    if (rows >= 40) {
        __log_info_native('[test-marker] free_play_list_size_ok')
    } else {
        __log_info_native('[test:174] list too short: ' + rows)
    }

    var want = [10, 48, 52]
    for (var w = 0; w < want.length; w++) {
        var sid = want[w]
        var title = __das_call('mission_title', sid)
        var found = false
        for (var i = 0; i < rows && !found; i++) {
            found = __test_window_list_draw_text('window_scenario_selection', 'scenario_map_list', i) === title
        }
        if (found) {
            __log_info_native('[test-marker] free_play_has_mission_' + sid)
        } else {
            __log_info_native('[test:174] missing mission ' + sid)
        }
    }

    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] free_play_list_size_ok')
        && __test_find_inlog('[test-marker] free_play_has_mission_10')
        && __test_find_inlog('[test-marker] free_play_has_mission_48')
        && __test_find_inlog('[test-marker] free_play_has_mission_52')
}
