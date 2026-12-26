module difficulty_options_window

require modal_window

let GODS_OPTION = "gameopt_gods_enabled"
let DIFFICULTY_NAMES = fixed_array("very_easy", "easy", "normal", "hard", "very_hard")

[window(kind=modal_window)]
struct DifficultyOptionsWindow : ModalWindow {
    function config(var p : WindowParams) {
        self.add_frame(p, int2(24, 12), "#difficulty_settings")
        p.add("arrow_diff_down", ArrowDown(pos = int2(240, 54), onclick_event = "easier"))
        p.add("arrow_diff_up", ArrowUp(pos = int2(264, 54), onclick_event = "harder"))
        p.add("difficulty_value", Text(pos = int2(22, 62), size = int2(244, 20), font = Font.normal_black_on_light,
            align = "center"))
        p.add("btn_gods", Button(pos = int2(238, 102), size = int2(50, 22), font = Font.normal_black_on_dark,
            onclick_event = "toggle_gods"))
        p.add("gods_value", Text(pos = int2(22, 110), size = int2(244, 20), text = "#difficulty_row_gods",
            font = Font.normal_black_on_light, align = "center"))
        p.add("footer", Text(pos = int2(0, 156), size = int2(px(24), 20), text = "#difficulty_right_click_to_continue",
            font = Font.normal_black_on_light, align = "center"))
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
