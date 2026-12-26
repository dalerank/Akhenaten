module advisor_monuments_window

require advisor_window

[window(kind=advisor_window)]
struct AdvisorMonumentsWindow : AdvisorWindow {
    function config(var p : WindowParams) {
        self.add_advisor(p, Advisor.monuments, 12, "message_overseer_monuments")
        p.add("title", Text(pos = int2(60, 12), text = loc(4, 13), font = Font.large_black_on_light))
        p.add("rating_line", Label(pos = int2(60, 42), font = Font.normal_black_on_light))
        self.add_rows(p, "monuments", 60, "monument_row", "click_monument")
        p.add("no_monuments", Label(pos = int2(120, 110), text = loc(53, 69)))
        p.add("burial_title", Text(pos = int2(60, 200), text = loc(199, 10), font = Font.normal_black_on_light))
        p.add("burial_hint", Label(pos = int2(60, 218), text = loc(199, 3), font = Font.normal_black_on_light))
        self.add_rows(p, "burial", 238, "burial_row", "click_burial")
        p.add("no_burial", Label(pos = int2(100, 280), text = loc(199, 12)))
        p.add("button_help", HelpButton())
    }

    function add_rows(var p : WindowParams; name : string; y : int; onrender, onclick : string) {
        p.add("{name}_panel", InnerPanel(pos = int2(32, y), size = int2(36, 8)))
        p.add("{name}_list", ScrollableList(pos = int2(38, y + 6), size = int2(35, 7), view_items = 3,
            buttons_size_y = 40, buttons_margin_x = 0, buttons_margin_y = 0, text_padding_x = 0, text_padding_y = 0,
            draw_paneling = false, onrender_item = onrender, onclick_event = onclick))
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

    function config(var p : WindowParams) {
        self.place(p, int2(28, 12))
        p.add("background_image", Background(pack = Pack.unloaded, id = 11))
        p.add("background", OuterPanel(size = int2(28, 12)))
        p.add("resource_icon", ResourceIcon(pos = int2(16, 16), resource = Resource.none))
        p.add("title", TextCenter(pos = int2(48, 16), size = int2(px(28) - 64, 20), text = loc(199, 4),
            font = Font.large_black_on_light))
        p.add("amounts_panel", InnerPanel(pos = int2(32, 56), size = int2(24, 4)))
        p.add("btn_all", Button(parent = "amounts_panel", pos = int2(16, 12), size = int2(80, 24), text = loc(199, 5),
            font = Font.normal_white_on_dark))
        p.add("hint_label", Text(pos = int2(48, 100), text = loc(199, 3), font = Font.normal_white_on_dark))
        self.add_arrows(p, "amount", int2(160, 96))
        p.add("amount_value", Label(pos = int2(220, 100), textfn = "amount_text"))
        p.add("btn_dispatch", Button(pos = int2(48, 140), size = int2(160, 24), text = loc(199, 6)))
        p.add("btn_cancel", Button(pos = int2(240, 140), size = int2(160, 24), text = loc(199, 7)))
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
