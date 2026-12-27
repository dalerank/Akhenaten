module gatehouse_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowGatehouse : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            first_advisor = Advisor.military
            ui.add_related(BuildingType.mud_gatehouse)
            ui.add_related(BuildingType.brick_gatehouse)
            ui.add_related(BuildingType.gatehouse)
            ui.add_related(BuildingType.decorative_gatehouse)

            Text description {
                pos = (32, 114)
                wrap = px(25)
                font = Font.normal_black_on_light
                multiline = true
            }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.element(int(b.max_workers) > 0 ? "workers_desc" : "description").text = loc(b.meta_text_id, 1)
        self.setup_advisors()
    }
}
