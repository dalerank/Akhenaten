module storage_yard_window

require building_info_window

let SLOTS = 9

[window(kind=building_info_window)]
struct InfoWindowStorageyard : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            first_advisor = Advisor.trade
            ui.add_related(BuildingType.storage_yard)
            ui.add_related(BuildingType.storage_yard_up)
            ui.add_related(BuildingType.storage_room)

            OuterPanel background { size = (29, 21) }

            Text title {
                pos = (0, 12)
                size = (px(27), 20)
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning_text {
                pos = (22, 36)
                wrap = px(28)
                text = "$\{text.1\}"
                font = Font.normal_black_on_light
                multiline = true
            }

            Text storing {
                pos = (24, 95)
                font = Font.normal_black_on_light
                text = "$\{loc.granary_storing\} $\{building.total_stored\} $\{loc.granary_units\}"
            }

            Text free_space {
                pos = (220, 95)
                font = Font.normal_black_on_light
                text = "$\{loc.granary_space_for\} $\{building.free_space\} $\{loc.granary_units\}"
            }

            Dummy stored_items {
                pos = (0, 110)

                for (slot in 0..SLOTS) {
                    let pos = int2(fixed_array(32, 172, 292)[slot % 3], slot / 3 * 30)
                    ResourceIcon "good{slot}_icon" { pos = pos }

                    Text "good{slot}_text" {
                        pos = pos + int2(22, 4)
                        font = Font.normal_black_on_light
                    }
                }
            }

            InnerPanel workers_panel {
                pos = (16, 198)
                size = (27, 5)
            }

            Image workers_img {
                pos = (40, 203)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (70, 208)
                text = workers_line(" ")
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }

            Text workers_desc {
                pos = (70, 224)
                font = Font.normal_black_on_dark
            }

            ResourceIcon cartstate_img { pos = (32, 260) }

            Text cartstate_desc {
                pos = (72, 260)
                wrap = px(27)
                font = Font.normal_black_on_dark
                multiline = true
            }

            Button orders {
                margin = Margin(left = 100, bottom = -40)
                size = (270, 24)
                text = "$\{99.2\}"
                onclick_event = "open_orders_window"
            }

            HelpButton button_help {}
            CloseButton button_close {}

            Button mothball {
                margin = Margin(right = -90, bottom = -40)
                size = (23, 23)
                textfn = "mothball_text"
            }

            ImageButton first_advisor {
                margin = Margin(left = 40, bottom = -40)
                size = (28, 28)
                pack = Pack.general
                id = 106
                onclick_event = "show_advisor"
            }
        }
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
