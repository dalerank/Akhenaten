module bazaar_window

require building_info_window

let ROAMER_RETURNING = 126

[window(kind=building_info_window)]
struct BazaarInfoWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.bazaar)
            ui.add_related(BuildingType.bazaar_up)

            OuterPanel background { size = (29, 17) }

            Text title {
                pos = (0, 10)
                size = (px(29), 0)
                text = "#bazaar_info_title"
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning_text {
                pos = (32, 36)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            add_stock_rows(ui, 85, 90, 110, 114)

            InnerPanel workers_panel {
                pos = (16, 136)
                size = (27, 4)
            }

            Image workers_img {
                pos = (40, 148)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (70, 154)
                text = workers_line(" ")
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }

            Text workers_desc {
                pos = (70, 168)
                font = Font.normal_black_on_dark
            }

            Button orders {
                margin = Margin(left = 100, bottom = -40)
                size = (270, 25)
                text = "$\{98.5\}"
            }

            Button show_overlay {
                margin = Margin(right = -64, bottom = -40)
                size = (23, 23)
                textfn = "overlay_text"
            }

            Button mothball {
                margin = Margin(right = -90, bottom = -40)
                size = (23, 23)
                textfn = "mothball_text"
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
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

function add_stock_rows(var ui : WindowParams; food_icon_y, food_text_y, good_icon_y, good_text_y : int) {
    ui {
        for (row, icon_y, text_y in fixed_array("food", "good"), fixed_array(food_icon_y, good_icon_y),
            fixed_array(food_text_y, good_text_y)) {
            for (slot in 0..4) {
                let x = 32 + slot * 110
                ResourceIcon "{row}{slot}_icon" { pos = (x, icon_y) }

                Text "{row}{slot}_text" {
                    pos = (x + 32, text_y)
                    font = Font.normal_black_on_light
                }
            }
        }
    }
}
