// Dynasty Mansion info window title: ${building.name} must resolve to a real name,
// not stay literal. The dynasty tier was missing meta.text_id in its config, which
// made cls_name() empty and left "${building.name}" verbatim in the header.

function run_test() {
    __log_info_native('[test:563] mansion info title resolution')
    test_ensure_city_session('data/default.map')

    var types = [
        BUILDING_PERSONAL_MANSION,
        BUILDING_FAMILY_MANSION,
        BUILDING_DYNASTY_MANSION
    ]
    for (var i = 0; i < types.length; i++) {
        var bid = __test_building_create(types[i], -1, -1)
        if (!bid) {
            __log_info_native('[test:563] create failed for type ' + types[i])
            __test_signal_ready()
            return
        }
        __test_show_tile_info(bid)
        __test_pump_frames(5)
        var title = __test_info_ui_text('title')
        __log_info_native('[test:563] type ' + types[i] + ' title=«' + title + '»')
        if (!title || title.indexOf('${') >= 0) {
            __log_info_native('[test:563] broken title for type ' + types[i])
            __test_signal_ready()
            return
        }
        window_go_back()
        __test_pump_frames(2)
    }
    __log_marker('mansion_info_titles_resolve')
    __test_signal_ready()
}

function check_valid() {
    if (!__test_find_inlog('[test-marker] mansion_info_titles_resolve')) {
        __log_info_native('[test:563] missing marker: mansion_info_titles_resolve')
        return false
    }
    return true
}
