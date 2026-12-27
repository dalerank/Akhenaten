module mortuary_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowMortuary : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.mortuary)

            Text warning_text {
                pos = (28, 40)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            ResourceIcon resource_icon {
                pos = (32, 56)
                resource = Resource.linen
            }

            Text resource_stored {
                pos = (60, 60)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }
        }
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
