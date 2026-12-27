module invasion_quick_battle_window

require window_base
require strings

[window(kind=modal_window)]
struct InvasionQuickBattleWindow : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(30)) / 2, sh(-px(14)) / 2)
            allow_rmb_goback = true
            draw_underlying = true

            Background background_image {
                pack = Pack.unloaded
                id = 11
            }

            OuterPanel background { size = (30, 14) }

            TextCenter title {
                pos = (16, 16)
                size = (px(30) - 32, 20)
                text = "#invasion_quick_battle_title"
                font = Font.large_black_on_light
            }

            self.add_line(ui, "strength_label", 56, "strength_text")
            self.add_line(ui, "days_label", 80, "days_text")

            Text hint_label {
                pos = (32, 108)
                size = (px(30) - 64, 40)
                text = "#invasion_quick_battle_hint"
                font = Font.normal_black_on_light
            }

            self.add_line(ui, "bribe_label", 148, "bribe_text")
            self.add_button(ui, "btn_resolve", 40, 140, "#invasion_quick_battle_resolve")
            self.add_button(ui, "btn_bribe", 190, 140, "#invasion_bribe_button")
            self.add_button(ui, "btn_wait", 340, 120, "#invasion_quick_battle_wait")
        }
    }

    function add_line(var ui : WindowParams; name : string; y : int; textfn : string) {
        ui {
            Label "{name}" {
                pos = (32, y)
                font = Font.normal_black_on_light
                textfn = textfn
            }
        }
    }

    function add_button(var ui : WindowParams; name : string; x, width : int; text : string) {
        ui {
            Button "{name}" {
                pos = (x, 180)
                size = (width, 24)
                text = text
                font = Font.normal_black_on_light
            }
        }
    }

    function init() {
        w.btn_bribe.enabled = invasion_bribe_feature_on() != 0
    }

    function may_bribe() : bool {
        return invasion_bribe_feature_on() != 0 && invasion_bribe_allowed(0) == 1
    }

    function strength_text() : string {
        return (loc("#invasion_quick_battle_strength")
            .replace("\{player\}", "{invasion_auto_resolve_player_strength()}")
            .replace("\{enemy\}", "{invasion_auto_resolve_enemy_strength()}"))
    }

    function days_text() : string {
        let days = invasion_auto_resolve_head_days_left()
        if (days < 0) {
            return loc("#invasion_quick_battle_none")
        }
        let when = loc("#invasion_quick_battle_days").replace("\{days\}", "{days}")
        let wave = (loc("#invasion_quick_battle_head")
            .replace("\{id\}", "{invasion_auto_resolve_head_invasion_id()}")
            .replace("\{i\}", "1")
            .replace("\{n\}", "{invasion_auto_resolve_pending_count()}"))
        return "{when}  {wave}"
    }

    function bribe_text() : string {
        if (!self.may_bribe()) {
            return ""
        }
        return (loc("#invasion_bribe_cost_line")
            .replace("\{cost\}", "{invasion_bribe_cost(0)}")
            .replace("\{treasury\}", "{city_finance_treasury()}"))
    }

    function leave_when_done() {
        if (invasion_auto_resolve_pending_count() == 0) {
            ui_window_city_show()
        }
    }

    function on_btn_resolve() {
        invasion_auto_resolve_try_now()
        self.leave_when_done()
    }

    function on_btn_bribe() {
        if (!self.may_bribe()) {
            return
        }
        let cost = invasion_bribe_cost(0)
        if (cost > 0 && city_finance_treasury() >= cost && invasion_bribe_try(0) == 1) {
            self.leave_when_done()
        }
    }

    function on_btn_wait() {
        ui_window_city_show()
    }
}
