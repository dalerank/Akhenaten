module police_station_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowPoliceStation : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.police_station)

            InnerPanel inner_panel {
                pos = (16, 136)
                size = (27, 4)
            }

            self.add_workers(ui)

            ResourceIcon weapon_icon {
                pos = (32, 205)
                resource = Resource.weapons
            }

            Text weapon_stored {
                pos = (55, 210)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.warning_text.text = walker_state(b)
        let weapons = game_feature("gameplay_change_police_weapons")
        w.weapon_icon.enabled = weapons
        w.weapon_stored.enabled = weapons
        w.weapon_stored.text = "{b.stored_resource(Resource.weapons)}"
    }
}
