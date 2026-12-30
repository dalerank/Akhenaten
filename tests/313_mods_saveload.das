require tests/mods

let SAVE = "313_mods.svx"

[export]
function run_test() {
    test_reload_city_session()
    toggle_mods(fixed_array(MOD))
    let saved = game_write_savegame(SAVE)
    toggle_mods(fixed_array(MOD))
    check(saved, "the city is saved")

    check(game_load_savegame(SAVE), "the city is loaded")
    check(!mods_enabled(MOD), "the load does not enable the mod")
    check_log("[mods] the save was made with mods: akh_test_mod; enabled now: none")

    check(test_mods_apply_saved(), "the mods of the save are applied")
    test_pump_frames(6)
    check(mods_enabled(MOD), "the mod of the save is on")
    check_log("[mods] switched to the save's mods (akh_test_mod), reloading {SAVE}")
    check_log("[mods] the save's mods match the enabled ones: akh_test_mod")
    check_equal(mission_title(MOD_MISSION), "mod title", "the mission of the mod")

    toggle_mods(fixed_array(MOD))
    check(!mods_enabled(MOD), "the mod is off")
    game_delete_savegame(SAVE)
}
