// OG windows 0x4F/0x50: a click on a chief advisor row opens the comment panel with its text and the
// advisor it points to; a click on a god in the religion advisor opens the god's description (group 59, 32+god).
// Markers:
//   [test-marker] advisor_comment_window_ok
//   [test-marker] advisor_comment_window_skip_ok
//   [test-marker] god_description_window_ok

function t378_open_chief() {
    emit event_show_advisor{ advisor: ADVISOR_CHIEF }
    __test_pump_frames(3)
}

// Texts of the comments the report rows open, clicked from the top; stops at `wanted` with its comment open.
function t378_comments(wanted) {
    t378_open_chief()
    var texts = []
    var rows = __test_window_list_size('advisor_chief_window', 'chief_report_list')
    for (var row = 0; row < rows; row++) {
        emit advisor_chief_window.row_click{ user_data: row }
        __test_pump_frames(2)
        if (!ui.window_is('advisor_comment_window')) {
            continue
        }
        texts.push(__test_window_ui_text('advisor_comment_window', 'text'))
        if (texts[texts.length - 1] == wanted) {
            break
        }
        window_go_back()
        __test_pump_frames(2)
    }
    return texts
}

function t378_leave() {
    ui.window_city_show()
    __test_advisor_state_clear()
    __test_pump_frames(2)
    __test_signal_ready()
}

function t378_fail(msg) {
    __log_info_native('[test:378] ' + msg)
    t378_leave()
}

function run_test() {
    __log_info_native('[test:378] advisor comment window')
    test_ensure_city_session('data/default.map')
    city.set_advisor_available(ADVISOR_CHIEF, 1)
    city.set_advisor_available(ADVISOR_RELIGION, 1)

    __test_advisor_state_clear()
    __test_advisor_state_set('health', 55)
    t378_comments(__loc(61, 119))
    if (!ui.window_is('advisor_comment_window')) {
        return t378_fail('no row opens the health comment')
    }
    emit advisor_comment_window.go_advisor{ value: 0 }
    __test_pump_frames(3)
    if (!ui.window_is('advisor_health_window')) {
        return t378_fail('the health comment points to ' + __game_window_get_id())
    }
    __log_marker('advisor_comment_window_ok')

    __test_advisor_state_set('sentiment', 40)
    var unhappy = t378_comments(null).length
    __test_advisor_state_set('sentiment', 100)
    var happy = t378_comments(null).length
    if (happy >= unhappy) {
        return t378_fail('sentiment 100 opened a comment: ' + happy + ' comments, ' + unhappy + ' at 40')
    }
    __log_marker('advisor_comment_window_skip_ok')

    emit event_show_advisor{ advisor: ADVISOR_RELIGION }
    __test_pump_frames(3)
    emit advisor_religion_window.god_click{ user_data: 1 }
    __test_pump_frames(3)
    if (!ui.window_is('god_description_window')
        || __test_window_ui_text('god_description_window', 'text') != __loc(59, 32 + gods[1].type)) {
        return t378_fail('god description text "' + __test_window_ui_text('god_description_window', 'text') + '"')
    }
    __log_marker('god_description_window_ok')
    t378_leave()
}

function check_valid() {
    return __test_find_inlog('[test-marker] advisor_comment_window_ok')
        && __test_find_inlog('[test-marker] advisor_comment_window_skip_ok')
        && __test_find_inlog('[test-marker] god_description_window_ok')
}
