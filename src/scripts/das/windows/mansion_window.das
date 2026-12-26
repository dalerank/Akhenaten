module mansion_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowMansion : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.first_advisor = Advisor.kingdom
        p.add_related(BuildingType.personal_mansion)
        p.add_related(BuildingType.family_mansion)
        p.add_related(BuildingType.dynasty_mansion)
        p.add("background", OuterPanel(size = int2(29, 20)))
        p.add("title", Text(pos = int2(0, 16), text = "$\{building.name\}", size = int2(px(29), 20),
            font = Font.large_black_on_light, align = "center"))
        p.add("change_salary", Button(textfn = "salary_text", margin = Margin(centerx = -200, top = 70),
            size = int2(400, 30), font = Font.normal_black_on_dark))
        p.add("resource_img", ResourceIcon(pos = int2(16, 44), resource = Resource.gold))
        p.add("savings_hold", Text(pos = int2(44, 44), font = Font.normal_black_on_light))
        p.add("warning_text", Text(pos = int2(32, 106), text = "$\{text.1\}", wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("salary_info", Text(pos = int2(32, 150), text = "$\{text.5\}", font = Font.normal_black_on_light,
            wrap = px(25), multiline = true))
        p.add("first_advisor", ImageButton(pos = int2(40, -1), size = int2(28, 28), pack = Pack.general, id = 106,
            onclick_event = "show_advisor"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }

    function salary_text() : string {
        return "{loc(52, player_salary_rank() + 4)} {player_salary_amount()} {loc(52, 3)}"
    }

    function on_change_salary() {
        emit(event_show_window(id = "set_salary_window_mansion"))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.warning_text.text = b.has_road_access ? "" : loc("#building_no_road_access")
        w.change_salary.readonly = city().mission_won
        w.savings_hold.text = "{loc(b.meta_text_id, 2)} {int(b.tax_income_or_storage)} Db"
        self.setup_advisors()
    }
}
