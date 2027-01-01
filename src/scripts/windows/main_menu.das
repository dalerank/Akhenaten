module main_menu

require window_base
require file_dialogs
require popup_dialogs
require private_natives
require scenario_selection_window

struct MenuEntry {
    name : string
    text : string
}

let WIDEST_LABEL_MARGIN = 24
let BUTTON_HEIGHT = 25
let UPDATE_ELEMENTS = fixed_array("update_panel", "update_game", "update_later", "new_version", "update_status",
    "recent_commits")

function menu_entries() : array<MenuEntry> {
    return <- [
        MenuEntry(name = "continue_game", text = loc(13, 5)),
        MenuEntry(name = "select_player", text = loc(30, 0)),
        MenuEntry(name = "free_play", text = "#main_menu_free_play"),
        MenuEntry(name = "show_records", text = loc(30, 5)),
        MenuEntry(name = "show_config", text = loc(2, 0)),
        MenuEntry(name = "show_mods", text = "#main_menu_mods"),
        MenuEntry(name = "show_editor", text = "#main_menu_editor"),
        MenuEntry(name = "quit_game", text = loc(30, 4))
    ]
}

[window(kind=window)]
struct WindowMainMenu : WindowBase {
    update_dismissed : bool
    commits_requested : bool

    function config(var ui : WindowParams) {
        ui {
            stack_root = true
            let font = Font.menu_black_on_light

            Background background { path = "pharaoh_unloaded/title_00001" }

            var entries <- menu_entries()
            let width = self.button_width(entries)

            for (entry, i in entries, count()) {
                let pos = int2(sw(-width) / 2, sh(0) / 2 - 100 + 40 * i)

                LargeButton "{entry.name}" {
                    pos = pos
                    size = (width, BUTTON_HEIGHT)
                    text = entry.text
                    font = font
                }
            }

            let icon = int2(48, 48)

            ImageButton discord {
                pos = (sw(-100), sh(-50))
                size = icon
                icon_texture = "!discord"
                scale = 0.75
            }

            ImageButton patreon {
                pos = (sw(-50), sh(-50))
                size = icon
                icon_texture = ":patreon_48.png"
                scale = 0.75
            }

            ImageButton engine_switch {
                pos = (sw(-50), 10)
                size = icon
                icon_texture = ":tutankhamun_48.png"
                scale = 0.75
                enabled = engine_switch_available()
                dimmed = !engine_switch_found()
            }

            Text version_number {
                pos = (18, sh(-30))
                text = game_version()
                font = Font.small_plain
                color_mask = 0xffb3b3b3
            }

            let small = Font.small_plain

            OuterPanel update_panel {
                size = (20, 27)
                enabled = false
            }

            default_parent = "update_panel"

            LargeButton update_game {
                pos = (32, 16)
                size = (256, BUTTON_HEIGHT)
                text = "#main_menu_update_now"
                font = font
                enabled = false
            }

            LargeButton update_later {
                pos = (32, 48)
                size = (256, BUTTON_HEIGHT)
                text = "#main_menu_update_later"
                font = font
                enabled = false
            }

            Text new_version {
                pos = (18, 84)
                text = game_version()
                font = small
                enabled = false
            }

            Text update_status {
                pos = (18, 104)
                size = (280, 20)
                font = small
                enabled = false
            }

            Text recent_commits {
                pos = (18, 124)
                size = (280, 280)
                wrap = px(17)
                rich = true
                text = "#main_menu_loading_commits"
                font = small
                enabled = false
                clip_area = true
            }

            default_parent = ""
        }
    }

    function button_width(entries : array<MenuEntry>) : int {
        if (game_language_current() == "en") {
            return 256
        }
        var widest = 0
        for (entry in entries) {
            widest = max(widest, ui_text_width(entry.text, int(Font.menu_black_on_light)))
        }
        return px((widest + WIDEST_LABEL_MARGIN) / 16 + 1)
    }

    function init() {
        log_marker("main_menu_shown")
        sound_city_stop()
        sound_city_init()
        w.continue_game.readonly = !self.can_continue()

        let updates_on = updater_state() != int(UpdaterState.off)
        if (!commits_requested && !game_is_integral_tests() && github_is_active() && updates_on) {
            commits_requested = true
            github_get_recent_commits_async("dalerank", "Akhenaten")
        }
        self.show_update(updater_state())
    }

    function last_save() : string {
        let path = game_option_text("gameopt_last_save_filename")
        return empty(path) || empty(game_option_text("gameopt_last_player")) ? "" : savegame_to_load(path)
    }

    function can_continue() : bool {
        let path = self.last_save()
        return !empty(path) && game_file_exists(path)
    }

    function on_continue_game() {
        let path = self.last_save()
        if (empty(path)) {
            return
        }
        set_game_option_text("gameopt_player_name", game_option_text("gameopt_last_player"))
        if (game_load_savegame(path)) {
            ui_window_city_show()
        }
    }

    function on_select_player() {
        window_show_by_id("window_player_selection")
    }

    function on_free_play() {
        open_window("window_scenario_selection", FREE_PLAY)
    }

    function on_show_records() {
        window_show_by_id("records_window")
    }

    function on_show_config() {
        window_show_by_id("window_features")
    }

    function on_show_mods() {
        window_show_by_id("mods_window")
    }

    function on_show_editor() {
        game_init_editor()
    }

    function on_quit_game() {
        w.ask_yesno("#popup_dialog_quit", "quit_confirmed")
    }

    function on_quit_confirmed() {
        emit(event_request_exit(value = 1))
    }

    function on_discord() {
        platform_open_url("https://discord.gg/HS4njmBvpb")
    }

    function on_patreon() {
        platform_open_url("https://www.patreon.com/imspinner")
    }

    function on_engine_switch() {
        engine_switch_show()
    }

    function on_update_game() {
        updater_apply()
    }

    function on_update_later() {
        update_dismissed = true
        for (name in UPDATE_ELEMENTS) {
            w.element(name).enabled = false
        }
    }

    function show_update(state : int) {
        let update = unsafe(reinterpret<UpdaterState>(state))
        let known = (update == UpdaterState.available || update == UpdaterState.downloading
            || update == UpdaterState.ready || update == UpdaterState.failed)
        if (update_dismissed || !known) {
            return
        }
        for (name in UPDATE_ELEMENTS) {
            w.element(name).enabled = true
        }
        let waiting = update == UpdaterState.downloading && updater_restart_pending()
        w.update_game.readonly = waiting
        w.update_game.text = (update == UpdaterState.ready ? "#main_menu_update_restart" :
            waiting ? "#main_menu_update_restart_when_ready" : "#main_menu_update_now")
        w.new_version.text = replace(loc("#main_menu_new_build_date"), "\{date\}", string(updater_remote_date()))

        let status = self.update_status(update)
        w.update_status.text = status
        w.update_status.enabled = !empty(status)
    }

    function update_status(update : UpdaterState) : string {
        if (update == UpdaterState.downloading) {
            return replace(loc("#main_menu_update_downloading"), "\{progress\}", string(updater_progress_text()))
        }
        return (update == UpdaterState.ready ? "#main_menu_update_ready" :
            update == UpdaterState.failed ? "#main_menu_update_failed" : "")
    }

    function on_event_show_main_menu(play_intro : bool) {
        if (play_intro) {
            play_intro_music()
        }
        game_set_mission_options_locked(false)
        window_show_by_id("window_main_menu")
    }

    function on_event_updater_state_changed(state : int) {
        self.show_update(state)
    }

    function on_event_github_recent_commits_loaded(commits : string) {
        w.recent_commits.text = commits
        w.recent_commits.enabled = w.update_panel.enabled
    }
}
