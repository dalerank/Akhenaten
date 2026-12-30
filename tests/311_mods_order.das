require tests/mods

[export]
function run_test() {
    toggle_mods(fixed_array(MOD_B))
    toggle_mods(fixed_array(MOD))
    check(mods_enabled(MOD), "the first mod is on")
    check(mods_enabled(MOD_B), "the second mod is on")
    check_equal(test_js_global_string(MOD_SCRIPT), "mod_b", "the script of the mods")
    check_log("[mods] conflict migration.js: akh_test_mod_b overrides akh_test_mod")

    toggle_mods(fixed_array(MOD, MOD_B))
    check(!mods_enabled(MOD), "the first mod is off")
    check(!mods_enabled(MOD_B), "the second mod is off")
    check_no_mod_content()
}
