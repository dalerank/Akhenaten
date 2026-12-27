module health_info_window

require building_info_window

[window(kind=building_info_window)]
struct HealthInfoWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            first_advisor = Advisor.health
            ui.add_related(BuildingType.apothecary)
            ui.add_related(BuildingType.physician)
            ui.add_related(BuildingType.dentist)
            ui.add_related(BuildingType.mortuary)
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.warning_text.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.has_figure(BuildingSlot.service) ? loc(group, 1)
            : b.num_workers <= 0 ? loc(group, 2)
            : loc(group, 6)
        )
        w.workers_desc.text = loc(group, b.worker_percentage > 0 ? 3 : 2)
        self.setup_advisors()
    }
}
