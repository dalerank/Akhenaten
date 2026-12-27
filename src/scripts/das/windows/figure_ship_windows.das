module figure_ship_windows

require figure_info_window

struct FigureShipWindow : FigureInfoWindow {
    function add_ship_window(var ui : WindowParams) {
        ui {
            OuterPanel background { size = (29, 23) }

            Text name {
                pos = (16, 16)
                size = (px(27), 20)
                text = "$\{figure.class_name\}"
                font = Font.large_black_on_dark
                align = "center"
            }

            InnerPanel inner_panel {
                pos = (16, 220)
                size = (27, 6)

                Text action_header {
                    pos = (10, 10)
                    font = Font.normal_white_on_dark
                }

                Text action_text {
                    pos = (10, 30)
                    font = Font.normal_black_on_dark
                    wrap = px(21)
                    multiline = true
                }
            }

            HelpButton button_help {}
            CloseButton button_close {}
            self.add_follow_button(ui, -64)
        }
    }

    function init(figure_id : int) {
        figure_info_set_help(object_info_figure_id())
        w.name.text = object_info().figure.class_name
    }

    function show_ship(header, text : string) {
        w.name.text = object_info().figure.class_name
        w.action_header.text = header
        w.action_text.text = text
        self.update_follow(object_info().figure)
    }
}

let ORDER_BUTTONS = fixed_array("hold_position", "engage_nearby", "seek_and_destroy", "repair", "return_to_wharf")
let ORDERS = fixed_array(WarshipOrder.hold_position, WarshipOrder.engage_nearby, WarshipOrder.seek_and_destroy,
    WarshipOrder.repair, WarshipOrder.goto_wharf)

[window(kind=figure_info_window)]
struct FigureWarshipInfoWindow : FigureShipWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(FigureType.warship)
            self.add_ship_window(ui)

            Text hullstrength_lb {
                pos = (102, 58)
                text = "$\{184.2\}"
            }

            Text hullstrength_val { pos = (232, 58) }

            Text crewfatique_lb {
                pos = (102, 88)
                text = "$\{184.27\}"
            }

            Text crewfatique_val { pos = (232, 88) }

            for (name, order, slot in ORDER_BUTTONS, ORDERS, count()) {
                ImageButton "{name}" {
                    pos = (87 * slot + 16, 134)
                    pack = Pack.unloaded
                    id = 37
                    offset = slot
                    offset_pressed = 0
                    offset_focused = 0
                    border = 1
                    param1 = int(order)
                    param2 = order_text_id(int(order))
                    onclick_event = "set_order"
                }
            }
        }
    }

    function draw_background() {
        let f & = object_info().figure
        let ship = f.warship
        let fatigue = ship != null ? int(ship.crew_fatigue) : 0
        w.hullstrength_val.text = loc(184, hull_strength_text_id(f))
        w.crewfatique_val.text = loc(184, fatigue == 2 ? 30 : fatigue == 1 ? 29 : 28)
        w.element("repair").darkened = f.damage == 0 ? UI_GRAYSCALE : 0
        w.return_to_wharf.darkened = int(f.action_state) == int(WarshipAction.docked) ? UI_GRAYSCALE : 0

        let active = ship != null ? int(ship.active_order) : 0
        var shown = active
        for (name, order in ORDER_BUTTONS, ORDERS) {
            w.element(name).selected = active == int(order)
            if (w.element(name).hovered) {
                shown = int(order)
            }
        }
        if (shown == int(WarshipOrder.move_to_tile)) {
            self.show_ship(loc("#warship_moving_to_position"), loc("#warship_moving_to_position_text"))
        } else {
            let header = order_text_id(shown)
            self.show_ship(header > 0 ? loc(184, header) : "", header > 0 ? loc(184, header + 1) : "")
        }
    }

    function on_set_order(param1 : int) {
        let f & = object_info().figure
        if (f.warship != null) {
            emit(event_player_warship_set_order(fid = int(f.id), order = param1))
            ui_window_city_show()
        }
    }
}

[window(kind=figure_info_window)]
struct FigureTransportShipInfoWindow : FigureShipWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(FigureType.transport_ship)
            self.add_ship_window(ui)
            self.add_text(ui, "onboard", int2(102, 58))

            Button embark {
                pos = (48, 134)
                size = (160, 25)
                text = "$\{184.23\}"
                onclick_event = "embark"
            }

            Button disembark {
                pos = (248, 134)
                size = (160, 25)
                text = "$\{184.25\}"
                onclick_event = "disembark"
            }
        }
    }

    function draw_background() {
        let f & = object_info().figure
        w.embark.darkened = f.transport_can_embark ? 0 : UI_GRAYSCALE
        w.disembark.darkened = f.transport_has_troops ? 0 : UI_GRAYSCALE
        w.onboard.text = onboard_text(f)
        let landing = f.transport_has_troops && !f.transport_is_boarding
        self.show_ship(loc(184, landing ? 25 : 23), loc(184, landing ? 26 : 24))
    }

    function on_embark() {
        if (object_info().figure.transport_can_embark) {
            window_city_transport_show(object_info_figure_id(), int(TransportPickMode.formation))
        }
    }

    function on_disembark() {
        if (object_info().figure.transport_has_troops) {
            window_city_transport_show(object_info_figure_id(), int(TransportPickMode.landing))
        }
    }
}

function order_text_id(order : int) : int {
    return (
        order == int(WarshipOrder.hold_position) ? 9
        : order == int(WarshipOrder.engage_nearby) ? 11
        : order == int(WarshipOrder.seek_and_destroy) ? 13
        : order == int(WarshipOrder.repair) ? 15
        : order == int(WarshipOrder.goto_wharf) ? 17
        : 0
    )
}

function hull_strength_text_id(f : Figure) : int {
    if (f.max_damage <= 0) {
        return 3
    }
    let health = 100. - float(f.damage) * 100. / float(f.max_damage)
    return (
        health >= 90. ? 3
        : health >= 70. ? 4
        : health >= 50. ? 5
        : health >= 30. ? 6
        : health >= 10. ? 7
        : 8
    )
}

function onboard_text(f : Figure) : string {
    let company = f.transported_formation
    if (!f.transport_has_troops || company == null) {
        return ""
    }
    let name = (
        company.figure_type == FigureType.archer ? 31
        : company.figure_type == FigureType.fcharioteer ? 32
        : 33
    )
    return "{loc(184, name)} {loc(184, 34)}"
}
