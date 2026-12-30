require tests/mods

function is_listed(mod : string) : bool {
    for (i in range(mods_count())) {
        if (mods_name(i) == mod) {
            return true
        }
    }
    return false
}

[export]
function run_test() {
    test_ensure_city_session()
    check(is_listed(MOD), "the mod is listed")
    check(!mods_enabled(MOD), "the mod is off")

    toggle_mods(fixed_array(MOD))
    check(mods_enabled(MOD), "the mod is on")
    check_log("[test-marker] akh_test_mod loaded")
    check_log("[test-marker] akh_test_mod migration.js override")
    check_mod_content("mod")

    toggle_mods(fixed_array(MOD))
    check(!mods_enabled(MOD), "the mod is off again")
    check_no_mod_content()
}
