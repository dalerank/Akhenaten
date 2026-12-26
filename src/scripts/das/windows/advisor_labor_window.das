module advisor_labor_window

require advisor_window

let LABOR_CATEGORIES = fixed_array(
    LaborCategory.food_production,
    LaborCategory.industry_commerce,
    LaborCategory.storage,
    LaborCategory.entertainment,
    LaborCategory.religion,
    LaborCategory.education,
    LaborCategory.water_health,
    LaborCategory.infrastructure,
    LaborCategory.government,
    LaborCategory.military
)

let CATEGORY_ROW = 25

function labor_category_text(category : LaborCategory) : string {
    if (category == LaborCategory.storage) {
        return loc("#labor_category_storage")
    }
    if (category == LaborCategory.industry_commerce && city_labor_category_split_enabled()) {
        return loc("#labor_category_industry")
    }
    return loc(50, int(category) + 1)
}

[window(kind=advisor_window)]
struct AdvisorLaborsWindow : AdvisorWindow {
    function config(var p : WindowParams) {
        self.add_advisor(p, Advisor.labor, 0, "message_overseer_workers")
        p.add("title", Text(pos = int2(60, 12), text = loc(50, 0), font = Font.large_black_on_light))
        for (x, id in fixed_array(60, 170, 400, 500), 21..25) {
            p.add("h{id - 20}", Text(pos = int2(x, 46), text = loc(50, id), font = Font.normal_black_on_light))
        }
        p.add("main_panel", InnerPanel(pos = int2(32, 65), size = int2(36, 16)))
        p.add("items_area", Dummy(pos = int2(0, 67)))
        p.add("employed", Text(pos = int2(32, 325), font = Font.normal_black_on_light))
        p.add("wages_panel", InnerPanel(pos = int2(64, 350), size = int2(32, 2)))
        p.add("dec_wages", ArrowDown(pos = int2(158, 354)))
        p.add("inc_wages", ArrowUp(pos = int2(182, 354)))
        p.add("wages_title", Text(pos = int2(70, 359), text = loc(50, 14), font = Font.normal_white_on_dark))
        p.add("wages_value", Text(pos = int2(230, 359), font = Font.normal_white_on_dark, textfn = "wages_text"))
        p.add("button_help", HelpButton())
    }

    function wages_text() : string {
        return "{finance().wages}  {loc(50, 15)}  {loc(50, 18)} {finance().wages_kingdom}"
    }

    function init() {
        super.init()
        let workers & = unsafe(labor())
        w.employed.text = ("{workers.employed} {loc(50, 12)} {workers.unemployed} {loc(50, 13)} "
            + "{workers.unemployment_percentage} %)")
    }

    function draw() {
        var pos = w.items_area.screen_pos + int2(40, 0)
        for (category in LABOR_CATEGORIES) {
            if (category == LaborCategory.storage && !city_labor_category_split_enabled()) {
                continue
            }
            self.draw_category(category, pos)
            pos.y += CATEGORY_ROW
        }
    }

    function draw_category(category : LaborCategory; pos : int2) {
        if (ui_button_clicked("", pos, int2(px(35), CATEGORY_ROW), Font.normal_black_on_light, UI_NO_BODY, "")) {
            open_window("labor_priority_window", int(category))
        }
        let pool & = unsafe(labor_pool(category))
        if (pool.priority != 0) {
            ui_draw_image(image_id(Pack.general, 94, 0), pos + int2(40, 4))
            draw_text("{pool.priority}", pos + int2(55, 5), Font.normal_white_on_dark)
        }
        draw_text(labor_category_text(category), pos + int2(100, 5), Font.normal_white_on_dark)
        draw_text("{pool.workers_needed}", pos + int2(370, 5), Font.normal_white_on_dark)
        draw_text("{pool.workers_allocated}", pos + int2(470, 5),
            pool.workers_needed != pool.workers_allocated ? Font.normal_white_on_dark : Font.normal_yellow)
    }

    function on_dec_wages() {
        emit(event_finance_change_wages(value = -1))
    }

    function on_inc_wages() {
        emit(event_finance_change_wages(value = 1))
    }
}

[window(kind=modal_window)]
struct LaborPriorityWindow : ModalWindow {
    function config(var p : WindowParams) {
        self.place(p, int2(26, 9))
        p.add("background", OuterPanel(size = int2(26, 9)))
        p.add("title", Header(pos = int2(0, 20), size = int2(px(20), 20), text = loc(50, 25), align = "center"))
        p.add("btn_areas", Dummy(pos = int2(24, 60)))
        p.add("no_priority", Button(margin = Margin(centerx = -140, bottom = -40), size = int2(280, 25),
            text = loc(50, 26)))
    }

    function draw() {
        let selectable = city_labor_max_selectable_priority(w.argument)
        for (rank in 0..city_labor_priority_rank_max()) {
            let pos = w.btn_areas.pos + int2(34 * rank, 0)
            let flags = UI_NO_BODY | UI_THIN_BORDER | (rank >= selectable ? UI_DARKENED | UI_READONLY : 0)
            if (ui_button_clicked("{rank + 1}", pos, int2(30), Font.large_black_on_light, flags, "")) {
                self.choose(rank + 1)
            }
            ui_border(pos - int2(1), int2(32), COLOR_BLACK)
        }
    }

    function choose(priority : int) {
        emit(event_player_set_labor_priority(category = w.argument, priority = priority))
        window_go_back()
    }

    function on_no_priority() {
        self.choose(0)
    }
}
