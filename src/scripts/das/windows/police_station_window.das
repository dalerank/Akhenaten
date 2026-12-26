module police_station_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowPoliceStation : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.police_station)
        p.add("inner_panel", InnerPanel(pos = int2(16, 136), size = int2(27, 4)))
        self.add_workers(p)
        p.add("weapon_icon", ResourceIcon(pos = int2(32, 205), resource = Resource.weapons))
        p.add("weapon_stored", Text(pos = int2(55, 210), size = int2(px(27), 20), font = Font.normal_black_on_light))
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
