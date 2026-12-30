module message_dialogs

require window_base

let TEXT_MARGIN = TextMargin(left = 10, right = 20)
let GOD_IMAGE_OFFSETS = fixed_array(23, 22, 21, 20, 19)

struct MessageDialog : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(30, 20))
            let small = Font.normal_black_on_light

            TextCenter title {
                pos = (0, 14)
                size = (px(30), 20)
                font = Font.large_black_on_light
            }

            TextCenter subtitle {
                pos = (0, 34)
                size = (px(30), 20)
                font = small
            }

            self.add_content(ui, int2(16, 54), int2(28, 14), int2(16, 54), int2(px(28), px(14)), TEXT_MARGIN)

            ImageButton button_back {
                margin = Margin(left = 16, bottom = -36)
                size = (31, 20)
                pack = Pack.general
                id = 90
                offset = 8
                enabled = false
            }

            Text back_text {
                margin = Margin(left = 52, bottom = -31)
                size = (-1, 20)
                text = loc(12, 0)
                font = small
                enabled = false
            }

            HelpButton button_help {}
            CloseButton button_close {}

            ImageButton button_advisor {
                size = (27, 27)
                pack = Pack.general
                id = 106
                enabled = false
            }

            Dummy video_area {
                pos = (8, 8)
                size = (466, 239)
                enabled = false
            }

            TextCenter bottom_title {
                pos = (8, 414)
                size = (464, 20)
                font = small
                enabled = false
            }

            InnerPanel bottom_content {
                pos = (8, 245)
                size = (29, 10)
                enabled = false
            }

            Text bottom_text {
                pos = (16, 253)
                size = (448, 148)
                font = Font.normal_white_on_dark
                rich = true
                clip_area = true
                enabled = false
            }
        }
    }

    function place(var ui : WindowParams; blocks : int2) {
        ui {
            pos = (sw(-px(blocks.x)) / 2, sh(-px(blocks.y)) / 2)

            OuterPanel background { size = blocks }
        }
    }

    function add_content(var ui : WindowParams; pos, blocks, text_pos, text_size : int2;
        margin : TextMargin = TextMargin()) {
        ui {
            InnerPanel content_panel {
                pos = pos
                size = blocks
            }

            Text content_text {
                pos = text_pos
                size = text_size
                font = Font.normal_white_on_dark
                rich = true
                clip_area = true
                text_margin = margin
            }
        }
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
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            self.add_content(ui, int2(16, 48), int2(28, 13), int2(24, 54), int2(px(28), px(34)))

            ImageButton button_go_to_problem {
                margin = Margin(bottom = -60, centerx = -87)
                size = (27, 27)
                pack = Pack.general
                id = 136
                offset = 52
            }

            Text button_go_to_problem_text {
                margin = Margin(bottom = -40, centerx = -40)
                size = (-1, 20)
                text = "#goto_site_of_event"
                font = Font.normal_black_on_light
            }
        }
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowImperial : MessageDialog {
    function config(var ui : WindowParams) {
        super.config(ui)
        self.add_content(ui, int2(16, 48), int2(28, 14), int2(24, 54), int2(px(28), px(14)))
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowInvasion : MessageDialog {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)

            ImageButton button_go_to_problem {
                size = (27, 27)
                pack = Pack.general
                id = 136
                enabled = false
            }
        }
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowGod : MessageDialog {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            self.place(ui, int2(30, 28))

            TextCenter title {
                pos = (8, 414)
                size = (464, 20)
                font = Font.normal_black_on_light
            }

            Dummy god_image_area {
                pos = (8, 8)
                size = (466, 239)
            }

            self.add_content(ui, int2(8, 245), int2(29, 10), int2(16, 253), int2(448, 148))
        }
    }

    function god_image(god : int) : int {
        return image_id(Pack.unloaded, 16, GOD_IMAGE_OFFSETS[god])
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowGift : MessageDialog {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            self.add_content(ui, int2(16, 54), int2(28, 13), int2(16, 54), int2(px(28), px(13)), TEXT_MARGIN)

            for (reply, i in fixed_array("refuse", "later", "accept"), count()) {
                Button "button_{reply}" {
                    pos = (38 + 134 * i, 274)
                    size = (130, 25)
                    text = "#gift_{reply}"
                    enabled = false
                }
            }
        }
    }
}

[window(kind=message_dialog_window)]
struct MessageDialogWindowTroopRequest : MessageDialog {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            self.place(ui, int2(30, 32))

            OuterPanel background { size = (30, 30) }

            Image image {
                margin = Margin(left = 0, top = 16)
                size = (px(30), px(16))
                centering = int2(0)
            }

            InnerPanel content_panel {
                margin = Margin(left = 8, bottom = -px(14))
                size = (29, 11)
            }

            Text content_text {
                margin = Margin(left = 16, bottom = -px(13))
                size = (px(28), px(12))
                font = Font.normal_white_on_dark
                rich = true
                clip_area = true
            }

            TextCenter title {
                margin = Margin(bottom = -36)
                size = (px(30), 20)
                text = "#message_dialog_distant_battle"
                font = Font.normal_black_on_light
            }
        }
    }
}
