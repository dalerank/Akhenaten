module advisor_trade_window

require advisor_window

[window(kind=advisor_window)]
struct AdvisorTradeWindow : AdvisorWindow {
    function config(var p : WindowParams) {
        self.add_advisor(p, Advisor.trade, 4, "message_overseer_commerce")
        p.add("header_label", Label(pos = int2(60, 17), text = "#trade_overseer",
            font = Font.large_black_on_light))
        p.add("hint_label", Label(pos = int2(60, 40), text = "#trade_overseer_hint",
            font = Font.normal_black_on_dark))
        p.add("resources_list", ScrollableList(pos = int2(17, 60), size = int2(36, 21), view_items = 15,
            buttons_size_y = 22, buttons_margin_x = 0, buttons_margin_y = 10, text_padding_x = 0, text_padding_y = 5,
            draw_scrollbar_always = true, onrender_item = "on_row", onclick_event = "click_item"))
        p.add("goto_empire", Button(pos = int2(48, 396), size = int2(200, 24), text = "#trade_overseer_goto_empire",
            tooltip = "#trade_overseer_goto_empire_hint"))
        p.add("show_prices", Button(pos = int2(368, 396), size = int2(200, 24), text = "#trade_overseer_prices",
            tooltip = "#trade_overseer_prices_hint"))
        p.add("button_help", HelpButton())
    }

    function init() {
        super.init()
        w.resources_list.clear_items()
        for (good in available_goods()) {
            w.resources_list.add_item("", good)
        }
    }

    function on_goto_empire() {
        emit(event_show_window(id = "empire_window"))
    }

    function on_show_prices() {
        emit(event_show_window(id = "trade_prices_window"))
    }

    function on_click_item(user_data : int) {
        open_window("trade_resource_settings_window", user_data)
    }

    function draw_hover(row : ListRow) {
        ui_border(row.pos + int2(4, -4), row.size - int2(8, 4), COLOR_TOOLTIP_BORDER)
    }

    function draw_row(row : ListRow) {
        let good = row.value
        let mothballed = city_resource_is_mothballed(good)
        let font = mothballed ? Font.normal_yellow : Font.normal_white_on_dark
        ui_draw_resource_icon(row.pos + int2(8, -2), good)
        self.row_label(row, 32, loc(23, good), font, 0)
        self.row_label(row, 186, "{city_resource_stack_proper_quantity(good, city_yards_stored(good))}", font, 60)
        let stockpiled = city_resource_is_stockpiled(good)
        if (stockpiled || mothballed) {
            ui_draw_label_ex(stockpiled ? loc(54, 3) : loc(18, 5), row.pos + int2(284, -2), int(font),
                UI_ALIGN_Y_CENTERED, 100)
        }
        self.draw_trade(good, row.pos + int2(254, -2), font)
    }

    function draw_trade(good : int; pos : int2; font : Font) {
        let amount = city_resource_stack_proper_quantity(good, city_resource_trading_amount(good))
        let status = trade_status(as_resource(good))
        if (status == TradeStatus.import) {
            draw_text("{loc(54, 5)} {amount}", pos, font)
        } elif (status == TradeStatus.export) {
            draw_text("{loc(54, 6)} {amount}", pos, font)
        } elif (status == TradeStatus.import_as_needed) {
            draw_text(loc(54, 37), pos, font)
        } elif (status == TradeStatus.export_surplus) {
            draw_text(loc(54, 38), pos, font)
        } else {
            self.draw_offers(good, pos, font)
        }
    }

    function draw_offers(good : int; pos : int2; font : Font) {
        let now = (city_resource_can_import(good, true) ? 1 : 0) + (city_resource_can_export(good, true) ? 2 : 0)
        let later = (city_resource_can_import(good, false) ? 1 : 0) + (city_resource_can_export(good, false) ? 2 : 0)
        if (now != 0) {
            draw_text(loc(54, 30 + now), pos, font)
        } elif (later != 0) {
            draw_text(loc(54, 33 + later), pos, Font.normal_black_on_dark)
        }
    }
}
