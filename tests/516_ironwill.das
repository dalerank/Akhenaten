require tests/integral_test

let IRONWILL = "gameopt_ironwill"

function check_dialogs(open : bool; when : string) {
    ui_window_city_show()
    test_pump_frames(2)
    emit(event_save_city(value = 0))
    test_pump_frames(2)
    check_equal(ui_window_is("file_dialog_save"), open, "the dialog to save {when}")
    ui_window_city_show()
    test_pump_frames(2)
    emit(event_load_city(value = 0))
    test_pump_frames(2)
    check_equal(ui_window_is("file_dialog_load"), open, "the dialog to load {when}")
    ui_window_city_show()
}

[export]
function run_test() {
    test_reload_city_session()
    set_feature(IRONWILL, false)
    check_dialogs(true, "without Ironwill")
    set_feature(IRONWILL, true)
    check_dialogs(false, "with Ironwill")

    for (name in fixed_array("ironwill.svx", "ironwill.sav", "autosave_replay.svx")) {
        check(test_ironwill_exempt(name), "{name} is written")
    }
    for (name in fixed_array("quicksave.svx", "autosave_month.svx", "mysave.svx")) {
        check(!test_ironwill_exempt(name), "{name} is not written")
        check(!game_write_savegame(name), "{name} is refused")
    }

    let checkpoint = "Save/{city_player_name()}/ironwill.svx"
    game_delete_savegame("ironwill.svx")
    check(!game_file_exists(checkpoint), "no checkpoint in the city")
    leave_city()
    check(game_file_exists(checkpoint), "the checkpoint {checkpoint} is written")
    game_delete_savegame("ironwill.svx")
}
