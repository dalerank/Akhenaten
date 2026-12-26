// Mods: a mod whose script throws is reported broken, and the error does not stop the rest of
// the JS (the next mod queued in the same sync still runs, calls into JS keep working).
// Markers:
//   [test-marker] mods_broken_ok

function t312_fail(msg) {
    __log_info_native('[test:312] FAIL: ' + msg)
}

function t312_max_tax() {
    var rate = city.taxes.tax_percentage
    emit event_finance_change_tax{ value: 100 }
    __test_process_events()
    var max_tax = city.taxes.tax_percentage
    emit event_finance_change_tax{ value: rate - max_tax }
    __test_process_events()
    return max_tax
}

function run_test() {
    test_ensure_city_session('data/default.map')
    mods.toggle('akh_test_broken_mod')
    mods.toggle('akh_test_mod')
    mods.remount()
    __test_pump_frames(3)

    if (!__test_find_inlog('[test-marker] akh_test_broken_mod start')) {
        t312_fail('broken mod did not run')
    } else if (!mods.broken('akh_test_broken_mod')) {
        t312_fail('broken mod not reported')
    } else if (mods.broken('akh_test_mod')) {
        t312_fail('working mod reported broken')
    } else if (__js_global('akh_test_mod_speech') !== 'mod' || t312_max_tax() != 77) {
        t312_fail('scripts after the failing one did not run')
    } else {
        __log_marker('mods_broken_ok')
    }

    mods.toggle('akh_test_broken_mod')
    mods.toggle('akh_test_mod')
    mods.remount()
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] mods_broken_ok')
        && __test_find_inlog('[mods] akh_test_broken_mod is broken')
        && !mods.enabled('akh_test_broken_mod') && !mods.enabled('akh_test_mod')
        && t312_max_tax() != 77
}
