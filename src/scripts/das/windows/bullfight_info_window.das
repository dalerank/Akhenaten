module bullfight_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowBullfight : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.bullfight_school)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let pct = b.worker_percentage
        let reason = (
            b.num_workers <= 0 ? 7
            : pct >= 100 ? 2
            : pct >= 75 ? 3
            : pct >= 50 ? 4
            : pct >= 25 ? 5
            : 6
        )
        w.warning_text.text = b.has_road_access ? loc(group, reason) : loc("#building_no_road_access")
        w.workers_desc.text = loc(group, pct > 0 ? 3 : 2)
    }
}
