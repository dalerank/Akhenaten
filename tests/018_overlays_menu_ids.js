// Overlay smoke: overlay ids resolve, stock column and tooltip steps, and Cleopatra Y/Z/H hotkey defaults.
// Markers:
//   [test-marker] overlays_menu_ids_ok
//   [test-marker] overlays_hotkeys_ok
//   [test-marker] overlays_stocks_ok
//   [test-marker] overlays_helpers_ok

function run_test() {
    __log_info_native('[test:018] overlays menu ids / stocks')
    test_ensure_city_session('data/default.map')
    __test_set_treasury(50000)
    game.paused = false

    var ids = [
        OVERLAY_GRAIN, OVERLAY_CHICKPEAS, OVERLAY_POMEGRANATES, OVERLAY_FIGS,
        OVERLAY_MEAT, OVERLAY_GAME, OVERLAY_POTTERY, OVERLAY_JEWELRY, OVERLAY_LINEN,
        OVERLAY_BREWERY, OVERLAY_DISEASE, OVERLAY_INFECTED_HOUSING, OVERLAY_MALARIA,
        OVERLAY_WATER_CROSSINGS, OVERLAY_EMPTY_HOUSING, OVERLAY_IRRIGATION,
        OVERLAY_FLOOD_BASIN, OVERLAY_CITY_DEFENSES, OVERLAY_HIDE_CLIFFS,
        OVERLAY_MALARIA_RISK, OVERLAY_PROBLEMS, OVERLAY_COUTHOUSE
    ]

    for (var i = 0; i < ids.length; i++) {
        if (ids[i] <= OVERLAY_NONE || ids[i] >= OVERLAY_SIZE) {
            __log_info_native('[test:018] invalid overlay id index=' + i + ' value=' + ids[i])
            __test_signal_ready()
            return
        }
        city.current_overlay = ids[i]
        var title = __city_get_overlay_title(ids[i])
        if (!title) {
            __log_info_native('[test:018] empty title for overlay ' + ids[i])
            __test_signal_ready()
            return
        }
    }
    city.current_overlay = OVERLAY_NONE
    __log_marker('overlays_menu_ids_ok')

    // Cleopatra hotkeys: Y / Z / H defaults (use_defaults=1 ignores user conf).
    // KEY_Y=25 KEY_Z=26 KEY_H=8 KEY_NONE=0 KEY_MOD_NONE=0
    var malaria_hk = __hotkey_read_mapping(HOTKEY_SHOW_OVERLAY_MALARIA_RISK, 1)
    var disease_hk = __hotkey_read_mapping(HOTKEY_SHOW_OVERLAY_DISEASE, 1)
    var cliffs_hk = __hotkey_read_mapping(HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS, 1)
    var vacant_hk = __hotkey_read_mapping(HOTKEY_BUILD_VACANT_HOUSE, 1)
    var plaza_hk = __hotkey_read_mapping(HOTKEY_BUILD_PLAZA, 1)
    if (!malaria_hk || malaria_hk.key != 25 || malaria_hk.modifiers != 0
        || !disease_hk || disease_hk.key != 26 || disease_hk.modifiers != 0
        || !cliffs_hk || cliffs_hk.key != 8 || cliffs_hk.modifiers != 0
        || !vacant_hk || vacant_hk.key != 0
        || !plaza_hk || plaza_hk.key != 0) {
        __log_info_native('[test:018] OV5 hotkey defaults mismatch'
            + ' malaria=' + (malaria_hk ? malaria_hk.key + '/' + malaria_hk.modifiers : 'null')
            + ' disease=' + (disease_hk ? disease_hk.key + '/' + disease_hk.modifiers : 'null')
            + ' cliffs=' + (cliffs_hk ? cliffs_hk.key + '/' + cliffs_hk.modifiers : 'null')
            + ' vacant=' + (vacant_hk ? vacant_hk.key + '/' + vacant_hk.modifiers : 'null')
            + ' plaza=' + (plaza_hk ? plaza_hk.key + '/' + plaza_hk.modifiers : 'null'))
        __test_signal_ready()
        return
    }
    __log_marker('overlays_hotkeys_ok')

    var hid = test_building_place(BUILDING_HOUSE_CRUDE_HUT, -1, -1)
    if (!hid) {
        hid = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, -1, -1)
    }
    if (!hid) {
        __log_info_native('[test:018] failed to place house')
        __test_signal_ready()
        return
    }
    __test_house_set_population(hid, 20)
    var house = city.get_house(hid)
    if (!house) {
        __log_info_native('[test:018] house wrapper missing')
        __test_signal_ready()
        return
    }

    var stocks = [
        { amount: 0, height: -1, tooltip: '#pottery_stocks_none' },
        { amount: 30, height: 3, tooltip: '#pottery_stocks_low' },
        { amount: 70, height: 7, tooltip: '#pottery_stocks_medium' },
        { amount: 71, height: 7, tooltip: '#pottery_stocks_high' },
        { amount: 99, height: 9, tooltip: '#pottery_stocks_high' },
        { amount: 100, height: 10, tooltip: '#pottery_stocks_high' },
        { amount: 250, height: 10, tooltip: '#pottery_stocks_high' }
    ]
    for (var s = 0; s < stocks.length; s++) {
        var stock = stocks[s]
        house.set_inv(0, stock.amount)
        var height = __test_overlay_column_height(OVERLAY_POTTERY, hid)
        var tooltip = __test_overlay_tooltip(OVERLAY_POTTERY, hid)
        if (height != stock.height || tooltip != __loc(stock.tooltip)) {
            __log_info_native('[test:018] pottery ' + stock.amount + ': height ' + height + ' tooltip ' + tooltip)
            __test_signal_ready()
            return
        }
    }
    house.set_inv(0, 0)

    city.current_overlay = OVERLAY_BREWERY
    var beer = house.inv(3)
    city.current_overlay = OVERLAY_POTTERY
    var pottery = house.inv(0)
    city.current_overlay = OVERLAY_DISEASE
    city.current_overlay = OVERLAY_INFECTED_HOUSING
    city.current_overlay = OVERLAY_EMPTY_HOUSING
    city.current_overlay = OVERLAY_CITY_DEFENSES
    city.current_overlay = OVERLAY_NONE

    __log_info_native('[test:018] house stocks beer=' + beer + ' pottery=' + pottery)
    __log_marker('overlays_stocks_ok')
    __log_marker('overlays_helpers_ok')
    __test_signal_ready()
}

function check_valid() {
    var markers = ['overlays_menu_ids_ok', 'overlays_hotkeys_ok', 'overlays_stocks_ok', 'overlays_helpers_ok']
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:018] FAIL: missing marker ' + markers[i])
            return false
        }
    }
    return true
}
