require tests/mods

[export]
function run_test() {
    test_ensure_city_session()
    toggle_mods(fixed_array(MOD_B))
    toggle_mods(fixed_array(MOD))
    check(mods_enabled(MOD), "the first mod is on")
    check(mods_enabled(MOD_B), "the second mod is on")
    check_equal(well_title(), "mod_b", "the window of the mods")
    check_log("[mods] conflict das/windows/akh_test_well.das: akh_test_mod_b overrides akh_test_mod")

    toggle_mods(fixed_array(MOD, MOD_B))
    check(!mods_enabled(MOD), "the first mod is off")
    check(!mods_enabled(MOD_B), "the second mod is off")
    check_no_mod_content()
}
