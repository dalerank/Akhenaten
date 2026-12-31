module orders_windows

require modal_window
require math
require game/buildings/roadblock

struct GoodsOrdersWindow : ListWindow {
    function add_orders(var ui : WindowParams; blocks : int2; title : string; list_blocks, rows : int) {
        ui {
            self.place(ui, blocks)

            OuterPanel background { size = blocks }

            Text title {
                pos = (0, 12)
                size = (px(28), 0)
                text = title
                font = Font.large_black_on_light
                align = "center"
            }

            ScrollableList goods_list {
                pos = (16, 42)
                size = (27, list_blocks)
                view_items = rows
                buttons_size_y = 20
                buttons_margin_x = 0
                buttons_margin_y = 5
                text_padding_x = 0
                text_padding_y = 0
                onrender_item = "on_row"
                onclick_event = "click_item"
            }
        }
    }

    function add_corner_buttons(var ui : WindowParams) {
        ui {
            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function add_order_button(var ui : WindowParams; name : string; bottom : int; text : string = "") {
        ui {
            Button "{name}" {
                pos = (80, -1)
                margin = Margin(bottom = bottom)
                size = (300, 24)
                text = text
            }
        }
    }

    function add_good(good : Resource) {
        w.goods_list.add_item(loc(23, int(good)), int(good))
    }

    function init() {
        w.pos = object_info().offset
        self.list_goods()
    }

    function list_goods() {
    }

    function good_label(row : ListRow; x : int = 85) {
        ui_draw_resource_icon(row.pos + int2(25, 2), row.value)
        self.row_label(row, x, loc(23, row.value), Font.normal_white_on_dark, 150)
    }
}

struct StorageOrdersWindow : GoodsOrdersWindow {
    function draw_row(row : ListRow) {
        let good = row.value
        if (good == int(Resource.none)) {
            return
        }
        let store & = object_info().building
        let state = store.storage_state(good)
        self.good_label(row, 65)
        if (state == StorageState.accept || state == StorageState.get) {
            self.draw_amount_arrow(row, 340, false)
            self.draw_amount_arrow(row, 360, true)
        }
        let font = (
            state == StorageState.accept ? Font.normal_white_on_dark
            : state == StorageState.get ? Font.normal_yellow
            : Font.normal_black_on_dark
        )
        self.row_label(row, 180, order_text(store, state, good), font, 220)
        ui_draw_resource_icon(row.pos + int2(25 + px(23), 2), good)
    }

    function draw_amount_arrow(row : ListRow; x : int; increase : bool) {
        if (ui_draw_arw_button(row.pos + int2(x, 2), increase, true, false)) {
            emit(event_player_storage_change_state(bid = object_info().bid, resource = as_resource(row.value),
                increase = increase))
        }
    }

    function on_click_item(user_data : int) {
        emit(event_player_storage_cycle_state(bid = object_info().bid, resource = as_resource(user_data)))
    }

    function on_empty_all() {
        emit(event_player_storage_toggle_empty_all(bid = object_info().bid))
    }

    function on_accept_none() {
        emit(event_player_storage_accept_none(bid = object_info().bid))
    }
}

let YARD_PANEL_BLOCKS = 18
let YARD_LIST_BLOCKS = 11
let YARD_ROWS = 8
let YARD_INFO_BLOCKS = 21

[window(kind=modal_window)]
struct StorageYardOrdersWindow : StorageOrdersWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_orders(ui, int2(29, 17), loc(99, 3), YARD_LIST_BLOCKS, YARD_ROWS)

            Button empty_all {
                pos = (80, -1)
                margin = Margin(bottom = -64)
                size = (300, 24)
                textfn = "empty_all_text"
            }

            self.add_order_button(ui, "accept_none", -38, loc(99, 7))
            self.add_corner_buttons(ui)
        }
    }

    function empty_all_text() : string {
        return loc(99, object_info().building.empties_all ? 5 : 4)
    }

    function init() {
        w.goods_list.clear_items()
        for (good in available_goods()) {
            w.goods_list.add_item(loc(23, good), good)
        }

        let row_blocks = float(YARD_LIST_BLOCKS) / float(YARD_ROWS)
        let screen_blocks = max(YARD_PANEL_BLOCKS, (sh(0) - px(2)) / 16)
        let most_rows = max(1, int(float(YARD_LIST_BLOCKS + screen_blocks - YARD_PANEL_BLOCKS) / row_blocks))
        let rows = clamp(w.goods_list.items_count, 1, most_rows)
        let list_blocks = max(YARD_LIST_BLOCKS, int(ceil(float(rows) * row_blocks)))
        let panel_blocks = YARD_PANEL_BLOCKS + list_blocks - YARD_LIST_BLOCKS
        w.goods_list.view_items = rows
        w.goods_list.size = int2(27, list_blocks)
        w.background.size = int2(px(29), px(panel_blocks))
        w.pos = object_info().offset + int2(0, px(YARD_INFO_BLOCKS - panel_blocks))
    }
}

[window(kind=modal_window)]
struct GranaryOrdersWindow : StorageOrdersWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_orders(ui, int2(29, 17), loc(98, 5), 10, 8)

            Button empty_all {
                pos = (80, -1)
                margin = Margin(bottom = -64)
                size = (300, 24)
                textfn = "empty_all_text"
            }

            self.add_order_button(ui, "accept_none", -38, loc(99, 7))
            self.add_corner_buttons(ui)
        }
    }

    function empty_all_text() : string {
        return loc(98, object_info().building.empties_all ? 8 : 7)
    }

    function list_goods() {
        w.goods_list.clear_items()
        for (food in FOODS) {
            if (food_available(food)) {
                self.add_good(food)
            }
        }
    }
}

[window(kind=modal_window)]
struct BazaarOrdersWindow : GoodsOrdersWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_orders(ui, int2(29, 24), loc(97, 7), 14, 10)

            Button desired_btn {
                pos = (16, -1)
                margin = Margin(bottom = -64)
                size = (200, 24)
                textfn = "desired_text"
            }

            Button min_btn {
                pos = (226, -1)
                margin = Margin(bottom = -64)
                size = (200, 24)
                textfn = "min_text"
            }

            self.add_order_button(ui, "accept_none", -38, loc(99, 7))
            self.add_corner_buttons(ui)
        }
    }

    function list_goods() {
        w.goods_list.clear_items()
        for (good in MARKET_GOODS) {
            if (market_good_available(good)) {
                self.add_good(good)
            }
        }
        w.desired_btn.enabled = food_variety_enabled()
        w.min_btn.enabled = food_variety_enabled()
    }

    function draw_row(row : ListRow) {
        self.good_label(row)
        ui_draw_resource_icon(row.pos + int2(25 + px(23), 2), row.value)
        if (object_info().building.bazaar_accepts(row.value)) {
            self.row_label(row, row.size.x - 132, loc(97, 8), Font.normal_white_on_dark, 120)
        } else {
            ui_label_colored(loc(97, 9), row.pos + int2(row.size.x - 152, 4), int(Font.normal_white_on_dark),
                COLOR_FONT_RED)
        }
    }

    function on_click_item(user_data : int) {
        emit(event_player_bazaar_toggle_good(bid = object_info().bid, resource = as_resource(user_data)))
    }

    function desired_text() : string {
        return (food_variety_enabled()
            ? "{loc("#bazaar_desired_variety")} {object_info().building.bazaar_desired_variety}" : "")
    }

    function min_text() : string {
        return (food_variety_enabled()
            ? "{loc("#bazaar_min_variety")} {object_info().building.bazaar_min_variety}" : "")
    }

    function on_desired_btn() {
        if (food_variety_enabled()) {
            emit(event_player_bazaar_set_desired_variety(bid = object_info().bid,
                value = object_info().building.bazaar_desired_variety % 4 + 1))
        }
    }

    function on_min_btn() {
        if (food_variety_enabled()) {
            let b & = object_info().building
            let next = b.bazaar_min_variety + 1
            emit(event_player_bazaar_set_min_variety(bid = object_info().bid,
                value = next > b.bazaar_desired_variety ? 1 : next))
        }
    }

    function on_accept_none() {
        emit(event_player_bazaar_accept_none(bid = object_info().bid))
    }
}

[window(kind=modal_window)]
struct DockOrdersWindow : GoodsOrdersWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_orders(ui, int2(29, 22), loc(98, 5), 16, 12)

            Button accept_all {
                pos = (16, -1)
                margin = Margin(bottom = -38)
                size = (200, 24)
                text = "#dock_order_accept_all"
            }

            Button accept_none {
                pos = (226, -1)
                margin = Margin(bottom = -38)
                size = (200, 24)
                text = loc(99, 7)
            }

            self.add_corner_buttons(ui)
        }
    }

    function list_goods() {
        w.goods_list.clear_items()
        for (good in available_goods()) {
            if (city_resource_trade_status(good) != 0) {
                w.goods_list.add_item(loc(23, good), good)
            }
        }
    }

    function draw_row(row : ListRow) {
        self.good_label(row)
        let trades = object_info().building.dock_accepts(row.value)
        self.row_label(row, row.size.x - 132, loc(trades ? "#dock_order_trade" : "#dock_order_dont_trade"),
            trades ? Font.normal_white_on_dark : Font.normal_black_on_dark, 120)
    }

    function on_click_item(user_data : int) {
        emit(event_player_dock_toggle_good(bid = object_info().bid, resource = as_resource(user_data)))
    }

    function on_accept_all() {
        emit(event_player_dock_accept_all(bid = object_info().bid))
    }

    function on_accept_none() {
        emit(event_player_dock_accept_none(bid = object_info().bid))
    }
}

[window(kind=modal_window)]
struct RoadblockOrdersWindow : ListWindow {
    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(29, 28))

            OuterPanel background { size = (29, 28) }

            Text title {
                pos = (0, 12)
                size = (px(28), 0)
                text = loc(98, 5)
                font = Font.large_black_on_light
                align = "center"
            }

            ScrollableList permissions {
                pos = (16, 42)
                size = (27, 21)
                view_items = 7
                buttons_size_y = 22
                buttons_margin_x = 0
                buttons_margin_y = 10
                text_padding_x = 0
                text_padding_y = 0
                onrender_item = "on_row"
                onclick_event = "click_item"
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function init() {
        w.pos = object_info().offset
        w.permissions.clear_items()
        for (permission in fixed_array(Permission.maintenance, Permission.priest, Permission.market,
            Permission.entertainer, Permission.education, Permission.medicine, Permission.tax_collector)) {
            w.permissions.add_item(permission_name(int(permission)), int(permission))
        }
    }

    function draw_row(row : ListRow) {
        let passes = get_building(object_info().bid).lets_through(row.value)
        self.row_label(row, 32, permission_name(row.value), Font.normal_white_on_dark, 140)
        self.row_label(row, row.size.x - 132, loc(99, passes ? 7 : 8),
            passes ? Font.normal_white_on_dark : Font.normal_black_on_dark, 120)
    }

    function on_click_item(user_data : int) {
        emit(event_player_roadblock_toggle_permission(bid = object_info().bid, permission = user_data))
    }
}

let FOODS = fixed_array(Resource.grain, Resource.meat, Resource.lettuce, Resource.chickpeas, Resource.pomegranates,
    Resource.figs, Resource.fish, Resource.gamemeat)

let MARKET_GOODS = fixed_array(Resource.grain, Resource.meat, Resource.lettuce, Resource.chickpeas,
    Resource.pomegranates, Resource.figs, Resource.fish, Resource.gamemeat, Resource.pottery, Resource.beer,
    Resource.linen, Resource.luxury_goods)

let FULL_STORAGE = 3200

function food_variety_enabled() : bool {
    return game_feature.gameplay_enhanced_food_mill
}

function order_text(store : Building; state : StorageState; good : int) : string {
    if (state == StorageState.accept) {
        return "{loc(99, 18)} {amount_text(store.storage_max_accept(good), 28)}"
    }
    if (state == StorageState.get) {
        return "{loc(99, 19)} {amount_text(store.storage_max_get(good), 31)}"
    }
    return loc(99, state == StorageState.refuse ? 8 : 21)
}

function amount_text(amount, full_text_id : int) : string {
    return amount == FULL_STORAGE ? loc(99, full_text_id) : "{amount}"
}

function permission_name(permission : int) : string {
    return loc(64, (
        permission == int(Permission.maintenance) ? 8
        : permission == int(Permission.priest) ? 27
        : permission == int(Permission.market) ? 26
        : permission == int(Permission.entertainer) ? 15
        : permission == int(Permission.education) ? 29
        : permission == int(Permission.medicine) ? 32
        : 7
    ))
}
