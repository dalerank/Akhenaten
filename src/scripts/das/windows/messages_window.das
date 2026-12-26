module messages_window

require modal_window

let CATEGORY_URGENT = 1
let CATEGORY_IMPERIAL = 4

[window(kind=modal_window)]
struct MessageListWindow : ModalWindow {
    function config(var p : WindowParams) {
        self.place(p, int2(30, 22))
        p.allow_rmb_goback = false
        p.help_id = "message_game_control_messages"
        p.add("background", OuterPanel(size = int2(30, 22)))
        p.add("title", Header(pos = int2(10, 10), size = int2(px(30), 20), text = loc(63, 0), align = "center"))
        p.add("date_header", Text(pos = int2(66, 52), text = loc(63, 2), font = Font.normal_black_on_light))
        p.add("subject_header", Text(pos = int2(214, 52), text = loc(63, 3), font = Font.normal_black_on_light))
        p.add("messages_list", ScrollableList(pos = int2(16, 70), size = int2(26, 13), view_items = 10,
            buttons_size_y = 20, buttons_margin_y = 4, text_padding_y = 2, draw_scrollbar_always = true,
            onrender_item = "draw_message", onclick_event = "open_message", onrclick_event = "delete_message"))
        p.add("help_text", Text(pos = int2(56, 281), size = int2(366, -1), text = loc(63, 4), multiline = true,
            font = Font.normal_black_on_light, wrap = 366))
        p.add("empty_text", Text(pos = int2(32, 150), size = int2(368, -1), text = loc(63, 1), enabled = false,
            font = Font.normal_black_on_dark, multiline = true, wrap = 368))
        p.add("btnhelp", HelpButton(tooltip = "#message_game_control_messages"))
        p.add("btnclose", CloseButton(tooltip = "#exit_this_panel"))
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
