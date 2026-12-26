module tower_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowTower : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.first_advisor = Advisor.military
        p.add_related(BuildingType.mud_tower)
        p.add_related(BuildingType.brick_tower)
        p.add_related(BuildingType.tower)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.warning_text.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers <= 0 ? loc(group, 2)
            : b.has_figure(BuildingSlot.service) ? loc(group, 3)
            : loc(group, 4)
        )
        w.workers_desc.text = loc(group, b.worker_percentage > 0 ? 3 : 2)
        self.setup_advisors()
    }
}
