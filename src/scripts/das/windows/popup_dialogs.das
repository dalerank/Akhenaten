module popup_dialogs

require window_base

struct PopupDialog : WindowBase {
    function add_dialog(var p : WindowParams) {
        p.pos = int2(sw(-px(30)) / 2, sh(-px(10)) / 2)
        p.draw_underlying = true
        p.add("background", OuterPanel(size = int2(30, 10)))
        p.add("header", Text(pos = int2(0, 30), size = int2(px(30), 20), font = Font.large_black_on_light,
            align = "center"))
        p.add("text", Text(pos = int2(px(2), 60), size = int2(px(30), 120), font = Font.normal_black_on_light,
            align = "center", multiline = true, wrap = px(26)))
    }
}

[window(kind=popup_dialog)]
struct WindowPopupDialogYesno : PopupDialog {
    function config(var p : WindowParams) {
        self.add_dialog(p)
        p.add("btn_yes", OkButton(margin = Margin(centerx = -60, bottom = -60)))
        p.add("btn_no", CancelButton(margin = Margin(centerx = 20, bottom = -60)))
        p.add("label_tip", Text(margin = Margin(left = 20, bottom = -40), font = Font.normal_black_on_light,
            align = "center"))
    }
}

[window(kind=popup_dialog)]
struct WindowPopupDialogOk : PopupDialog {
    function config(var p : WindowParams) {
        self.add_dialog(p)
        p.add("btn_yes", OkButton(margin = Margin(centerx = -20, bottom = -60)))
        p.add("btn_no", Dummy(size = int2(1), enabled = false))
        p.add("btn_close", ImageButton(margin = Margin(right = -40, bottom = -40), size = int2(27, 27),
            pack = Pack.general, id = 134, offset = 4))
        p.add("label_tip", Text(margin = Margin(bottom = -40), align = "center", font = Font.normal_black_on_light))
    }
}
