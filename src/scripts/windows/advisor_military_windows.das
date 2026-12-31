module advisor_military_windows

require advisor_window

let BULLET = "pharaoh_general/paneling_00047"
let FORT_BUTTONS = "pharaoh_general/paneling_00531"

struct MilitaryAdvisorWindow : AdvisorWindow {
    function caption(var ui : WindowParams; name : string; pos : int2; text_id : int) {
        ui {
            Text "{name}" {
                pos = pos
                text = loc(51, text_id)
                font = Font.normal_black_on_light
            }
        }
    }

    function add_status(var ui : WindowParams; name : string; pos : int2; text_offset : int2) {
        ui {
            Image "{name}_bullet" {
                pos = pos
                path = BULLET
            }

            Text "{name}_text" {
                pos = pos + text_offset
                font = Font.normal_black_on_light
            }
        }
    }

    function add_units(var ui : WindowParams; name : string; blocks, rows : int) {
        ui {
            ScrollableList "{name}" {
                pos = (38, 76)
                size = (35, blocks)
                view_items = rows
                buttons_size_y = 44
                buttons_margin_x = 0
                buttons_margin_y = 0
                text_padding_x = 0
                text_padding_y = 0
                draw_paneling = false
                onrender_item = "on_row"
            }
        }
    }

    function draw_hover(row : ListRow) {
    }

    function icon_button(pos : int2; icon : int) : bool {
        let clicked = ui_button_clicked("", pos, int2(30), Font.normal_black_on_light, 0, "")
        ui_draw_image(image_id(FORT_BUTTONS) + icon, pos + int2(3))
        return clicked
    }
}

[window(kind=advisor_window)]
struct AdvisorMilitaryWindow : MilitaryAdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.military, 1, "message_overseer_military")
            self.caption(ui, "h1_1", int2(425, 43), 1)
            self.caption(ui, "h1_2", int2(425, 58), 2)
            self.caption(ui, "h2_1", int2(490, 43), 3)
            self.caption(ui, "h2_2", int2(490, 58), 4)
            self.caption(ui, "h3_1", int2(550, 43), 5)
            self.caption(ui, "h3_2", int2(550, 58), 6)
            self.caption(ui, "h5_1", int2(350, 43), 17)
            self.caption(ui, "h5_2", int2(330, 58), 18)

            Text h4_morale {
                pos = (250, 58)
                text = loc(138, 36)
                font = Font.normal_black_on_light
            }

            Text title {
                pos = (60, 12)
                text = loc(51, 0)
                font = Font.large_black_on_light
            }

            InnerPanel inner_panel {
                pos = (32, 70)
                size = (36, 12)
            }

            self.add_units(ui, "forts_list", 11, 4)

            Text nothing_text {
                pos = (42, 70 + px(16) / 2)
                size = (px(36), -1)
                text = loc(51, 16)
                font = Font.normal_black_on_light
                multiline = true
            }

            ImageButton navy_btn {
                pos = (532, 347)
                size = (80, 48)
                pack = Pack.general
                id = 4
                offset = 1
                tooltip = loc(68, 144)
                param1 = int(Advisor.fleet)
                onclick_event = "show_advisor"
            }

            Dummy forts_area { margin = Margin(left = 30, bottom = -90) }

            default_parent = "forts_area"

            for (name, y in fixed_array("enemy", "distant", "forts"), fixed_array(10, 30, 50)) {
                self.add_status(ui, name, int2(0, y), int2(30, 0))
            }

            default_parent = "advisor_area"

            HelpButton button_help {}
        }
    }

    function init() {
        super.init()
        let forces & = unsafe(army())
        w.enemy_text.text = loc(51, forces.enemies != 0 ? 10 : forces.kingdom_soldiers != 0 ? 11 : 8)
        w.distant_text.text = loc(51, (
            forces.months_to_travel_back > 0 ? 15
            : forces.months_to_travel_forth > 0 ? 14
            : forces.months_until_battle > 0 ? 13
            : 12
        ))
        w.forts_text.text = "{loc(8, 46)} {forces.soldiers} {loc(51, 7)} {forces.battalions} {loc(8, 49)}"
        let forts = city().num_forts
        w.nothing_text.enabled = forts == 0
        w.forts_list.enabled = forts > 0
        w.forts_list.clear_items()
        for (i in 0..forts) {
            w.forts_list.add_item("", i)
        }
    }

    function draw_row(row : ListRow) {
        let company = battalion(row.value)
        if (company == null) {
            return
        }
        self.draw_battalion(row.pos, row.value, *company)
    }

    function draw_battalion(pos : int2; index : int; company : Formation) {
        ui_button_clicked("", pos + int2(2, 1), int2(px(35) - 4, 40), Font.normal_black_on_dark,
            UI_NO_BODY | UI_NO_BORDER, "")
        ui_draw_image(image_id(Pack.general, 127, int(company.batalion_id) - 1), pos + int2(10, 6))
        draw_text(loc(138, int(company.batalion_id) - 1), pos + int2(62, 7), Font.normal_white_on_dark)
        let unit_name = (
            company.figure_type == FigureType.infantry ? loc(138, 34)
            : company.figure_type == FigureType.fcharioteer ? loc(138, 33)
            : company.figure_type == FigureType.archer ? loc(138, 35)
            : ""
        )
        draw_text("{int(company.num_figures)} {unit_name}", pos + int2(62, 24), Font.normal_black_on_dark)
        draw_centered(loc(138, 37 + int(company.morale) / 5), pos + int2(162, 15), Font.normal_black_on_dark, 150)
        self.icon_button(pos + int2(322, 7), 6 + (int(company.experience) + 10) / 20)
        if (self.icon_button(pos + int2(402, 7), 0)) {
            let home = company.home
            city_camera_go_to(int2(home.x, home.y))
            ui_window_city_show()
        }
        if (self.icon_button(pos + int2(462, 7), company.is_at_fort ? 2 : 1)) {
            emit(event_player_batalion_return_home(index = index))
        }
        if (self.icon_button(pos + int2(522, 7), company.empire_service ? 4 : 3)) {
            emit(event_player_batalion_set_empire_service(index = index, value = !company.empire_service))
        }
    }
}

[window(kind=advisor_window)]
struct AdvisorFleetWindow : MilitaryAdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.fleet, 1, "message_overseer_military", 26)

            Text title {
                pos = (60, 12)
                text = loc(51, 19)
                font = Font.large_black_on_light
            }

            self.caption(ui, "h_go_to_1", int2(423, 43), 1)
            self.caption(ui, "h_go_to_2", int2(423, 58), 20)
            self.caption(ui, "h_return_1", int2(480, 43), 3)
            self.caption(ui, "h_return_2", int2(480, 58), 21)
            self.caption(ui, "h_hull_1", int2(315, 43), 22)
            self.caption(ui, "h_hull_2", int2(300, 58), 23)
            self.caption(ui, "h_crew", int2(170, 58), 24)

            Button dispatch_btn {
                pos = (545, 35)
                size = (75, 35)
                onclick_event = "dispatch_now"
            }

            self.caption(ui, "dispatch_1", int2(550, 40), 30)
            self.caption(ui, "dispatch_2", int2(550, 54), 31)
            self.caption(ui, "kingdom_1", int2(550, 43), 5)
            self.caption(ui, "kingdom_2", int2(550, 58), 6)

            InnerPanel inner_panel {
                pos = (32, 70)
                size = (36, 17)
            }

            self.add_units(ui, "ships_list", 17, 6)

            Text no_ships_text {
                pos = (64, 200)
                size = (496, -1)
                text = loc(51, 25)
                multiline = true
                font = Font.normal_black_on_dark
            }

            self.add_status(ui, "navy", int2(50, 349), int2(20, -1))
            self.add_status(ui, "lone_threat", int2(50, 359), int2(20, -1))
            self.add_status(ui, "threat", int2(50, 369), int2(20, -1))
            self.add_status(ui, "request", int2(50, 389), int2(20, -1))

            ImageButton army_btn {
                pos = (532, 347)
                size = (80, 48)
                pack = Pack.general
                id = 4
                tooltip = loc(68, 143)
                param1 = int(Advisor.military)
                onclick_event = "show_advisor"
            }

            HelpButton button_help {}
        }
    }

    function init() {
        super.init()
        self.list_ships()
    }

    function list_ships() {
        self.show_status()
        w.ships_list.clear_items()
        for (ship in 1..fleet_total_warships() + 1) {
            w.ships_list.add_item("", ship)
        }
    }

    function show_status() {
        let warships = fleet_total_warships()
        let transports = fleet_total_transports()
        let has_ships = warships > 0
        w.navy_text.text = (
            !has_ships ? ""
            : transports > 0 ? "{ships_text(warships, 50)}{loc(51, 32)}{ships_text(transports, 58)}"
            : ships_text(warships, 50)
        )
        let threat = loc(51, fleet_threat_text())
        w.threat_text.text = threat
        w.lone_threat_text.text = threat
        w.request_text.text = loc(51, fleet_request_text())
        for (part in fixed_array("bullet", "text")) {
            w.element("navy_{part}").enabled = has_ships
            w.element("threat_{part}").enabled = has_ships
            w.element("lone_threat_{part}").enabled = !has_ships
        }
        let dispatch = fleet_any_in_service()
        w.dispatch_btn.enabled = dispatch
        for (line in 1..3) {
            w.element("dispatch_{line}").enabled = dispatch
            w.element("kingdom_{line}").enabled = !dispatch
        }
        w.no_ships_text.enabled = !has_ships
        w.ships_list.enabled = has_ships
    }

    function draw_row(row : ListRow) {
        let ship = row.value
        if (fleet_ship_id(ship) == 0) {
            return
        }
        let pos = row.pos + int2(-38, 7)
        ui_draw_image(image_id(Pack.general, 79, 0), pos + int2(48, -1))
        draw_text(loc(51, 20), pos + int2(100, 0), Font.normal_white_on_dark)
        draw_centered(loc(184, fleet_ship_crew_text(ship)), pos + int2(140, 8), Font.normal_black_on_dark, 150)
        draw_centered(loc(184, fleet_ship_hull_text(ship)), pos + int2(273, 8), Font.normal_black_on_dark, 150)
        if (!fleet_ship_free(ship)) {
            draw_text(loc(51, 29), pos + int2(500, 3), Font.normal_black_on_dark)
            return
        }
        if (self.icon_button(pos + int2(440, 0), 0)) {
            city_camera_go_to(fleet_ship_tile(ship))
            ui_window_city_show()
            return
        }
        if (self.icon_button(pos + int2(500, 0), fleet_ship_at_dock(ship) ? 2 : 1)) {
            emit(event_player_fleet_ship_return_to_dock(index = ship))
        }
        if (self.icon_button(pos + int2(560, 0), self.service_icon(ship))) {
            let popup = fleet_ship_toggle_service(ship)
            if (popup > 0) {
                ui_dialog_show_ok(loc(5, popup), loc(5, popup + 1))
            }
            self.show_status()
        }
    }

    function service_icon(ship : int) : int {
        return !fleet_requested_by_sea() ? 5 : fleet_ship_in_service(ship) ? 3 : 4
    }

    function on_dispatch_now() {
        if (fleet_dispatch_now() == FLEET_SEVERAL_REQUESTS) {
            show_advisor(Advisor.kingdom)
            ui_dialog_show_ok(loc(5, 102), loc(5, 103))
            return
        }
        self.list_ships()
    }
}

let FLEET_SEVERAL_REQUESTS = 2

function ships_text(count, text_id : int) : string {
    return "{count} {loc(8, count == 1 ? text_id : text_id + 1)}"
}
