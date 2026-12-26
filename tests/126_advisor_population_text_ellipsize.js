// Population advisor info panel: long lines must end with "..." when they overflow
// the row width, and the ellipsized text must still fit on screen.
// Markers:
//   [test-marker] advisor_info_ellipsize_short_ok
//   [test-marker] advisor_info_ellipsize_long_ok
//   [test-marker] advisor_info_ellipsize_width_ok
//   [test-marker] advisor_info_click_popup_ok
//   [test-marker] advisor_info_click_full_no_popup_ok

var T126_WIDTH = 512

function t126_fail(msg) {
    __log_info_native('[test:126] ' + msg)
    __game_language_set_current('en')
    ui.window_city_show()
    __test_pump_frames(2)
    __test_signal_ready()
}

function t126_click_opens_popup(row) {
    emit advisor_population_window.info_line_click{ user_data: row }
    __test_pump_frames(3)
    if (!ui.window_is('window_popup_dialog_ok')) {
        return false
    }
    if (__test_window_ui_text('window_popup_dialog_ok', 'text').length <= 3) {
        return false
    }
    window_go_back()
    __test_pump_frames(3)
    return true
}

function run_test() {
    __log_info_native('[test:126] advisor population info ellipsize')

    var short = "A jelenlegi lakóhelyek befogadóképessége: 12"
    var out_short = __ui_text_ellipsize(short, FONT_NORMAL_WHITE_ON_DARK, T126_WIDTH)
    if (out_short !== short) {
        return t126_fail('short text changed: ' + out_short)
    }
    __log_marker('advisor_info_ellipsize_short_ok')

    var long = "Összességében emberek érkeznek, vagy szeretnének érkezni a városunkba. "
        + "Az alacsony bérek csökkentik a városunkba érkező bevándorlást."
    var out_long = __ui_text_ellipsize(long, FONT_NORMAL_WHITE_ON_DARK, T126_WIDTH)
    if (out_long === long || out_long.substring(out_long.length - 3) !== "...") {
        return t126_fail('long text not ellipsized: ' + out_long)
    }
    __log_marker('advisor_info_ellipsize_long_ok')

    var w_full = __ui_text_width(long, FONT_NORMAL_WHITE_ON_DARK)
    var w_out = __ui_text_width(out_long, FONT_NORMAL_WHITE_ON_DARK)
    if (w_out >= w_full) {
        return t126_fail('ellipsized width ' + w_out + ', full ' + w_full)
    }
    __log_marker('advisor_info_ellipsize_width_ok')

    // The Hungarian lines are long: a click on a truncated one opens a popup with the full text, a line
    // that fits opens nothing.
    test_ensure_city_session('data/default.map')
    __game_language_set_current('hu')
    __test_pump_frames(5)
    city.set_advisor_available(ADVISOR_POPULATION, 1)
    emit event_show_advisor{ advisor: ADVISOR_POPULATION }
    __test_pump_frames(3)
    if (!ui.window_is('advisor_population_window')) {
        return t126_fail('population advisor did not open')
    }
    var popups = 0
    for (var row = 0; row < 4; row++) {
        popups += t126_click_opens_popup(row) ? 1 : 0
        if (!ui.window_is('advisor_population_window')) {
            return t126_fail('popup of row ' + row + ' did not close')
        }
    }
    __log_info_native('[test:126] popups=' + popups)
    if (popups == 0) {
        return t126_fail('no popup for the truncated lines')
    }
    __log_marker('advisor_info_click_popup_ok')
    if (popups == 4) {
        return t126_fail('popup for a line that fits')
    }
    __log_marker('advisor_info_click_full_no_popup_ok')

    __game_language_set_current('en')
    ui.window_city_show()
    __test_pump_frames(5)
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("[test-marker] advisor_info_ellipsize_width_ok")
        && __test_find_inlog("[test-marker] advisor_info_click_popup_ok")
        && __test_find_inlog("[test-marker] advisor_info_click_full_no_popup_ok")
}
