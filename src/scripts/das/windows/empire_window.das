module empire_window

require empire_map_view
require advisors

let TRADE_ROW_BUTTON = int2(105, 24)
let PANEL_TEXT_WIDTH = 240

struct TradeAmountPicture {
    limit : int
    bags : int
    offset : int
    x : int
}

let TRADE_AMOUNT_PICTURES = fixed_array(
    TradeAmountPicture(limit = 1500, bags = 15, offset = 0, x = 21),
    TradeAmountPicture(limit = 2500, bags = 25, offset = 1, x = 17),
    TradeAmountPicture(limit = 4000, bags = 40, offset = 2, x = 13)
)

[window(kind=window)]
struct EmpireWindow : WindowBase {
    view : EmpireMapView = EmpireMapView()
    scroll_rest : float2
    panning : bool
    pan_from : int2
    pan_travel : int

    function config(var ui : WindowParams) {
        ui {
            Dummy background { size = (sw(0), sh(0)) }

            Header city_name {
                size = (100, 20)
                align = "center"
            }

            HelpButton button_help { onclick_event = "help" }
            CloseButton button_close { onclick_event = "close" }

            AdvisorButton button_advisor {
                tooltip = loc(68, 41)
                onclick_event = "advisor"
            }

            Button button_pause {
                size = int2(32)
                ondraw_event = "draw_pause_button"
                onclick_event = "pause"
            }

            Button button_open_trade {
                size = (440, 20)
                onclick_event = "open_trade"
            }

            Text info_tooltip {
                size = (400, 20)
                font = Font.normal_black_on_light
                align = "center"
            }

            self.add_goods(ui, "city_sell", 11)
            self.add_goods(ui, "city_buy", 10)
            self.add_goods(ui, "city_want_sell", 5)
            self.add_goods(ui, "city_want_buy", 4)

            Dummy object_info { ondraw_event = "draw_object_info" }
        }
    }

    function add_goods(var ui : WindowParams; name : string; text_id : int) {
        ui {
            Text "{name}_title" {
                text = loc(47, text_id)
                font = Font.normal_black_on_light
            }

            Dummy "{name}_items" {
                size = (200, 0)
                ondraw_event = "draw_{name}_items"
            }
        }
    }

    function init() {
        scroll_rest = float2(0)
        panning = false
        pan_travel = 0
        empire_markers_clear_selection()
    }

    function draw_background() {
        game_set_pause_allow(game_option("gameplay_change_empire_map_runs_simulation") != 0.)
        view.update()
        self.place_elements()
        self.show_selection()
        if (panning && pan_travel > drag_min_delta()) {
            ui_cursor(CursorLook.pan)
        }
        view.draw()
        self.draw_frame()
    }

    function place_elements() {
        let right = sw(0)
        let bottom = sh(0)
        let center = right / 2
        let info_top = bottom - 121
        let items_top = bottom - 90
        w.city_name.pos = int2(0, info_top - 1)
        w.city_name.size = int2(right, 20)
        w.button_help.pos = int2(16, bottom - 40)
        w.button_close.pos = int2(right - 40, 16)
        w.button_advisor.pos = int2(16, info_top)
        w.button_pause.pos = int2(right - 48, info_top - 2)
        w.button_open_trade.pos = int2(center - 220, bottom - 40)
        w.info_tooltip.pos = int2(center - 200, bottom - 60)
        w.city_sell_title.pos = int2(center + 250, info_top)
        w.city_sell_items.pos = int2(center + 100, items_top)
        w.city_buy_title.pos = int2(center - 300, info_top)
        w.city_buy_items.pos = int2(center - 430, items_top)
        w.city_want_sell_title.pos = int2(center - 220, items_top)
        w.city_want_sell_items.pos = int2(center - 170, items_top)
        w.city_want_buy_title.pos = int2(center - 220, items_top + 20)
        w.city_want_buy_items.pos = int2(center - 170, items_top + 20)
    }

    function show_selection() {
        let id = selected_empire_city()
        w.city_name.text = id >= 0 ? city_name(trade_city(id)) : ""
        w.button_help.enabled = id >= 0
        w.button_advisor.enabled = id >= 0
        let may_open = id >= 0 && !trade_city(id).is_open && trade_city(id).can_trade
        w.button_open_trade.enabled = may_open
        if (may_open) {
            let way = loc(47, trade_city(id).is_sea_trade ? 7 : 6)
            w.button_open_trade.text = "{loc("#debens")} {trade_city(id).cost_to_open} {way}"
        }
        w.info_tooltip.text = self.selection_text(id)

        let trading = id >= 0 && is_trading(trade_city(id))
        self.show_goods(trading && trade_city(id).is_open, trading && !trade_city(id).is_open)
    }

    function selection_text(id : int) : string {
        if (id < 0) {
            return selected_empire_object() < 0 && empire_markers_selected_kind() < 0 ? loc(47, 9) : ""
        }
        let kind = trade_city(id).kind
        return (
            kind == EmpireCity.ours ? loc(47, 1)
            : kind == EmpireCity.pharaoh ? loc(47, 19)
            : kind == EmpireCity.egyptian ? loc(47, 13)
            : kind == EmpireCity.foreign ? loc(47, 0)
            : ""
        )
    }

    function show_goods(traded, wanted : bool) {
        w.city_sell_title.enabled = traded
        w.city_sell_items.enabled = traded
        w.city_buy_title.enabled = traded
        w.city_buy_items.enabled = traded
        w.city_want_sell_title.enabled = wanted
        w.city_want_sell_items.enabled = wanted
        w.city_want_buy_title.enabled = wanted
        w.city_want_buy_items.enabled = wanted
    }

    function draw_frame() {
        let right = sw(0)
        let bottom = sh(0)
        let panel = image_id(Pack.general, 172, 3)
        let across = image_id(Pack.general, 172, 1)
        let down = image_id(Pack.general, 172, 0)
        let corner = image_id(Pack.general, 172, 2)
        ui_set_clip_rectangle(int2(0), int2(right, bottom))
        for (i in range((right + 69) / 70)) {
            for (y in fixed_array(140, 100, 60, 20)) {
                ui_draw_image(panel, int2(i * 70, bottom - y))
            }
        }
        for (i in range((right + 85) / 86)) {
            for (y in fixed_array(0, bottom - 140, bottom - 16)) {
                ui_draw_image(across, int2(i * 86, y))
            }
        }
        for (i in range((bottom - 16 + 85) / 86)) {
            ui_draw_image(down, int2(0, 16 + i * 86))
            ui_draw_image(down, int2(right - 16, 16 + i * 86))
        }
        for (y in fixed_array(0, bottom - 140, bottom - 16)) {
            ui_draw_image(corner, int2(0, y))
            ui_draw_image(corner, int2(right - 16, y))
        }
        ui_reset_clip_rectangle()
    }

    function on_draw_city_sell_items() {
        self.draw_goods(w.city_sell_items, true, true)
    }

    function on_draw_city_buy_items() {
        self.draw_goods(w.city_buy_items, false, true)
    }

    function on_draw_city_want_sell_items() {
        self.draw_goods(w.city_want_sell_items, true, false)
    }

    function on_draw_city_want_buy_items() {
        self.draw_goods(w.city_want_buy_items, false, false)
    }

    function draw_goods(var items : UiElement; selling, with_traded : bool) {
        let id = selected_empire_city()
        if (id < 0) {
            return
        }
        let step = with_traded ? int2(120, 20) : int2(110, 0)
        var at = items.screen_pos
        let left = at.x
        for (good in int(Resource.grain)..int(Resource.marble) + 1) {
            let traded = selling ? trade_city(id).sells(as_resource(good)) : trade_city(id).buys(as_resource(good))
            if (!traded) {
                continue
            }
            self.draw_good(at, good, id, with_traded)
            let last_in_row = with_traded && at.x - left > items.size.x
            at = last_in_row ? int2(left, at.y + step.y) : int2(at.x + step.x, at.y)
        }
    }

    function draw_good(at : int2; good, id : int; with_traded : bool) {
        let limit = trade_city(id).trade_limit(as_resource(good))
        let shown_limit = city_resource_stack_proper_quantity(good, limit)
        var text = "{shown_limit}"
        if (with_traded) {
            let traded = min(limit, trade_city(id).traded(as_resource(good)))
            text = "{city_resource_stack_proper_quantity(good, traded)} {loc(47, 12)} {shown_limit}"
        }
        ui_draw_resource_icon_flags(at + int2(1), good, UI_OUTLINE)
        if (ui_button_clicked(text, at - int2(2), TRADE_ROW_BUTTON, Font.small_plain, UI_NO_BODY, loc(23, good))) {
            open_window("trade_resource_settings_window", good)
        }
        for (picture in TRADE_AMOUNT_PICTURES) {
            if (shown_limit == picture.limit || shown_limit == picture.bags) {
                ui_draw_image(image_id(Pack.general, 171, picture.offset), at + int2(picture.x, -1))
            }
        }
    }

    function on_draw_object_info() {
        let index = selected_empire_object()
        if (index < 0) {
            let marker = empire_markers_selected_kind()
            if (marker >= 0) {
                self.draw_panel_text(15 + marker)
            }
            return
        }
        self.draw_army_text(empire_object(index).kind, empire_object(index).travel_months)
    }

    function draw_army_text(kind : EmpireObject; travel_months : int) {
        if (int(distant_battle().months_traveled) != travel_months) {
            return
        }
        if (kind == EmpireObject.kingdome_army && int(distant_battle().months_to_travel_back) > 0) {
            self.draw_panel_text(int(distant_battle().months_to_travel_forth) != 0 ? 15 : 16)
        } elif (kind == EmpireObject.enemy_army && int(distant_battle().months_until_battle) > 0) {
            self.draw_panel_text(14)
        }
    }

    function draw_panel_text(text_id : int) {
        lang_text_draw_multiline(47, text_id, (sw(0) - PANEL_TEXT_WIDTH) / 2, sh(0) - 68, PANEL_TEXT_WIDTH,
            int(Font.normal_black_on_light))
    }

    function on_draw_pause_button() {
        w.button_pause.tooltip = loc(game_paused() ? "#TR_BUTTON_RESUME" : "#TR_BUTTON_PAUSE")
        let at = w.button_pause.screen_pos
        let size = w.button_pause.size
        if (!game_paused()) {
            let from = at + (size - int2(14, 18)) / 2
            ui_fill_rect(from, int2(4, 18), COLOR_BLACK)
            ui_fill_rect(from + int2(10, 0), int2(4, 18), COLOR_BLACK)
            return
        }
        let from = at + (size - int2(9, 17)) / 2
        for (row in range(17)) {
            ui_fill_rect(from + int2(0, row), int2(row <= 8 ? row + 1 : 17 - row, 1), COLOR_BLACK)
        }
    }

    function handle_input() {
        view.update()
        let dragged = mouse_is_touch() ? self.follow_touch() : self.follow_mouse()
        if (mouse_released(MOUSE_MIDDLE)) {
            scroll_drag_end()
        }
        if (mouse_released(MOUSE_LEFT) && !dragged && view.covers(mouse_pos())) {
            empire_map_select_object(view.map_pos(mouse_pos()))
        }
    }

    function follow_mouse() : bool {
        let mouse = mouse_pos()
        if (mouse_pressed(MOUSE_LEFT) && view.covers(mouse)) {
            panning = true
            pan_travel = 0
            pan_from = mouse
        }
        if (panning && mouse_down(MOUSE_LEFT) && mouse != pan_from) {
            let moved = mouse - pan_from
            self.scroll_map(-moved)
            pan_travel += abs(moved.x) + abs(moved.y)
            pan_from = mouse
        }
        var dragged = false
        if (mouse_released(MOUSE_LEFT)) {
            dragged = pan_travel > drag_min_delta()
            panning = false
            pan_travel = 0
        }
        self.scroll_by_edges()
        if (game_option("gameopt_middle_mouse_camera_pan") != 0. && mouse_pressed(MOUSE_MIDDLE)
            && view.covers(mouse)) {
            scroll_drag_start(DRAG_MIDDLE_MOUSE)
        }
        return dragged
    }

    function follow_touch() : bool {
        self.scroll_by_edges()
        if (view.covers(touch_earliest_current()) && touch_earliest_has_started() != 0) {
            scroll_drag_start(DRAG_TOUCH)
        }
        if (touch_earliest_has_ended() == 0) {
            return false
        }
        scroll_drag_end()
        return touch_earliest_was_click() == 0
    }

    function scroll_by_edges() {
        if (!panning) {
            let delta = scroll_get_delta_empire()
            if (delta != int2(0)) {
                self.scroll_map(delta)
            }
        }
    }

    function scroll_map(screen_delta : int2) {
        scroll_rest += float2(screen_delta) / view.safe_scale()
        let whole = int2(scroll_rest)
        scroll_rest -= float2(whole)
        if (whole != int2(0)) {
            empire_map_scroll_map(whole)
            view.update()
        }
    }

    function leave() {
        game_set_pause_allow(false)
        ui_window_city_show()
    }

    function on_go_back() {
        if (selected_empire_object() >= 0 || empire_markers_selected_kind() >= 0) {
            empire_map_clear_selected_object()
            return
        }
        scroll_drag_end()
        self.leave()
    }

    function on_help() {
        ui_window_message_dialog_show("message_world_map")
    }

    function on_close() {
        self.leave()
    }

    function on_advisor() {
        game_set_pause_allow(false)
        show_advisor(Advisor.trade)
    }

    function on_pause() {
        emit(event_toggle_pause(value = 0))
    }

    function on_open_trade() {
        w.ask_yesno("#popup_dialog_open_trade", "open_trade_confirmed")
    }

    function on_open_trade_confirmed() {
        let id = selected_empire_city()
        if (id >= 0 && !trade_city(id).is_sieged) {
            emit(event_player_open_trade_route(city = id))
            emit(event_show_window(id = "trade_opened_window"))
        }
    }
}

[window(kind=modal_window)]
struct TradeOpenedWindow : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(30)) / 2, sh(-px(14)) / 2)
            allow_rmb_goback = true
            draw_underlying = true

            OuterPanel background { size = (30, 14) }

            Header title {
                pos = (0, 16)
                size = (px(30), 20)
                text = loc(142, 0)
                align = "center"
            }

            self.add_line(ui, "intro_sea", 56, 1)
            self.add_line(ui, "intro_land", 88, 1)
            self.add_line(ui, "sea_body_extra", 120, 3)

            Text footer {
                pos = (48, 192)
                text = loc(142, 2)
                align = "center"
                font = Font.normal_black_on_light
            }

            ImageButton button_advisor {
                pos = (12, 184)
                size = (28, 28)
                pack = Pack.general
                id = 106
                offset = 12
                tooltip = loc(68, 41)
            }

            ImageButton button_close {
                pos = (442, 188)
                size = (24, 24)
                pack = Pack.general
                id = 134
                offset = 4
            }
        }
    }

    function add_line(var ui : WindowParams; name : string; y, text_id : int) {
        ui {
            Text "{name}" {
                pos = (32, y)
                size = (px(26), -1)
                text = loc(142, text_id)
                multiline = true
                wrap = px(26)
                font = Font.normal_black_on_light
                enabled = false
            }
        }
    }

    function init() {
        let id = selected_empire_city()
        let by_sea = id >= 0 && trade_city(id).is_sea_trade
        w.intro_sea.enabled = by_sea
        w.intro_land.enabled = id >= 0 && !by_sea
        w.sea_body_extra.enabled = by_sea
    }

    function on_button_close() {
        window_go_back()
    }

    function on_button_advisor() {
        show_advisor(Advisor.trade)
    }
}
