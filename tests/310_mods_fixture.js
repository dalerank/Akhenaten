// Mods: the folder mod tests/fixtures/mods/akh_test_mod is listed, and enabling it applies
// 1) a config override from a new file (the title of the first game_feature_groups row),
// 2) a script override of a built-in path (speech.js defines akh_test_mod_speech).
// Disabling it rebuilds the VM without the mod, so check_valid (reloaded by the runner) sees the
// built-in values again.
// Under --integraltests mods come only from --mods (default tests/fixtures/mods), so the
// user's own mods and enabled list never reach the suite.
// Markers:
//   [test-marker] mods_fixture_listed
//   [test-marker] mods_fixture_overrides_ok

var t310_mod = 'akh_test_mod'

function t310_fail(msg) {
    __log_info_native('[test:310] FAIL: ' + msg)
}

function t310_listed(id) {
    for (var i = 0; i < mods.count(); i++) {
        if (mods.name(i) == id) {
            return true
        }
    }
    return false
}

function t310_group_title() {
    return __game_feature_group_title(0)
}

function run_test() {
    test_ensure_city_session('data/default.map')
    if (!t310_listed(t310_mod)) {
        t310_fail('fixture mod is not listed')
        __test_signal_ready()
        return
    }
    __log_marker('mods_fixture_listed')

    if (mods.enabled(t310_mod)) {
        t310_fail('fixture mod is enabled before the test enabled it')
    }

    mods.toggle(t310_mod)
    mods.remount()
    __test_pump_frames(3)

    var title = t310_group_title()
    if (!mods.enabled(t310_mod)) {
        t310_fail('mod not enabled after toggle')
    } else if (!__test_find_inlog('[test-marker] akh_test_mod loaded')) {
        t310_fail('mod script did not run')
    } else if (title != 'mod title') {
        t310_fail('config override not applied: ' + title)
    } else if (__js_global('akh_test_mod_speech') !== 'mod'
               || !__test_find_inlog('[test-marker] akh_test_mod speech.js override')) {
        t310_fail('speech.js override did not run')
    } else {
        __log_marker('mods_fixture_overrides_ok')
    }

    mods.toggle(t310_mod)
    mods.remount()
    __test_signal_ready()
}

function check_valid() {
    if (!__test_find_inlog('[test-marker] mods_fixture_listed')
        || !__test_find_inlog('[test-marker] mods_fixture_overrides_ok')) {
        return false
    }
    if (mods.enabled(t310_mod)) {
        t310_fail('mod still enabled after the second toggle')
        return false
    }
    if (t310_group_title() == 'mod title' || __js_global('akh_test_mod_speech') !== undefined) {
        t310_fail('mod overrides survived disabling: ' + t310_group_title())
        return false
    }
    return true
}
