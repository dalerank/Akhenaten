module storage_yard_window

require building_info_window

let SLOTS = 9

[window(kind=building_info_window)]
struct InfoWindowStorageyard : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.first_advisor = Advisor.trade
        p.add_related(BuildingType.storage_yard)
        p.add_related(BuildingType.storage_yard_up)
        p.add_related(BuildingType.storage_room)
        p.add("background", OuterPanel(size = int2(29, 21)))
        p.add("title", Text(pos = int2(0, 12), size = int2(px(27), 20), font = Font.large_black_on_light,
            align = "center"))
        p.add("warning_text", Text(pos = int2(22, 36), wrap = px(28), text = "$\{text.1\}",
            font = Font.normal_black_on_light, multiline = true))
        p.add("storing", Text(pos = int2(24, 95), font = Font.normal_black_on_light,
            text = "$\{loc.granary_storing\} $\{building.total_stored\} $\{loc.granary_units\}"))
        p.add("free_space", Text(pos = int2(220, 95), font = Font.normal_black_on_light,
            text = "$\{loc.granary_space_for\} $\{building.free_space\} $\{loc.granary_units\}"))
        p.add("stored_items", Dummy(pos = int2(0, 110)))
        for (slot in 0..SLOTS) {
            let pos = int2(fixed_array(32, 172, 292)[slot % 3], slot / 3 * 30)
            p.add("good{slot}_icon", ResourceIcon(parent = "stored_items", pos = pos))
            p.add("good{slot}_text", Text(parent = "stored_items", pos = pos + int2(22, 4),
                font = Font.normal_black_on_light))
        }
        p.add("workers_panel", InnerPanel(pos = int2(16, 198), size = int2(27, 5)))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(40, 203)))
        p.add("workers_text", Text(pos = int2(70, 208), text = workers_line(" "), font = Font.normal_black_on_dark,
            multiline = true, wrap = px(24)))
        p.add("workers_desc", Text(pos = int2(70, 224), font = Font.normal_black_on_dark))
        p.add("cartstate_img", ResourceIcon(pos = int2(32, 260)))
        p.add("cartstate_desc", Text(pos = int2(72, 260), wrap = px(27), font = Font.normal_black_on_dark,
            multiline = true))
        p.add("orders", Button(margin = Margin(left = 100, bottom = -40), size = int2(270, 24), text = "$\{99.2\}",
            onclick_event = "open_orders_window"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
        p.add("mothball", Button(margin = Margin(right = -90, bottom = -40), size = int2(23, 23),
            textfn = "mothball_text"))
        p.add("first_advisor", ImageButton(margin = Margin(left = 40, bottom = -40), size = int2(28, 28),
            pack = Pack.general, id = 106, onclick_event = "show_advisor"))
    }

    function init(bid : int) {
        let yard = get_building(bid).main_id
        self.show_goods(yard)
        self.show_cart(yard)
        self.setup_advisors()
    }

    function show_goods(bid : int) {
        let b & = get_building(bid)
        var slot = 0
        for (good in available_goods()) {
            let loads = b.stored_resource(as_resource(good))
            if (loads > 0 && slot < SLOTS) {
                w.element("good{slot}_icon").resource = as_resource(good)
                w.element("good{slot}_text").text = "{loads} {loc(23, good)}"
                slot++
            }
        }
        for (empty_slot in slot..SLOTS) {
            w.element("good{empty_slot}_icon").resource = Resource.none
            w.element("good{empty_slot}_text").text = ""
        }
    }

    function show_cart(bid : int) {
        let b & = get_building(bid)
        let cart & = b.get_figure(BuildingSlot.service)
        if (int(cart.id) > 0 && cart.alive) {
            w.cartstate_img.resource = cart.resource
            w.cartstate_desc.text = loc(99, 17)
        } elif (b.num_workers > 0) {
            w.cartstate_img.resource = Resource.none
            w.cartstate_desc.text = loc(99, 15)
        }
    }

    function on_open_orders_window() {
        emit(event_show_window(id = "storage_yard_orders_window"))
    }
}
