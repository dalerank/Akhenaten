module work_camp_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowWorkCamp : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.work_camp)

            InnerPanel inner_panel {
                pos = (16, 100)
                size = (27, 3)
            }

            self.add_workers(ui)

            Text description {
                pos = (20, 156)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }
        }
    }

    function init(bid : int) {
        log_marker("window_show:info_window_work_camp")
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.warning_text.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers == 0 ? loc(group, 2)
            : b.has_figure(BuildingSlot.service) ? loc(group, worker_task(b))
            : loc(group, 3)
        )
        w.description.text = loc(group, 1)
    }
}

function worker_task(b : Building) : int {
    let destination = b.get_figure(BuildingSlot.service).destination_building
    return (
        destination == null ? 4
        : destination.is_farm ? 5
        : destination.is_monument ? 6
        : 4
    )
}
