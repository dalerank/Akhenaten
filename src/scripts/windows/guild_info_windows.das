module guild_info_windows

require workshop_window

[window(kind=building_info_window)]
struct CarpentersGuildInfoWindow : WorkshopWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.carpenters_guild)
    }

    function is_mothballed(b : Building) : bool {
        return resource_is_mothballed(Resource.timber)
    }
}

[window(kind=building_info_window)]
struct StonemasonGuildInfoWindow : WorkshopWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.stonemasons_guild)
    }

    function is_mothballed(b : Building) : bool {
        return resource_is_mothballed(Resource.bricks)
    }

    function init(bid : int) {
        log_marker("window_show:stonemason_guild_info_window")
        super.init(bid)
    }
}

[window(kind=building_info_window)]
struct BricklayersGuildInfoWindow : WorkshopWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.bricklayers_guild)
    }

    function is_mothballed(b : Building) : bool {
        return resource_is_mothballed(Resource.bricks)
    }

    function lacks_material(b : Building) : bool {
        return building_first_material_stored(int(b.id)) < 100
    }
}
