module tax_windows

require building_info_window

struct TaxRateWindow : BuildingInfoWindow {
    function add_tax_rate(var p : WindowParams) {
        p.add("tax_level", Label(pos = int2(px(29) / 2 + 40, 46), textfn = "tax_level_text",
            font = Font.normal_black_on_light))
        p.add("dec_tax", ArrowDown(pos = int2(px(29) / 2 + 170, 38)))
        p.add("inc_tax", ArrowUp(pos = int2(px(29) / 2 + 193, 38)))
    }

    function tax_level_text() : string {
        return "{loc("#tax_rate_of")} {city().tax_percentage}%"
    }

    function on_dec_tax() {
        emit(event_finance_change_tax(value = -1))
    }

    function on_inc_tax() {
        emit(event_finance_change_tax(value = 1))
    }
}

[window(kind=building_info_window)]
struct TaxcollectorInfoWindow : TaxRateWindow {
    function config(var p : WindowParams) {
        p.first_advisor = Advisor.financial
        p.add_related(BuildingType.tax_collector)
        p.add_related(BuildingType.tax_collector_upgraded)
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(pos = int2(0, 12), size = int2(px(29), 20), text = "$\{text.0\}",
            font = Font.large_black_on_light, align = "center"))
        p.add("deben_icon", ResourceIcon(pos = int2(16, 46), resource = Resource.gold))
        self.add_tax_rate(p)
        p.add("money_text", Text(pos = int2(44, 44), wrap = px(26), font = Font.normal_black_on_light))
        p.add("warning_text", Text(pos = int2(28, 66), font = Font.normal_black_on_light))
        p.add("building_desc", Text(pos = int2(28, 86), text = "$\{text.1\}", wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("inner_panel", InnerPanel(pos = int2(16, 136), size = int2(27, 5)))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(30, 146)))
        p.add("workers_text", Text(pos = int2(55, 150), text = workers_line(), font = Font.normal_black_on_dark))
        p.add("workers_desc", Text(pos = int2(55, 165), font = Font.normal_black_on_dark, multiline = true,
            wrap = px(24)))
        p.add("first_advisor", ImageButton(pos = int2(42, -1), size = int2(28, 28), pack = Pack.general, id = 106,
            onclick_event = "show_advisor"))
        p.add("show_overlay", Button(margin = Margin(right = -64, bottom = -40), size = int2(23, 23),
            textfn = "overlay_text"))
        p.add("mothball", Button(margin = Margin(right = -90, bottom = -40), size = int2(23, 23),
            textfn = "mothball_text"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let stored = game_feature("gameplay_change_new_tax_collection_system")
        let amount = stored ? int(b.deben_storage) : int(b.tax_income_or_storage)
        w.money_text.text = "{loc(group, 2)} {amount} {loc("#debens")}"
        w.warning_text.text = b.has_road_access ? loc(group, 0) : loc("#building_no_road_access")
        w.workers_desc.text = loc(group, by_share(b.worker_percentage, fixed_array(10, 9, 8, 7, 6, 5)))
        self.setup_advisors()
    }
}

[window(kind=building_info_window)]
struct InfoWindowPalace : TaxRateWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.first_advisor = Advisor.labor
        p.second_advisor = Advisor.ratings
        p.add_related(BuildingType.village_palace)
        p.add_related(BuildingType.town_palace)
        p.add_related(BuildingType.city_palace)
        p.add("resource_img", ResourceIcon(pos = int2(16, 36), resource = Resource.gold))
        p.add("vaults_hold", Text(pos = int2(44, 43), font = Font.normal_black_on_light))
        self.add_tax_rate(p)
        p.add("warning_text", Text(pos = int2(32, 66), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
        self.add_workers_panel(p, int2(16, 136), int2(27, 4), workers_line())
        p.add("text_visit", Label(pos = int2(90, 238), font = Font.normal_black_on_light, textfn = "visit_text"))
    }

    function visit_text() : string {
        let labor = advisor_available(Advisor.labor)
        let ratings = advisor_available(Advisor.ratings)
        return labor == ratings ? "" : loc(68, labor ? 71 : 74)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.vaults_hold.text = "{loc("#palace_vaults_hold")} {int(b.tax_income_or_storage)} {loc("#debens")}"
        w.warning_text.text = b.has_road_access ? "" : loc("#building_no_road_access")
        w.workers_desc.text = employment_note(b)
        self.setup_advisors()
    }
}
