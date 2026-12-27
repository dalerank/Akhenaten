module popup_dialogs

require window_base

struct PopupDialog : WindowBase {
    function add_dialog(var ui : WindowParams) {
        ui {
            pos = (sw(-px(30)) / 2, sh(-px(10)) / 2)
            draw_underlying = true

            OuterPanel background { size = (30, 10) }

            Text header {
                pos = (0, 30)
                size = (px(30), 20)
                font = Font.large_black_on_light
                align = "center"
            }

            Text text {
                pos = (px(2), 60)
                size = (px(30), 120)
                font = Font.normal_black_on_light
                align = "center"
                multiline = true
                wrap = px(26)
            }
        }
    }
}

[window(kind=popup_dialog)]
struct WindowPopupDialogYesno : PopupDialog {
    function config(var ui : WindowParams) {
        ui {
            self.add_dialog(ui)

            OkButton btn_yes { margin = Margin(centerx = -60, bottom = -60) }
            CancelButton btn_no { margin = Margin(centerx = 20, bottom = -60) }

            Text label_tip {
                margin = Margin(left = 20, bottom = -40)
                font = Font.normal_black_on_light
                align = "center"
            }
        }
    }
}

[window(kind=popup_dialog)]
struct WindowPopupDialogOk : PopupDialog {
    function config(var ui : WindowParams) {
        ui {
            self.add_dialog(ui)

            OkButton btn_yes { margin = Margin(centerx = -20, bottom = -60) }

            Dummy btn_no {
                size = int2(1)
                enabled = false
            }

            ImageButton btn_close {
                margin = Margin(right = -40, bottom = -40)
                size = (27, 27)
                pack = Pack.general
                id = 134
                offset = 4
            }

            Text label_tip {
                margin = Margin(bottom = -40)
                align = "center"
                font = Font.normal_black_on_light
            }
        }
    }
}
