// A depopulated plague house (population 0 but not a vacant lot) must not show an
// empty info window: the init used to return after setting only the title, leaving
// the dialog blank. It must show the "Diseased" label + infestation countdown.

function run_test() {
    __log_info_native('[test:565] plague-empty house info window')
    test_reload_city_session('data/default.map')

    // Build at an explicit spot so the test never reuses a pre-placed map house.
    var bid = __test_building_create(BUILDING_HOUSE_STURDY_HUT, 25, 25)
    if (!bid) {
        __log_info_native('[test:565] create failed')
        __test_signal_ready()
        return
    }
    __test_house_set_population(bid, 0)
    var house = city.get_house(bid)
    house.has_plague = true
    house.disease_days = 3

    if (house.is_vacant_lot) {
        __log_info_native('[test:565] plague house must not be a vacant lot (vacant=' + house.is_vacant_lot + ')')
        __test_signal_ready()
        return
    }

    __test_show_tile_info(bid)
    __test_pump_frames(5)

    var people = __test_info_ui_text('people_text')
    var addInfo = __test_info_ui_text('additional_info')
    __log_info_native('[test:565] people=«' + people + '» additional=«' + addInfo + '»')
    if (!people && !addInfo) {
        __log_info_native('[test:565] window is empty for a plague house')
        __test_signal_ready()
        return
    }
    __log_marker('plague_empty_house_info_ok')
    window_go_back()
    __test_pump_frames(2)

    __test_signal_ready()
}

function check_valid() {
    if (!__test_find_inlog('[test-marker] plague_empty_house_info_ok')) {
        __log_info_native('[test:565] missing marker: plague_empty_house_info_ok')
        return false
    }
    return true
}
