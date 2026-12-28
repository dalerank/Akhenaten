// Mods: two enabled mods ship the same migration.js; the one later in id order (akh_test_mod_b)
// wins no matter which was enabled first, and the clash is logged.
// Markers:
//   [test-marker] mods_order_ok

function t311_fail(msg) {
    __log_info_native('[test:311] FAIL: ' + msg)
}

function t311_enable(id) {
    if (!mods.enabled(id)) {
        mods.toggle(id)
    }
    mods.remount()
    __test_pump_frames(3)
}

function run_test() {
    // Enable the winner first: the order must not depend on toggle history.
    t311_enable('akh_test_mod_b')
    t311_enable('akh_test_mod')

    var script = __js_global('akh_test_mod_script')
    if (!mods.enabled('akh_test_mod') || !mods.enabled('akh_test_mod_b')) {
        t311_fail('mods not enabled')
    } else if (script !== 'mod_b') {
        t311_fail('migration.js from the wrong mod: ' + script)
    } else if (!__test_find_inlog('[mods] conflict migration.js: akh_test_mod_b overrides akh_test_mod')) {
        t311_fail('conflict not logged')
    } else {
        __log_marker('mods_order_ok')
    }

    mods.toggle('akh_test_mod')
    mods.toggle('akh_test_mod_b')
    mods.remount()
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] mods_order_ok')
        && !mods.enabled('akh_test_mod') && !mods.enabled('akh_test_mod_b')
        && __js_global('akh_test_mod_script') === undefined
}
