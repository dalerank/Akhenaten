module popup_messages_window

require modal_window

let CATEGORIES = 12
let MESSAGES_OPTION = "gameopt_popup_messages"

[window(kind=modal_window)]
struct PopupMessagesWindow : ModalWindow {
    pending : int

    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(24, 22))

            OuterPanel background { size = (24, 22) }

            Header title {
                pos = (0, 12)
                size = (px(24), 20)
                text = loc(310, 0)
                align = "center"
            }

            Text subtitle {
                pos = (16, 40)
                size = (px(22), 20)
                text = loc(310, 1)
                font = Font.normal_black_on_light
                align = "center"
            }

            for (i in range(CATEGORIES)) {
                Button "cat_{i}" {
                    pos = (48, 70 + 22 * i)
                    size = (288, 22)
                    text = loc(310, 2 + i)
                    hbody = false
                    border = 0
                    param1 = i
                    onclick_event = "toggle"
                }
            }

            Button btnok {
                margin = Margin(left = px(24) / 2 - 60, bottom = -36)
                size = (100, 25)
                text = loc(310, 14)
            }

            Button btncancel {
                margin = Margin(left = px(24) / 2 + 20, bottom = -36)
                size = (100, 25)
                text = loc(310, 15)
            }
        }
    }

    function init() {
        pending = int(game_option(MESSAGES_OPTION))
    }

    function draw_background() {
        for (i in range(CATEGORIES)) {
            let shown = (pending & (1 << i)) != 0
            w.element("cat_{i}").font = shown ? Font.normal_yellow : Font.normal_black_on_light
        }
    }

    function on_toggle(param1 : int) {
        pending ^= 1 << param1
    }

    function on_btnok() {
        set_game_option(MESSAGES_OPTION, float(pending))
        window_go_back()
    }

    function on_btncancel() {
        window_go_back()
    }
}
