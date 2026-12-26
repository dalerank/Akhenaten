module raw_material_info_window

require workshop_window

[window(kind=building_info_window)]
struct InfoWindowRawMaterial : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.first_advisor = Advisor.labor
        p.add_related(BuildingType.stone_quarry)
        p.add_related(BuildingType.limestone_quarry)
        p.add_related(BuildingType.wood_cutters)
        p.add_related(BuildingType.clay_pit)
        p.add_related(BuildingType.gold_mine)
        p.add_related(BuildingType.gemstone_mine)
        p.add_related(BuildingType.reed_gatherer)
        p.add_related(BuildingType.granite_quarry)
        p.add_related(BuildingType.copper_mine)
        p.add_related(BuildingType.sandstone_quarry)
        p.add("resource_img", ResourceIcon(pos = int2(14, 14), prop = "$\{building.output_resource\}"))
        p.add("progress_desc", Text(pos = int2(32, 44), font = Font.normal_black_on_light))
        p.add("warning_desc", Text(pos = int2(32, 66), text = "$\{text.1\}", font = Font.normal_black_on_light,
            wrap = px(27), multiline = true))
        self.add_workers_panel(p, int2(16, 140), int2(27, 5), workers_line(" "))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.progress_desc.text = industry_progress(b, " %")
        w.workers_desc.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers <= 0 ? loc(group, 5)
            : loc(group, by_share(b.worker_percentage, fixed_array(9, 8, 7, 6)))
        )
        self.setup_advisors()
    }
}
