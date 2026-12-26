module storage_windows

require building_info_window

struct FoodStoreWindow : BuildingInfoWindow {
    function add_foods(var p : WindowParams; slots, top : int) {
        for (slot in 0..slots) {
            let x = slot % 2 == 0 ? 34 : 240
            let y = top + slot / 2 * 24
            p.add("food{slot}_icon", ResourceIcon(pos = int2(x, y)))
            p.add("food{slot}_text", Text(pos = int2(x + 34, y + 7), font = Font.normal_black_on_light))
        }
    }

    function add_buttons(var p : WindowParams) {
        p.add("orders", Button(margin = Margin(centerx = -135, bottom = -40), size = int2(270, 25),
            text = "$\{98.5\}", onclick_event = "open_orders_window"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
        p.add("show_overlay", Button(margin = Margin(right = -64, bottom = -40), size = int2(23, 23),
            textfn = "overlay_text"))
        p.add("mothball", Button(margin = Margin(right = -90, bottom = -40), size = int2(23, 23),
            textfn = "mothball_text"))
    }

    function amount(bid : int; food : Resource) : int {
        return 0
    }

    function show_foods(bid, slots : int) {
        var slot = 0
        for (food in fixed_array(Resource.grain, Resource.meat, Resource.lettuce, Resource.chickpeas,
            Resource.pomegranates, Resource.figs, Resource.fish, Resource.gamemeat)) {
            let stored = self.amount(bid, food)
            if (stored == 0 || slot >= slots) {
                continue
            }
            w.element("food{slot}_icon").resource = food
            w.element("food{slot}_text").text = "{stored} {loc(23, int(food))}"
            slot++
        }
        for (empty_slot in slot..slots) {
            w.element("food{empty_slot}_icon").resource = Resource.none
            w.element("food{empty_slot}_text").text = ""
        }
        let b & = get_building(bid)
        w.workers_text.text = "{b.num_workers} {loc(8, 12)} ({int(b.max_workers)} {loc(69, 0)}"
    }

    function on_open_orders_window() {
        emit(event_show_window(id = "granary_orders_window"))
    }
}

[window(kind=building_info_window)]
struct InfoWindowGranary : FoodStoreWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.granary)
        p.add_related(BuildingType.granary_up)
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(text = "#granary_info_title", pos = int2(0, 12), size = int2(px(28), 0),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(32, 40), wrap = px(28), font = Font.normal_black_on_light,
            multiline = true))
        p.add("storing", Text(pos = int2(34, 60), font = Font.normal_black_on_light))
        p.add("free_space", Text(pos = int2(220, 60), font = Font.normal_black_on_light))
        self.add_foods(p, 6, 68)
        p.add("workers_panel", InnerPanel(pos = int2(16, 142), size = int2(27, 5)))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(40, 148)))
        p.add("workers_text", Text(pos = int2(70, 154), font = Font.normal_black_on_dark))
        p.add("workers_desc", Text(pos = int2(70, 168), font = Font.normal_black_on_dark))
        self.add_buttons(p)
    }

    function amount(bid : int; food : Resource) : int {
        return granary_get_amount(bid, int(food))
    }

    function init(bid : int) {
        log_marker("window_show:info_window_granary")
        w.warning_text.text = (
            !get_building(bid).has_road_access ? loc("#granary_no_road_access")
            : kingdom_supplies_grain() ? loc("#granary_kingdom_supplies_grain")
            : ""
        )
        let units = loc("#granary_units")
        w.storing.text = "{loc("#granary_storing")} {granary_get_total_stored(bid)} {units}"
        w.free_space.text = "{loc("#granary_space_for")} {granary_get_freespace(bid)} {units}"
        self.show_foods(bid, 6)
    }
}

[window(kind=building_info_window)]
struct InfoWindowFoodMill : FoodStoreWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.food_mill)
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(text = "#building_food_mill", pos = int2(0, 12), size = int2(px(28), 0),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(32, 40), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
        p.add("variety", Text(pos = int2(34, 70), font = Font.normal_black_on_light))
        p.add("storing", Text(pos = int2(34, 86), font = Font.normal_black_on_light))
        p.add("free_space", Text(pos = int2(220, 86), font = Font.normal_black_on_light))
        self.add_foods(p, 4, 104)
        p.add("workers_panel", InnerPanel(pos = int2(16, 162), size = int2(27, 4)))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(40, 168)))
        p.add("workers_text", Text(pos = int2(70, 174), font = Font.normal_black_on_dark))
        self.add_buttons(p)
    }

    function amount(bid : int; food : Resource) : int {
        return food_mill_get_amount(bid, int(food))
    }

    function init(bid : int) {
        log_marker("window_show:info_window_food_mill")
        w.warning_text.text = loc(get_building(bid).has_road_access
            ? "#building_food_mill_info" : "#food_mill_no_road_access")
        let variety = clamp(food_mill_food_variety(bid), 0, 4)
        let quality = fixed_array("none", "bland", "plain", "appetizing", "tasty")[variety]
        let quality_name = "#food_mill_variety_{quality}"
        w.variety.text = "{loc("#food_mill_quality_now")} {loc(quality_name)} ({variety})"
        let units = loc("#food_mill_units")
        w.storing.text = "{loc("#food_mill_storing")} {food_mill_get_total_stored(bid)} {units}"
        w.free_space.text = "{loc("#food_mill_space_for")} {food_mill_get_freespace(bid)} {units}"
        self.show_foods(bid, 4)
    }
}
