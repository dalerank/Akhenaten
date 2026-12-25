// Building info window labels are translated when the window configs load; a language
// switch must reload them too, otherwise the previous language's title sticks around.
function run_test() {
    var prev_lang = __game_language_current()
    test_ensure_city_session('data/default.map')
    var bid = __test_building_create(BUILDING_GRANARY, -1, -1)
    if (!bid) {
        __log_info_native('[test:595] __test_building_create failed')
        __test_signal_ready()
        return
    }

    __game_language_set_current("en")
    __test_pump_frames(5)
    var en_want = __loc("#granary_info_title")
    __test_show_tile_info(bid)
    __test_pump_frames(5)
    var en_title = __test_info_ui_text('title')
    window_go_back()
    __test_pump_frames(2)

    __game_language_set_current("hu")
    __test_pump_frames(5)
    var hu_want = __loc("#granary_info_title")
    __test_show_tile_info(bid)
    __test_pump_frames(5)
    var hu_title = __test_info_ui_text('title')
    window_go_back()
    __test_pump_frames(2)

    if (!en_title || en_title !== en_want) {
        __log_info_native('[test:595] en title mismatch: «' + en_title + '» want «' + en_want + '»')
    } else if (!hu_title || hu_title !== hu_want || hu_title === en_title) {
        __log_info_native('[test:595] hu title mismatch: «' + hu_title + '» want «' + hu_want + '»')
    } else {
        __log_marker('language_switch_info_title_ok')
    }

    __game_language_set_current(prev_lang && prev_lang !== "" ? prev_lang : "en")
    __test_pump_frames(2)
    __test_signal_ready()
}

function check_valid() {
    if (!__test_find_inlog('[test-marker] language_switch_info_title_ok')) {
        __log_info_native('[test:595] missing marker')
        return false
    }
    return true
}
