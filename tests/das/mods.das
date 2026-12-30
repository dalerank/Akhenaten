module mods shared public

require tests/integral_test public

let MOD = "akh_test_mod"
let MOD_B = "akh_test_mod_b"
let MOD_MISSION = 900

function toggle_mods(names) {
    for (name in names) {
        mods_toggle(name)
    }
    mods_remount()
    test_pump_frames(3)
}

function well_title() : string {
    var title : string
    with_info_window(create_building(BuildingType.well)) {
        title = test_info_ui_text("title")
    }
    return title
}

function check_mod_content(window_title : string) {
    check_equal(well_title(), window_title, "the window of the mod")
    check_equal(mission_title(MOD_MISSION), "mod title", "the mission of the mod")
}

function check_no_mod_content() {
    check_not_equal(well_title(), "", "the window of the game")
    check_not_equal(well_title(), "mod", "the window of the mod that is off")
    check_not_equal(well_title(), "mod_b", "the window of the second mod that is off")
    check_not_equal(mission_title(MOD_MISSION), "mod title", "the mission of the mod that is off")
}
