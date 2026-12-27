module guild_info_windows

require workshop_window

[window(kind=building_info_window)]
struct CarpentersGuildInfoWindow : WorkshopWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.carpenters_guild)
        p.add("ready_prod", Text(pos = int2(32, 40), size = int2(px(27), 20), font = Font.normal_black_on_light))
        p.add("resource_amount", Text(pos = int2(60, 60), font = Font.normal_black_on_light))
    }

    function is_mothballed(b : Building) : bool {
        return resource_is_mothballed(Resource.timber)
    }

    function lacks_material(b : Building) : bool {
        return b.stored_resource(Resource.timber) < 1
    }

    function init(bid : int) {
        super.init(bid)
        let b & = get_building(bid)
        let pct = b.progress_max > 0 ? (int(b.progress) * 100) / int(b.progress_max) : 0
        w.ready_prod.text = "{loc(b.meta_text_id, 2)} {pct}% {loc(b.meta_text_id, 3)}"
        let timber = b.stored_resource(Resource.timber)
        w.resource_amount.text = "{loc(23, int(Resource.timber))}: {stored_amount(timber)}"
    }
}

[window(kind=building_info_window)]
struct StonemasonGuildInfoWindow : WorkshopWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.stonemasons_guild)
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
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.bricklayers_guild)
    }

    function is_mothballed(b : Building) : bool {
        return resource_is_mothballed(Resource.bricks)
    }

    function lacks_material(b : Building) : bool {
        return building_first_material_stored(int(b.id)) < 100
    }
}
