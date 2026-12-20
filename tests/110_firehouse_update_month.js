// Firehouse update_month (JS in firehouse.js):
// 1) A served month bumps months_active / year / total and clears the month count.
// 2) An idle month leaves months_active unchanged and still clears the month count.

var __test110_ok = false

function run_test() {
    __log_info_native('[test:110] firehouse update_month stats')
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    var bid = test_building_place(BUILDING_FIREHOUSE, -1, -1)
    if (!bid) {
        __log_info_native('[test:110] place failed')
        __test_signal_ready()
        return
    }

    var ev = { bid: bid }
    var f = city.get_firehouse(bid)
    if (!f) {
        __log_info_native('[test:110] get_firehouse failed')
        __test_signal_ready()
        return
    }

    var b = city.get_building(bid)
    if (b.overlay != OVERLAY_FIRE) {
        __log_info_native('[test:110] FAIL: overlay=' + b.overlay + ' expected OVERLAY_FIRE=' + OVERLAY_FIRE)
        __test_signal_ready()
        return
    }
    __log_marker('test110_overlay_fire')

    f.buildings_served_this_month = 3
    __test_building_call(ev.bid, 'update_month')
    f = city.get_firehouse(bid)
    if (f.buildings_served_this_month != 0
        || f.months_active != 1
        || f.buildings_served_this_year != 3
        || f.total_buildings_served != 3) {
        __log_info_native('[test:110] FAIL: served month stats'
            + ' month=' + f.buildings_served_this_month
            + ' active=' + f.months_active
            + ' year=' + f.buildings_served_this_year
            + ' total=' + f.total_buildings_served)
        __test_signal_ready()
        return
    }
    __log_marker('test110_served_month_accumulates')

    __test_building_call(ev.bid, 'update_month')
    f = city.get_firehouse(bid)
    if (f.months_active != 1
        || f.buildings_served_this_year != 3
        || f.total_buildings_served != 3
        || f.buildings_served_this_month != 0) {
        __log_info_native('[test:110] FAIL: idle month changed stats'
            + ' month=' + f.buildings_served_this_month
            + ' active=' + f.months_active
            + ' year=' + f.buildings_served_this_year
            + ' total=' + f.total_buildings_served)
        __test_signal_ready()
        return
    }
    __log_marker('test110_idle_month_unchanged')

    __test_building_call(ev.bid, 'update_year')
    f = city.get_firehouse(bid)
    if (f.buildings_served_this_year != 0
        || f.total_buildings_served != 3
        || f.months_active != 1) {
        __log_info_native('[test:110] FAIL: year reset stats'
            + ' year=' + f.buildings_served_this_year
            + ' total=' + f.total_buildings_served
            + ' active=' + f.months_active)
        __test_signal_ready()
        return
    }
    __log_marker('test110_year_resets_served')

    __test110_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test110_ok
        && __test_find_inlog('[test-marker] test110_overlay_fire')
        && __test_find_inlog('[test-marker] test110_served_month_accumulates')
        && __test_find_inlog('[test-marker] test110_idle_month_unchanged')
        && __test_find_inlog('[test-marker] test110_year_resets_served')
}
