module milacademy_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowMilacademy : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.first_advisor = Advisor.military
        p.add_related(BuildingType.military_academy)
        p.add_related(BuildingType.military_academy_2)
        p.add_related(BuildingType.military_academy_3)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.warning_text.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers < 1 ? loc(group, 2)
            : b.num_workers >= int(b.max_workers) ? loc(group, 3)
            : loc(group, 0)
        )
        w.workers_desc.text = loc(group, b.worker_percentage > 0 ? 1 : 3)
        self.setup_advisors()
    }
}
