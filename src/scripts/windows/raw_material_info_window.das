module raw_material_info_window

require workshop_window

[window(kind=building_info_window)]
struct InfoWindowRawMaterial : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            first_advisor = Advisor.labor
            ui.add_related(BuildingType.stone_quarry)
            ui.add_related(BuildingType.limestone_quarry)
            ui.add_related(BuildingType.wood_cutters)
            ui.add_related(BuildingType.clay_pit)
            ui.add_related(BuildingType.gold_mine)
            ui.add_related(BuildingType.gemstone_mine)
            ui.add_related(BuildingType.reed_gatherer)
            ui.add_related(BuildingType.granite_quarry)
            ui.add_related(BuildingType.copper_mine)
            ui.add_related(BuildingType.sandstone_quarry)

            ResourceIcon resource_img {
                pos = (14, 14)
                prop = "$\{building.output_resource\}"
            }

            Text progress_desc {
                pos = (32, 44)
                font = Font.normal_black_on_light
            }

            Text warning_desc {
                pos = (32, 66)
                text = "$\{text.1\}"
                font = Font.normal_black_on_light
                wrap = px(27)
                multiline = true
            }

            self.add_workers_panel(ui, int2(16, 140), int2(27, 5), workers_line(" "))
        }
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
