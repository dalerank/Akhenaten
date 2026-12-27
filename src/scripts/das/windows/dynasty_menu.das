module dynasty_menu

require window_base
require file_dialogs
require strings

let BUTTONS = fixed_array("resume", "explore", "load", "custom", "back")
let BUTTON_TEXTS = fixed_array(0, 6, 2, 3, 4)
let BEGIN_FAMILY_HISTORY = 7

[window(kind=window, name=window_dinasty_menu)]
struct DynastyMenu : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(24)) / 2, sh(-px(21)) / 2)
            allow_rmb_goback = true

            Background background_image {
                pack = Pack.unloaded
                id = 31
            }

            OuterPanel background { size = (24, 19) }

            TextCenter title {
                pos = (0, 20)
                size = (px(24), 20)
                font = Font.large_black_on_light
            }

            for (name, text_id, i in BUTTONS, BUTTON_TEXTS, count()) {
                Button "btn{name}" {
                    margin = Margin(centerx = -135, top = 80 + 40 * i)
                    size = (270, 25)
                    text = loc(293, text_id)
                    onclick_event = name
                }
            }
        }
    }

    function init() {
        game_load_player_data(dynasty_name())
        game_set_mission_options_locked(false)
        w.title.text = replace(loc(293, 5), "[player_name]", dynasty_name())
        if (empty(self.save_to_resume())) {
            w.btnresume.text = loc(293, BEGIN_FAMILY_HISTORY)
        }
    }

    function save_to_resume() : string {
        let last = string(game_get_last_autosave())
        if (empty(last)) {
            return ""
        }
        let path = savegame_to_load(last)
        return game_file_exists(path) ? path : ""
    }

    function on_resume() {
        let path = self.save_to_resume()
        if (empty(path)) {
            forget_previous_mission()
            self.on_explore()
        } elif (game_load_savegame(path)) {
            ui_window_city_show()
        }
    }

    function on_explore() {
        window_show_by_id("window_scenario_selection_campaign")
    }

    function on_load() {
        window_show_by_id("file_dialog_load")
    }

    function on_custom() {
        window_show_by_id("window_scenario_selection_custom")
    }

    function on_back() {
        window_go_back()
    }
}
