module message_dialogs

require window_base

let TEXT_MARGIN = TextMargin(left = 10, right = 20)
let GOD_IMAGE_OFFSETS = fixed_array(23, 22, 21, 20, 19)

struct MessageDialog : WindowBase {
    function config(var p : WindowParams) {
        self.place(p, int2(30, 20))
        let small = Font.normal_black_on_light
        p.add("title", TextCenter(pos = int2(0, 14), size = int2(px(30), 20), font = Font.large_black_on_light))
        p.add("subtitle", TextCenter(pos = int2(0, 34), size = int2(px(30), 20), font = small))

        self.add_content(p, int2(16, 54), int2(28, 14), int2(16, 54), int2(px(28), px(14)), TEXT_MARGIN)

        p.add("button_back", ImageButton(margin = Margin(left = 16, bottom = -36), size = int2(31, 20),
            pack = Pack.general, id = 90, offset = 8, enabled = false))
        p.add("back_text", Text(margin = Margin(left = 52, bottom = -31), size = int2(-1, 20), text = loc(12, 0),
            font = small, enabled = false))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())

        p.add("button_advisor", ImageButton(size = int2(27, 27), pack = Pack.general, id = 106, enabled = false))

        p.add("video_area", Dummy(pos = int2(8, 8), size = int2(466, 239), enabled = false))
        p.add("bottom_title", TextCenter(pos = int2(8, 414), size = int2(464, 20), font = small, enabled = false))
        p.add("bottom_content", InnerPanel(pos = int2(8, 245), size = int2(29, 10), enabled = false))
        p.add("bottom_text", Text(pos = int2(16, 253), size = int2(448, 148), font = Font.normal_white_on_dark,
            rich = true, clip_area = true, enabled = false))
    }

    function place(var p : WindowParams; blocks : int2) {
        p.pos = int2(sw(-px(blocks.x)) / 2, sh(-px(blocks.y)) / 2)
        p.add("background", OuterPanel(size = blocks))
    }

    function add_content(var p : WindowParams; pos, blocks, text_pos, text_size : int2;
        margin : TextMargin = TextMargin()) {
        p.add("content_panel", InnerPanel(pos = pos, size = blocks))
        p.add("content_text", Text(pos = text_pos, size = text_size, font = Font.normal_white_on_dark, rich = true,
            clip_area = true, text_margin = margin))
    }

    function on_help() {
        window_message_dialog_help()
    }

    function on_go_back() {
        window_go_back()
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowGeneral : MessageDialog {
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowEmigration : MessageDialog {
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowTutorial : MessageDialog {
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowTradeChange : MessageDialog {
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowPriceChange : MessageDialog {
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowImage : MessageDialog {
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowDisaster : MessageDialog {
    function config(var p : WindowParams) {
        super.config(p)
        self.add_content(p, int2(16, 48), int2(28, 13), int2(24, 54), int2(px(28), px(34)))
        p.add("button_go_to_problem", ImageButton(margin = Margin(bottom = -60, centerx = -87), size = int2(27, 27),
            pack = Pack.general, id = 136, offset = 52))
        p.add("button_go_to_problem_text", Text(margin = Margin(bottom = -40, centerx = -40), size = int2(-1, 20),
            text = "#goto_site_of_event", font = Font.normal_black_on_light))
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowImperial : MessageDialog {
    function config(var p : WindowParams) {
        super.config(p)
        self.add_content(p, int2(16, 48), int2(28, 14), int2(24, 54), int2(px(28), px(14)))
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowInvasion : MessageDialog {
    function config(var p : WindowParams) {
        super.config(p)
        p.add("button_go_to_problem", ImageButton(size = int2(27, 27), pack = Pack.general, id = 136,
            enabled = false))
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowGod : MessageDialog {
    function config(var p : WindowParams) {
        super.config(p)
        self.place(p, int2(30, 28))
        p.add("title", TextCenter(pos = int2(8, 414), size = int2(464, 20), font = Font.normal_black_on_light))
        p.add("god_image_area", Dummy(pos = int2(8, 8), size = int2(466, 239)))
        self.add_content(p, int2(8, 245), int2(29, 10), int2(16, 253), int2(448, 148))
    }

    function god_image(god : int) : int {
        return image_id(Pack.unloaded, 16, GOD_IMAGE_OFFSETS[god])
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowGift : MessageDialog {
    function config(var p : WindowParams) {
        super.config(p)
        self.add_content(p, int2(16, 54), int2(28, 13), int2(16, 54), int2(px(28), px(13)), TEXT_MARGIN)
        for (reply, i in fixed_array("refuse", "later", "accept"), count()) {
            p.add("button_{reply}", Button(pos = int2(38 + 134 * i, 274), size = int2(130, 25),
                text = "#gift_{reply}", enabled = false))
        }
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowTroopRequest : MessageDialog {
    function config(var p : WindowParams) {
        super.config(p)
        self.place(p, int2(30, 32))
        p.add("background", OuterPanel(size = int2(30, 30)))
        p.add("image", Image(margin = Margin(left = 0, top = 16), size = int2(px(30), px(16)), centering = int2(0)))
        p.add("content_panel", InnerPanel(margin = Margin(left = 8, bottom = -px(14)), size = int2(29, 11)))
        p.add("content_text", Text(margin = Margin(left = 16, bottom = -px(13)), size = int2(px(28), px(12)),
            font = Font.normal_white_on_dark, rich = true, clip_area = true))
        p.add("title", TextCenter(margin = Margin(bottom = -36), size = int2(px(30), 20),
            text = "#message_dialog_distant_battle", font = Font.normal_black_on_light))
    }
}
