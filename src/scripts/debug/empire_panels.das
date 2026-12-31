module empire_panels

require engine_natives
require game/windows/window_base

let CITY_NAMES = 195
let RESOURCE_NAMES = 23

function empire_cities_panel() {
    if (!imgui_tree_node("Empire Cities")) {
        return
    }
    imgui_begin_table("split")
    for (id in range(trade_cities_count())) {
        city_row(id)
    }
    imgui_end_table()
    imgui_tree_pop()
}

function selected_city_panel() {
    if (!imgui_tree_node("Selected Empire City")) {
        return
    }
    let object = empire_map_selected_object() - 1
    let id = object >= 0 && empire_object(object).kind == EmpireObject.city ? empire_object_city(object) : -1
    if (object < 0) {
        imgui_text("No selected empire object")
    } elif (empire_object(object).kind != EmpireObject.city) {
        imgui_text("Selection is not a city")
    } elif (id < 0 || !trade_city(id).in_use || trade_city_fields(id).empire_object_id != object) {
        imgui_text("No city data for object slot {object}")
    } else {
        imgui_begin_table("split")
        city_row(id)
        imgui_end_table()
    }
    imgui_tree_pop()
}

function city_row(id : int) {
    let city & = unsafe(trade_city_fields(id))
    if (int(city.in_use) != 0) {
        imgui_tree_row(id, loc(CITY_NAMES, int(city.name_id)), false) $() {
            city_rows(id)
        }
    }
}

function city_rows(id : int) {
    var city & = unsafe(trade_city_fields(id))
    let kind = trade_city(id).kind
    edit_row("in_use", city.in_use)
    show_row("type<name>", "{city.type_name} [{int(kind)}]")
    show_row("type", int(kind))
    edit_row("name_id", city.name_id)
    show_row("name", loc(CITY_NAMES, int(city.name_id)))
    edit_row("route_id", city.route_id)
    edit_row("is_open", city.is_open)
    edit_row("cost_to_open", city.cost_to_open)
    edit_row("ph_unk01", city.ph_unk01)
    edit_row("trader_blocked", city.trader_blocked)
    edit_row("trader_entry_delay", city.trader_entry_delay)
    edit_row("empire_object_id", city.empire_object_id)
    edit_row("is_sea_trade", city.is_sea_trade)
    for (slot, trader in count(), city.trader_figure_ids) {
        show_row("trader_figure_ids[{slot}]", trader)
    }
    imgui_tree_row(1, "Buy Resources", true) $() {
        for (goods in int(Resource.grain)..RESOURCES_MAX) {
            edit_row(loc(RESOURCE_NAMES, goods), city.buys_resource[goods])
        }
    }
    imgui_tree_row(2, "Sells Resource", true) $() {
        for (goods in int(Resource.grain)..RESOURCES_MAX) {
            edit_row(loc(RESOURCE_NAMES, goods), city.sells_resource[goods])
        }
    }
}

function empire_traders_panel() {
    if (!imgui_tree_node("Empire Traders")) {
        return
    }
    var active : array<int>
    for (index in range(empire_trader_count())) {
        if (empire_trader(index).is_active) {
            active.push(index)
        }
    }
    if (empty(active)) {
        imgui_text("No active empire traders")
    } else {
        imgui_begin_table("EmpireTraders")
        for (index in active) {
            let id = int(empire_trader_fields(index).id)
            imgui_tree_row(id, "Trader #{id}", true) $() {
                trader_rows(index)
            }
        }
        imgui_end_table()
    }
    imgui_tree_pop()
}

function trader_rows(index : int) {
    var trader & = unsafe(empire_trader_fields(index))
    edit_row("id", trader.id)
    edit_row("trade_route_id", trader.trade_route_id)
    edit_row("destination_city_id", trader.destination_city_id)
    edit_row("owner_figure_id", trader.owner_figure_id)
    edit_row("current_position", trader.current_position)
    edit_row("current_route_point", trader.current_route_point)
    edit_row("movement_delay", trader.movement_delay)
    edit_row("is_ship", trader.is_ship)
    show_row("state", trader.state_name)
    edit_row("bought_amount", trader.bought_amount)
    edit_row("bought_value", trader.bought_value)
    edit_row("sold_amount", trader.sold_amount)
    edit_row("sold_value", trader.sold_value)
    traded_rows("Bought Resources", trader.bought_resources)
    traded_rows("Sold Resources", trader.sold_resources)
}

function traded_rows(title : string; amounts : uint16[RESOURCES_MAX]) {
    if (!imgui_tree_node(title)) {
        return
    }
    for (goods in int(Resource.grain)..RESOURCES_MAX) {
        if (int(amounts[goods]) != 0) {
            show_row("{as_resource(goods)}", amounts[goods])
        }
    }
    imgui_tree_pop()
}
