module hunting_lodge_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowHuntingLodge : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.hunting_lodge)

            OuterPanel background { size = (29, 20) }

            ResourceIcon resource {
                pos = (10, 10)
                resource = Resource.gamemeat
            }

            Text resource_amount {
                pos = (62, 188)
                font = Font.normal_black_on_light
            }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let meat = b.stored_resource(Resource.gamemeat)
        w.warning_text.text = loc(
            !b.has_road_access ? "#building_no_road_access"
            : b.num_workers <= 0 ? "#hunting_lodge_no_workers"
            : resource_is_mothballed(Resource.gamemeat) ? "#hunting_lodge_mothballed"
            : meat <= 0 ? "#hunting_lodge_hunters_seeking"
            : "#hunting_lodge_info"
        )
        w.workers_desc.text = loc(by_share(b.worker_percentage, fixed_array(
            "#hunting_lodge_workers_hardly",
            "#hunting_lodge_workers_few",
            "#hunting_lodge_workers_understaffed",
            "#hunting_lodge_workers_below_max",
            "#hunting_lodge_workers_full"
        )))
        w.resource_amount.text = "{loc("#hunting_lodge_stored_meat")} {meat}"
    }
}
