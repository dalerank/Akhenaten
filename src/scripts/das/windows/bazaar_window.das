module bazaar_window

require building_info_window

let ROAMER_RETURNING = 126

[window(kind=building_info_window)]
struct BazaarInfoWindow : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.bazaar)
        p.add_related(BuildingType.bazaar_up)
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(text = "#bazaar_info_title", pos = int2(0, 10), size = int2(px(29), 0),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(32, 36), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
        add_stock_rows(p, 85, 90, 110, 114)
        p.add("workers_panel", InnerPanel(pos = int2(16, 136), size = int2(27, 4)))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(40, 148)))
        p.add("workers_text", Text(pos = int2(70, 154), text = workers_line(" "), font = Font.normal_black_on_dark,
            multiline = true, wrap = px(24)))
        p.add("workers_desc", Text(pos = int2(70, 168), font = Font.normal_black_on_dark))
        p.add("orders", Button(margin = Margin(left = 100, bottom = -40), size = int2(270, 25), text = "$\{98.5\}"))
        p.add("show_overlay", Button(margin = Margin(right = -64, bottom = -40), size = int2(23, 23),
            textfn = "overlay_text"))
        p.add("mothball", Button(margin = Margin(right = -90, bottom = -40), size = int2(23, 23),
            textfn = "mothball_text"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }

    function on_orders() {
        emit(event_show_window(id = "bazaar_orders_window"))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        if (!b.has_road_access) {
            w.workers_desc.text = loc("#building_no_road_access")
        } elif (b.num_workers <= 0) {
            w.workers_desc.text = loc(b.meta_text_id, 2)
        }
        w.warning_text.text = self.trade_note(b)
        for (slot in 0..4) {
            let food = city_allowed_foods(slot)
            self.show_stock("food{slot}", food, slot)
            if (food == Resource.none) {
                w.element("food{slot}_text").text = ""
            }
        }
        for (good, slot in market_goods(), 0..4) {
            self.show_stock("good{slot}", good, slot + 4)
        }
    }

    function show_stock(name : string; good : Resource; index : int) {
        let bid = object_info().bid
        w.element("{name}_icon").resource = good
        w.element("{name}_text").text = " {bazaar_resource_amount(bid, good)}"
        w.element("{name}_text").font = bazaar_idx_accepted(bid, index) ? Font.normal_black_on_light : Font.normal_yellow
    }

    function has_food(bid : int) : bool {
        for (slot in 0..4) {
            let amount = bazaar_idx_amount(bid, slot)
            if (amount != 0) {
                return amount > 0
            }
        }
        return false
    }

    function trade_note(b : Building) : string {
        let bid = int(b.id)
        let group = b.meta_text_id
        if (bazaar_waiting_for_mill_variety(bid)) {
            return loc("#bazaar_waiting_mill_variety")
        }
        if (!self.has_food(bid)) {
            return loc(group, 4)
        }
        let trader & = b.get_figure(BuildingSlot.service)
        let buying = (b.get_figure(BuildingSlot.market_buyer).valid
            || b.get_figure(BuildingSlot.market_buyer_2).valid)
        return (
            buying ? loc(group, trader.valid ? 1 : 10)
            : !trader.valid ? ""
            : loc(group, trader.action_state == ROAMER_RETURNING ? 12 : 11)
        )
    }
}

function market_goods() : Resource[4] {
    return fixed_array(Resource.pottery, Resource.luxury_goods, Resource.linen, Resource.beer)
}

function add_stock_rows(var p : WindowParams; food_icon_y, food_text_y, good_icon_y, good_text_y : int) {
    for (row, icon_y, text_y in fixed_array("food", "good"), fixed_array(food_icon_y, good_icon_y),
        fixed_array(food_text_y, good_text_y)) {
        for (slot in 0..4) {
            let x = 32 + slot * 110
            p.add("{row}{slot}_icon", ResourceIcon(pos = int2(x, icon_y)))
            p.add("{row}{slot}_text", Text(pos = int2(x + 32, text_y), font = Font.normal_black_on_light))
        }
    }
}
