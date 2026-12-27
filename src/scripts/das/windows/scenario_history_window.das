module scenario_history_window

require scenario_info_window
require scenario_selection_window

let PERIODS = 9
let PERIOD_BUTTONS = fixed_array(int2(210, 445), int2(210, 475), int2(362, 415), int2(362, 445), int2(362, 475),
    int2(210, 530), int2(210, 560), int2(362, 530), int2(362, 560))

[window(kind=window, name=window_scenario_selection_campaign)]
struct ScenarioHistoryWindow : ScenarioInfoWindow {
    selected : int
    hovered : int = -1

    function config(var ui : WindowParams) {
        ui {
            self.set_history_art(ui)

            ImageQueue campaign_hover_thumb {
                pos = self.scaled(int2(270, 200))
                size = self.scaled(int2(181, 140))
                fit = true
                upscale = true
                pack = Pack.unloaded
                id = 28
            }

            ui.add("tab_individual", self.menu_button(int2(210, 370), 24, 38))
            ui.add("tab_campaigns", self.menu_button(int2(362, 370), 24, 39))
            ui.add("hdr_pharaoh", self.caption(int2(210, 420), 41))
            ui.add("hdr_cleopatra", self.caption(int2(210, 515), 42))

            for (pos, period in PERIOD_BUTTONS, 0..PERIODS) {
                var period_button = self.menu_button(pos, 25, period * 4)
                period_button.param1 = period
                period_button.onclick_event = "select_period"
                period_button.onhover_event = "hover_period"
                period_button.onunhover_event = "unhover_period"
                ui.add("camp_{period}", period_button)
            }

            ui.add("campaign_hover_subtitle", self.panel_header(208, 22, Font.large_black_on_dark))
            ui.add("campaign_hover_body", self.panel_block(250, 200))

            ImageButton btn_exit {
                pos = self.slot(int2(215, 590), int2(31, 20))
                size = (31, 20)
                pack = Pack.general
                id = 90
                offset = 8
                onclick_event = "exit"
            }

            ui.add("lbl_exit", self.icon_label(int2(215, 590), int2(31, 20), int2(35, 592), loc(MAP_TEXTS, 217)))

            Button btn_exit_hit {
                pos = self.scaled(int2(215, 585))
                size = self.scaled(int2(110, 30))
                hbody = false
                border = 0
                onclick_event = "exit"
            }

            ui.add("lbl_play", self.icon_label(int2(780, 585), int2(27), int2(-45, 590), loc(PERIOD_TEXTS, 37)))

            ImageButton btn_play {
                pos = self.slot(int2(780, 585), int2(27))
                size = int2(27)
                pack = Pack.general
                id = 193
                offset = 4
            }
        }
    }

    function menu_button(pos : int2; height, text_id : int) : LargeButton {
        return LargeButton(pos = self.slot(pos, int2(0, height)), size = self.button_size(144, height),
            text = loc(PERIOD_TEXTS, text_id), font = Font.normal_black_on_light)
    }

    function caption(pos : int2; text_id : int) : Text {
        return Text(pos = self.slot(pos, int2(0, 18)), size = int2(self.scaled_px(144), 18),
            text = loc(PERIOD_TEXTS, text_id), font = Font.normal_black_on_light)
    }

    function icon_label(icon_pos, icon_size, label_pos : int2; text : string) : Text {
        let x = self.slot(icon_pos, icon_size).x + label_pos.x
        return Text(pos = int2(x, self.centered(label_pos.y, 16)), text = text, font = Font.normal_black_on_light)
    }

    function init() {
        selected = 0
        hovered = -1
        w.tab_campaigns.selected = true
        self.show_period()
    }

    function show_period() {
        for (period in 0..PERIODS) {
            var button & = unsafe(w.element("camp_{period}"))
            button.darkened = period_unlocked(period) ? 0 : 1
            button.selected = period == selected
        }
        w.btn_play.darkened = period_unlocked(selected) ? 0 : 1

        let shown = hovered >= 0 ? hovered : selected
        w.campaign_hover_thumb.image = image_id(Pack.unloaded, 28, shown)
        w.campaign_hover_subtitle.text = loc(PERIOD_TEXTS, shown * 4)
        w.campaign_hover_body.text = loc(PERIOD_TEXTS, shown * 4 + (period_unlocked(shown) ? 2 : 3))
    }

    function on_select_period(param1 : int) {
        selected = param1
        self.show_period()
    }

    function on_hover_period(param1 : int) {
        hovered = param1
        self.show_period()
    }

    function on_unhover_period() {
        hovered = -1
        self.show_period()
    }

    function on_tab_individual() {
        open_window("window_scenario_selection", ALL_PERIODS)
    }

    function on_btn_play() {
        if (period_unlocked(selected)) {
            open_window("window_scenario_selection", selected)
        } else {
            ui_dialog_show_ok(loc(PERIOD_TEXTS, selected * 4 + 3), loc(PERIOD_TEXTS, selected * 4))
        }
    }

    function on_exit() {
        window_go_back()
    }
}

function period_unlocked(period : int) : bool {
    return (period == 0 || game_feature("gameopt_unlock_all_campaigns") || period_beaten(period)
        || period_beaten(period - 1))
}

function period_beaten(period : int) : bool {
    for (id in period_missions(period)) {
        if (game_mission_scenario_beaten(id) != 0) {
            return true
        }
    }
    return false
}
