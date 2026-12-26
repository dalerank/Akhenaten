module mortuary_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowMortuary : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.mortuary)
        p.add("warning_text", Text(pos = int2(28, 40), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
        p.add("resource_icon", ResourceIcon(pos = int2(32, 56), resource = Resource.linen))
        p.add("resource_stored", Text(pos = int2(60, 60), size = int2(px(27), 20),
            font = Font.normal_black_on_light))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let linen = building_first_material_stored(bid)
        w.warning_text.text = loc(group, 1)
        w.resource_icon.resource = Resource.linen
        w.resource_stored.text = "{loc(group, 7)} {linen}"
        w.workers_desc.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : loc(group, b.num_workers <= 0 ? 4 : linen < 100 ? 2 : 3)
        )
    }
}
