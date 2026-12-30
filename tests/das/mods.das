module mods shared public

require tests/integral_test public

let MOD = "akh_test_mod"
let MOD_B = "akh_test_mod_b"
let MOD_SCRIPT = "akh_test_mod_script"
let MOD_MISSION = 900

function toggle_mods(names) {
    for (name in names) {
        mods_toggle(name)
    }
    mods_remount()
    test_pump_frames(3)
}

function check_mod_content(script : string) {
    check_equal(test_js_global_string(MOD_SCRIPT), script, "the script of the mod")
    check_equal(mission_title(MOD_MISSION), "mod title", "the mission of the mod")
}

function check_no_mod_content() {
    check_equal(test_js_global_string(MOD_SCRIPT), "", "the script of the mod that is off")
    check_not_equal(mission_title(MOD_MISSION), "mod title", "the mission of the mod that is off")
}
