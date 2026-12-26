module infrastructure_window

require building_info_window

[window(kind=building_info_window)]
struct InfrastructureCommonInfoWindow : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.firehouse)
        p.add("background", OuterPanel(size = int2(29, 20)))
        p.add("inner_panel", InnerPanel(pos = int2(16, 136), size = int2(27, 4)))
        self.add_workers(p)
        p.add("description", Text(pos = int2(20, 210), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.warning_text.text = walker_state(b)
        w.description.text = loc(b.meta_text_id, 1)
    }
}
