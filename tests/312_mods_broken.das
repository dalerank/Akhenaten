require tests/mods

let BROKEN_MOD = "akh_test_broken_mod"

[export]
function run_test() {
    test_ensure_city_session()
    toggle_mods(fixed_array(BROKEN_MOD, MOD))
    check_log("[test-marker] akh_test_broken_mod start")
    check(mods_broken(BROKEN_MOD), "the mod with the error is broken")
    check_log("[mods] akh_test_broken_mod is broken")
    check(!mods_broken(MOD), "the other mod is not broken")
    check_mod_content("mod")

    toggle_mods(fixed_array(BROKEN_MOD, MOD))
    check(!mods_enabled(BROKEN_MOD), "the broken mod is off")
    check(!mods_enabled(MOD), "the other mod is off")
    check_no_mod_content()
}
