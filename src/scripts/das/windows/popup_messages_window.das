module popup_messages_window

require modal_window

let CATEGORIES = 12
let MESSAGES_OPTION = "gameopt_popup_messages"

[window(kind=modal_window)]
struct PopupMessagesWindow : ModalWindow {
    pending : int

    function config(var p : WindowParams) {
        self.place(p, int2(24, 22))
        p.add("background", OuterPanel(size = int2(24, 22)))
        p.add("title", Header(pos = int2(0, 12), size = int2(px(24), 20), text = loc(310, 0), align = "center"))
        p.add("subtitle", Text(pos = int2(16, 40), size = int2(px(22), 20), text = loc(310, 1),
            font = Font.normal_black_on_light, align = "center"))
        for (i in range(CATEGORIES)) {
            p.add("cat_{i}", Button(pos = int2(48, 70 + 22 * i), size = int2(288, 22), text = loc(310, 2 + i),
                hbody = false, border = 0, param1 = i, onclick_event = "toggle"))
        }
        p.add("btnok", Button(margin = Margin(left = px(24) / 2 - 60, bottom = -36), size = int2(100, 25),
            text = loc(310, 14)))
        p.add("btncancel", Button(margin = Margin(left = px(24) / 2 + 20, bottom = -36), size = int2(100, 25),
            text = loc(310, 15)))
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
