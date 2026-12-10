// FN1 smoke: the finance advisor's "uncollected this year" (OG yearly_uncollected_plebs + nobles) grows only from
// houses without tax coverage, and with the tax rate.
// Markers:
//   [test-marker] finance_unc_nonneg_ok
//   [test-marker] finance_unc_uncovered_ok
//   [test-marker] finance_unc_covered_ok
//   [test-marker] finance_unc_taxpct_ok
//   [test-marker] finance_estimate_all_ok

function run_test() {
    __log_info_native('[test:052] finance advisor yearly uncollected (FN1)')
    test_reload_city_session('data/default.map')
    __test_pump_frames(2)

    var hid = test_building_place(BUILDING_HOUSE_CRUDE_HUT, -1, -1)
    if (!hid) {
        hid = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, -1, -1)
    }
    if (!hid || __test_house_set_population(hid, 100) < 1) {
        __log_info_native('[test:052] house setup failed hid=' + hid)
        __test_signal_ready()
        return
    }

    var house = city.get_house(hid)
    if (!house) {
        __log_info_native('[test:052] city.get_house failed')
        __test_signal_ready()
        return
    }

    var unc_start = __city_taxes_yearly_uncollected() | 0
    if (unc_start < 0) {
        __log_info_native('[test:052] yearly uncollected negative: ' + unc_start)
        __test_signal_ready()
        return
    }
    __log_marker('finance_unc_nonneg_ok')

    house.tax_coverage = 0
    __city_taxes.tax_percentage = 10
    __city_finance_collect_monthly_taxes()
    var unc_month = (__city_taxes_yearly_uncollected() | 0) - unc_start
    if (unc_month <= 0) {
        __log_info_native('[test:052] uncovered house should add uncollected, got ' + unc_month)
        __test_signal_ready()
        return
    }
    __log_marker('finance_unc_uncovered_ok')

    house.tax_coverage = 50
    var unc_before_covered = __city_taxes_yearly_uncollected() | 0
    __city_finance_collect_monthly_taxes()
    var unc_covered = (__city_taxes_yearly_uncollected() | 0) - unc_before_covered
    if (unc_covered != 0) {
        __log_info_native('[test:052] covered house should add nothing uncollected, got ' + unc_covered)
        __test_signal_ready()
        return
    }
    __log_marker('finance_unc_covered_ok')

    house.tax_coverage = 0
    __city_taxes.tax_percentage = 20
    var unc_before_hi = __city_taxes_yearly_uncollected() | 0
    __city_finance_collect_monthly_taxes()
    var unc_hi = (__city_taxes_yearly_uncollected() | 0) - unc_before_hi
    if (unc_hi <= unc_month) {
        __log_info_native('[test:052] higher tax% should add more uncollected: month=' + unc_month + ' hi=' + unc_hi)
        __test_signal_ready()
        return
    }
    __log_marker('finance_unc_taxpct_ok')
    __log_marker('finance_estimate_all_ok')
    __test_signal_ready()
}

function check_valid() {
    var markers = [
        'finance_unc_nonneg_ok',
        'finance_unc_uncovered_ok',
        'finance_unc_covered_ok',
        'finance_unc_taxpct_ok',
        'finance_estimate_all_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        var marker = '[test-marker] ' + markers[i]
        if (!__test_find_inlog(marker)) {
            __log_info_native('[test:052] missing marker: ' + marker)
            return false
        }
    }
    return true
}
