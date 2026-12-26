// #709: Single cities title must not fall through to history message 199 ("Bazaar")
// when campaign_scenario_id is -1 (map not in custom_missions).

function run_test() {
    var ok = true;

    try {
        var neg = __das_call('mission_title', -1);
        if (neg === "Bazaar") {
            __log_info_native("[cmapseltitle] __das_call('mission_title', -1) still 'Bazaar'");
            ok = false;
        }
        if (neg !== "No title") {
            __log_info_native("[cmapseltitle] __das_call('mission_title', -1) expected 'No title', got '" + neg + "'");
            ok = false;
        }
    } catch (e) {
        __log_info_native("[cmapseltitle] __das_call('mission_title', -1) threw: " + e);
        ok = false;
    }

    try {
        test_reload_city_session("data/default.map");
        window_show_by_id("window_scenario_selection_custom");
        __test_pump_frames(2);
        emit window_scenario_selection_custom.click_item{ text: "Unreliant" };
        __test_pump_frames(2);
        var title = __test_window_ui_text("window_scenario_selection_custom", "side_mission_title");
        if (title !== "default") {
            __log_info_native("[cmapseltitle] strip bad: '" + title + "'");
            ok = false;
        }
    } catch (e) {
        __log_info_native("[cmapseltitle] the custom map window threw: " + e);
        ok = false;
    }

    __log_info_native(ok ? "[cmapseltitle] ok" : "[cmapseltitle] fail");
    __test_signal_ready();
}

function check_valid() {
    return __test_find_inlog("[cmapseltitle] ok");
}
