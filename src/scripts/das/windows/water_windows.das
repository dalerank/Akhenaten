module water_windows

require building_info_window

struct WaterBuildingWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)

            Text warning_text {
                pos = (32, 46)
                wrap = px(26)
                font = Font.normal_black_on_light
                multiline = true
            }
        }
    }
}

[window(kind=building_info_window)]
struct InfoWindowWaterSupply : WaterBuildingWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.water_supply)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let road = b.has_road_access
        w.warning_text.text = road ? loc(group, 1) : loc("#building_no_road_access")
        w.workers_desc.text = loc(group, road ? by_share(b.worker_percentage, fixed_array(7, 5, 4, 3, 2)) : 0)
        w.workers_text.text = "{b.num_workers} {loc(8, 12)} ({int(b.max_workers)} {loc(69, 0)})"
    }
}

[window(kind=building_info_window)]
struct InfoWindowWaterLift : WaterBuildingWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.water_lift)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        if (b.has_road_access) {
            let state = b.num_workers == 0 ? 9 : b.has_figure(BuildingSlot.service) ? 2 : 3
            w.warning_text.text = "{loc(group, 1)} {loc(group, state)}"
        } else {
            w.warning_text.text = loc("#building_no_road_access")
        }
        w.workers_desc.text = loc(group, by_share(b.worker_percentage, fixed_array(4, 5, 6, 7)))
    }
}
