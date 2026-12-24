module tomb_artisan_walker

require service_walker
require figure_config

[figure(type=tomb_artisan)]
struct TombArtisanWalker : ServiceWalker {
    function config(var p : figure_tomb_artisan_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.expansion_spr, id = 35, max_frames = 12)
            animations.death = Anim(pack = Pack.expansion_spr, id = 36, max_frames = 8, loop = false)
            animations.work = Anim(pack = Pack.expansion_spr, id = 38, max_frames = 6, duration = 2)
            animations.big_image = Anim(pack = Pack.expansion, id = 1, offset = 1)
            sounds.tomb_artisan_going_to_work = Sound(file = "artisan_e01.wav", text = "#tomb_artisan_going_to_work")
            sounds.tomb_artisan_decorating = Sound(file = "artisan_e02.wav", text = "#tomb_artisan_decorating")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.prefer_roads
            max_roam_length = 512
            task_search_base = uint16(30)
            task_search_rand = uint16(30)
            guild_road_radius = uint8(2)
            work_ticks = uint16(100)
        }
    }

    function phrase_key() : string {
        let going = int(f.action_state) == int(TombArtisanAction.going)
        return going ? "tomb_artisan_going_to_work" : "tomb_artisan_decorating"
    }
}
