module difficulty_options_window

require modal_window

let GODS_OPTION = "gameopt_gods_enabled"
let DIFFICULTY_NAMES = fixed_array("very_easy", "easy", "normal", "hard", "very_hard")

[window(kind=modal_window)]
struct DifficultyOptionsWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_frame(ui, int2(24, 12), "#difficulty_settings")

            ArrowDown arrow_diff_down {
                pos = (240, 54)
                onclick_event = "easier"
            }

            ArrowUp arrow_diff_up {
                pos = (264, 54)
                onclick_event = "harder"
            }

            Text difficulty_value {
                pos = (22, 62)
                size = (244, 20)
                font = Font.normal_black_on_light
                align = "center"
            }

            Button btn_gods {
                pos = (238, 102)
                size = (50, 22)
                font = Font.normal_black_on_dark
                onclick_event = "toggle_gods"
            }

            Text gods_value {
                pos = (22, 110)
                size = (244, 20)
                text = "#difficulty_row_gods"
                font = Font.normal_black_on_light
                align = "center"
            }

            Text footer {
                pos = (0, 156)
                size = (px(24), 20)
                text = "#difficulty_right_click_to_continue"
                font = Font.normal_black_on_light
                align = "center"
            }
        }
    }

    function init() {
        w.arrow_diff_down.readonly = game_mission_options_locked()
        w.arrow_diff_up.readonly = game_mission_options_locked()
    }

    function draw_background() {
        w.difficulty_value.text = "#difficulty_{DIFFICULTY_NAMES[game_difficulty()]}"
        w.btn_gods.text = game_feature(GODS_OPTION) ? "ON" : "OFF"
    }

    function on_easier() {
        if (!game_mission_options_locked()) {
            game_decrease_difficulty()
        }
    }

    function on_harder() {
        if (!game_mission_options_locked()) {
            game_increase_difficulty()
        }
    }

    function on_toggle_gods() {
        set_game_feature(GODS_OPTION, !game_feature(GODS_OPTION))
    }
}
