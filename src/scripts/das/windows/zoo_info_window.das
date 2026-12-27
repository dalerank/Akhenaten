module zoo_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowZoo : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.zoo)

            Text advice {
                pos = (36, 164)
                wrap = 400
                font = Font.normal_black_on_dark
                multiline = true
            }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let meat = b.stored_resource(Resource.gamemeat)
        let straw = b.stored_resource(Resource.straw)
        w.warning_text.text = loc(
            !b.has_road_access ? "#building_no_road_access"
            : b.num_workers <= 0 ? "#zoo_info_no_workers"
            : meat <= 0 ? "#zoo_info_needs_meat"
            : straw <= 0 ? "#zoo_info_needs_straw"
            : "#zoo_info_ok"
        )
        w.workers_desc.text = employment_note(b)
        w.advice.text = "{loc("#zoo_info_game_meat")} {meat}  {loc("#zoo_info_straw")} {straw}"
    }
}
