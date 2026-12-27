module courthouse_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowCourthouse : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.courthouse)

            Text vaults_hold {
                pos = (44, 54)
                font = Font.normal_black_on_light
            }

            Text state {
                margin = Margin(left = 20, bottom = -80)
                font = Font.normal_black_on_dark
            }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.workers_desc.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers <= 0 ? loc(group, 2)
            : loc(group, by_share(b.worker_percentage, fixed_array(4, 5, 6)))
        )
        w.state.text = (
            b.num_workers <= 0 ? loc(58, 51)
            : loc(group, b.has_figure(BuildingSlot.service) ? 7 : 8)
        )
        w.warning_text.text = loc(group, 1)
    }
}
