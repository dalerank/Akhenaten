module exit_flow

require engine_natives
require game/script_events

let IRONWILL_CHECKPOINT = "ironwill.svx"

function ironwill() : bool {
    return game_feature("gameopt_ironwill")
}

function save_checkpoint(moment : string) : bool {
    if (game_write_savegame(IRONWILL_CHECKPOINT)) {
        return true
    }
    to_log(LOG_WARNING, "Ironwill checkpoint failed on {moment}\n")
    city_show_warning("#ironwill_save_failed")
    return false
}

function confirm_exit_to_main_menu() {
    ask_yesno("#popup_dialog_quit", "leave_city")
}

[script_call]
function leave_city() {
    top_menu_clear()
    if (ironwill() && !save_checkpoint("exit to menu")) {
        ui_window_city_show()
        return
    }
    emit(event_show_main_menu(play_intro = true))
}

[script_call]
function leave_editor() {
    game_exit_editor()
}

[script_call]
function leave_game() {
    emit(event_request_exit(value = 1))
}

[script_call]
function leave_ironwill_game() {
    if (save_checkpoint("app quit")) {
        leave_game()
    }
}

[on_event]
function on_exit_to_menu(ev : event_exit_to_menu_requested) {
    video_stop()
    if (engine_natives::editor_is_active()) {
        ask_yesno("#popup_dialog_quit", "leave_editor")
    } else {
        confirm_exit_to_main_menu()
    }
}

[on_event]
function on_app_close(ev : event_app_close_requested) {
    if (!game_feature("gameui_prompt_save_on_exit")) {
        leave_game()
    } elif (!game_session_active()) {
        ask_yesno("#popup_dialog_quit", "leave_game")
    } elif (ironwill()) {
        ask_yesno("#popup_dialog_quit", "leave_ironwill_game")
    } else {
        ask_yesno("#popup_dialog_quit_without_saving", "leave_game")
    }
}
