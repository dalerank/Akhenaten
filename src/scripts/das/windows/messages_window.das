module messages_window

require modal_window

let CATEGORY_URGENT = 1
let CATEGORY_IMPERIAL = 4

[window(kind=modal_window)]
struct MessageListWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(30, 22))
            allow_rmb_goback = false
            help_id = "message_game_control_messages"

            OuterPanel background { size = (30, 22) }

            Header title {
                pos = (10, 10)
                size = (px(30), 20)
                text = loc(63, 0)
                align = "center"
            }

            Text date_header {
                pos = (66, 52)
                text = loc(63, 2)
                font = Font.normal_black_on_light
            }

            Text subject_header {
                pos = (214, 52)
                text = loc(63, 3)
                font = Font.normal_black_on_light
            }

            ScrollableList messages_list {
                pos = (16, 70)
                size = (26, 13)
                view_items = 10
                buttons_size_y = 20
                buttons_margin_y = 4
                text_padding_y = 2
                draw_scrollbar_always = true
                onrender_item = "draw_message"
                onclick_event = "open_message"
                onrclick_event = "delete_message"
            }

            Text help_text {
                pos = (56, 281)
                size = (366, -1)
                text = loc(63, 4)
                multiline = true
                font = Font.normal_black_on_light
                wrap = 366
            }

            Text empty_text {
                pos = (32, 150)
                size = (368, -1)
                text = loc(63, 1)
                enabled = false
                font = Font.normal_black_on_dark
                multiline = true
                wrap = 368
            }

            HelpButton btnhelp { tooltip = "#message_game_control_messages" }
            CloseButton btnclose { tooltip = "#exit_this_panel" }
        }
    }

    function init() {
        self.refresh_rows()
    }

    function refresh_rows() {
        city_message_sort_and_compact()
        let messages = city_message_count()
        w.messages_list.clear_items()
        for (i in range(messages)) {
            w.messages_list.add_item("", i)
        }
        w.date_header.enabled = messages > 0
        w.subject_header.enabled = messages > 0
        w.help_text.enabled = messages > 0
        w.empty_text.enabled = messages == 0
    }

    function icon(index : int) : int {
        let category = city_message_lang_category(index)
        let shift = category == CATEGORY_URGENT ? 2 : category == CATEGORY_IMPERIAL ? 4 : 0
        return image_id(Pack.general, 90, (city_message_is_read(index) ? 15 : 14) + shift)
    }

    function subject(index : int) : string {
        if (city_message_eventmsg_body_id(index) != -1) {
            return scenario_event_msg_text(city_message_eventmsg_title_id(index), 0)
        }
        return lang_message_title_text(city_message_mm_text_id(index))
    }

    function draw_message(user_data, x, y, flags : int) {
        let at = int2(x, y)
        let font = int(flags != 0 ? Font.normal_yellow : Font.normal_white_on_dark)
        ui_draw_image(self.icon(user_data), at)
        ui_draw_label(month_text(city_message_month(user_data)), at + int2(42, 0), font)
        ui_label_year(city_message_year(user_data), at + int2(76, 0), font)
        ui_draw_label(self.subject(user_data), at + int2(190, 0), font)
    }

    function on_open_message(user_data : int) {
        select_city_message(user_data)
        if (user_data >= city_message_count()) {
            return
        }
        city_message_mark_read(user_data)
        ui_window_message_dialog_show_city_message(lang_get_message_id(city_message_mm_text_id(user_data)), user_data,
            city_message_year(user_data), city_message_month(user_data), city_message_param1(user_data),
            city_message_param2(user_data), 0)
    }

    function on_delete_message(user_data : int) {
        if (user_data >= 0 && user_data < city_message_count()) {
            select_city_message(user_data)
            city_message_delete(user_data)
        }
        self.refresh_rows()
    }

    function on_help() {
        ui_window_message_dialog_show("message_dialog_messages")
    }
}
