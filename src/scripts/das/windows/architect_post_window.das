module architect_post_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowArchitectPost : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.architect_post)
        p.add("inner_panel", InnerPanel(pos = int2(16, 136), size = int2(27, 4)))
        self.add_workers(p)
    }

    function init(bid : int) {
        w.warning_text.text = walker_state(get_building(bid))
    }
}
