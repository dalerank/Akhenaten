module advisor_monuments_window

require advisor_window

[window(kind=advisor_window)]
struct AdvisorMonumentsWindow : AdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.monuments, 12, "message_overseer_monuments")

            Text title {
                pos = (60, 12)
                text = loc(4, 13)
                font = Font.large_black_on_light
            }

            Label rating_line {
                pos = (60, 42)
                font = Font.normal_black_on_light
            }

            self.add_rows(ui, "monuments", 60, "monument_row", "click_monument")

            Label no_monuments {
                pos = (120, 110)
                text = loc(53, 69)
            }

            Text burial_title {
                pos = (60, 200)
                text = loc(199, 10)
                font = Font.normal_black_on_light
            }

            Label burial_hint {
                pos = (60, 218)
                text = loc(199, 3)
                font = Font.normal_black_on_light
            }

            self.add_rows(ui, "burial", 238, "burial_row", "click_burial")

            Label no_burial {
                pos = (100, 280)
                text = loc(199, 12)
            }

            HelpButton button_help {}
        }
    }

    function add_rows(var ui : WindowParams; name : string; y : int; onrender, onclick : string) {
        ui {
            InnerPanel "{name}_panel" {
                pos = (32, y)
                size = (36, 8)
            }

            ScrollableList "{name}_list" {
                pos = (38, y + 6)
                size = (35, 7)
                view_items = 3
                buttons_size_y = 40
                buttons_margin_x = 0
                buttons_margin_y = 0
                text_padding_x = 0
                text_padding_y = 0
                draw_paneling = false
                onrender_item = onrender
                onclick_event = onclick
            }
        }
    }

    function init() {
        super.init()
        let rating = "{loc("#mission_won_monument_rating")} {ratings().monument}"
        w.rating_line.text = scenario_burial_provisions_complete() ? rating : "{rating}  ({loc(199, 10)})"
        w.monuments_list.clear_items()
        w.burial_list.clear_items()
    }

    function draw() {
        let monuments = city_monuments_list_refresh()
        w.no_monuments.enabled = monuments == 0
        if (w.monuments_list.items_count != monuments) {
            w.monuments_list.clear_items()
            for (i in 0..monuments) {
                w.monuments_list.add_item("", city_monuments_list_id_at(i))
            }
        }
        let provisions = scenario_burial_provisions_count()
        w.no_burial.enabled = provisions == 0
        w.burial_hint.enabled = provisions > 0
        if (w.burial_list.items_count != provisions) {
            w.burial_list.clear_items()
            for (i in 0..provisions) {
                w.burial_list.add_item("", scenario_burial_provisions_resource_at(i))
            }
        }
    }

    function draw_frame(pos, size : int2) {
        ui_button_border(pos + int2(2), size - int2(4), false)
    }

    function monument_row(x, y, sizex, sizey, user_data : int; hover : bool) {
        let pos = int2(x, y)
        let monument & = unsafe(get_building(user_data))
        let menu_name = building_static_text(int(monument.building_type), "build_menu_text")
        draw_text(empty(menu_name) ? building_display_name(user_data) : menu_name, pos + int2(10, 7),
            Font.normal_white_on_dark)
        draw_text(monument_progress(monument), pos + int2(10, 25), Font.normal_black_on_dark)
        if (hover) {
            self.draw_frame(pos, int2(sizex, sizey))
        }
    }

    function on_click_monument(user_data : int) {
        city_camera_go_to(building_tile(user_data))
        ui_window_city_show()
    }

    function burial_row(x, y, sizex, sizey, user_data : int; hover : bool) {
        let good = user_data
        let pos = int2(x, y)
        let required = city_resource_stack_proper_quantity(good, scenario_burial_provisions_required(good))
        let sent = city_resource_stack_proper_quantity(good, scenario_burial_provisions_dispatched(good))
        let remaining = scenario_burial_provisions_remaining(good)
        let stored = city_yards_stored(good)
        ui_draw_resource_icon(pos + int2(7), good)
        draw_text("{sent} / {required} {loc(23, good)}", pos + int2(30, 7), Font.normal_white_on_dark)
        draw_text("{city_resource_stack_proper_quantity(good, stored)} {loc(199, 1)}", pos + int2(30, 25),
            Font.normal_white_on_dark)
        let short_of_goods = remaining > 0 && stored <= 0
        draw_text(remaining <= 0 ? loc(199, 2) : short_of_goods ? loc("#ui_unable_to_fulfill_request") : loc(52, 47),
            pos + int2(310, 25), short_of_goods ? Font.normal_white_on_dark : Font.normal_yellow)
        if (hover && remaining > 0) {
            self.draw_frame(pos, int2(sizex, sizey))
        }
    }

    function on_click_burial(user_data : int) {
        if (scenario_burial_provisions_remaining(user_data) <= 0) {
            ui_dialog_show_ok(loc(5, 33), loc(5, 32))
        } elif (city_yards_stored(user_data) <= 0) {
            ui_dialog_show_ok(loc(5, 31), loc(5, 30))
        } else {
            open_window("burial_dispatch_window", user_data)
        }
    }
}

function monument_progress(monument : Building) : string {
    if (!monument.has_monument) {
        return ""
    }
    let phase = monument.monument_phase
    if (phase < 0) {
        return loc(5, 32)
    }
    return "{phase} / {max(monument.monument_phases - 1, 0)}    {monument.monument_materials}%"
}

[window(kind=modal_window)]
struct BurialDispatchWindow : ModalWindow {
    amount : int

    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(28, 12))

            Background background_image {
                pack = Pack.unloaded
                id = 11
            }

            OuterPanel background { size = (28, 12) }

            ResourceIcon resource_icon {
                pos = (16, 16)
                resource = Resource.none
            }

            TextCenter title {
                pos = (48, 16)
                size = (px(28) - 64, 20)
                text = loc(199, 4)
                font = Font.large_black_on_light
            }

            InnerPanel amounts_panel {
                pos = (32, 56)
                size = (24, 4)

                Button btn_all {
                    pos = (16, 12)
                    size = (80, 24)
                    text = loc(199, 5)
                    font = Font.normal_white_on_dark
                }
            }

            Text hint_label {
                pos = (48, 100)
                text = loc(199, 3)
                font = Font.normal_white_on_dark
            }

            self.add_arrows(ui, "amount", int2(160, 96))

            Label amount_value {
                pos = (220, 100)
                textfn = "amount_text"
            }

            Button btn_dispatch {
                pos = (48, 140)
                size = (160, 24)
                text = loc(199, 6)
            }

            Button btn_cancel {
                pos = (240, 140)
                size = (160, 24)
                text = loc(199, 7)
            }
        }
    }

    function init() {
        amount = self.limit()
        w.resource_icon.resource = as_resource(w.argument)
    }

    function limit() : int {
        return max(0, min(scenario_burial_provisions_remaining(w.argument), city_yards_stored(w.argument)))
    }

    function amount_text() : string {
        return "{city_resource_stack_proper_quantity(w.argument, amount)}"
    }

    function change_amount(delta : int) {
        amount = clamp(amount + delta, 0, self.limit())
    }

    function on_btn_all() {
        amount = self.limit()
    }

    function on_arrow_amount_down() {
        self.change_amount(-1)
    }

    function on_arrow_amount_up() {
        self.change_amount(1)
    }

    function on_btn_dispatch() {
        self.change_amount(0)
        let result = amount > 0 ? scenario_burial_provisions_dispatch(w.argument, amount) : -1
        if (result == -1) {
            ui_dialog_show_ok(loc(5, 31), loc(5, 30))
        } elif (result == -2) {
            ui_dialog_show_ok(loc(5, 33), loc(5, 32))
        } elif (result > 0) {
            show_advisors()
        }
    }

    function on_btn_cancel() {
        show_advisors()
    }
}
