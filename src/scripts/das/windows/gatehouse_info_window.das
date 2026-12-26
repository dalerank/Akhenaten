module gatehouse_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowGatehouse : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.first_advisor = Advisor.military
        p.add_related(BuildingType.mud_gatehouse)
        p.add_related(BuildingType.brick_gatehouse)
        p.add_related(BuildingType.gatehouse)
        p.add_related(BuildingType.decorative_gatehouse)
        p.add("description", Text(pos = int2(32, 114), wrap = px(25), font = Font.normal_black_on_light,
            multiline = true))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.element(int(b.max_workers) > 0 ? "workers_desc" : "description").text = loc(b.meta_text_id, 1)
        self.setup_advisors()
    }
}
