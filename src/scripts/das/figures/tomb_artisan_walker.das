module tomb_artisan_walker

require service_walker
require figure_config

[figure(type=tomb_artisan)]
struct TombArtisanWalker : ServiceWalker {
    function config(var p : figure_tomb_artisan_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.prefer_roads
            max_roam_length = 512

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 35; max_frames = 12 }
                Anim death { pack = Pack.expansion_spr; id = 36; max_frames = 8; loop = false }
                Anim work { pack = Pack.expansion_spr; id = 38; max_frames = 6; duration = 2 }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 1 }
            }

            sounds {
                Sound tomb_artisan_going_to_work { file = "artisan_e01.wav"; text = "#tomb_artisan_going_to_work" }
                Sound tomb_artisan_decorating { file = "artisan_e02.wav"; text = "#tomb_artisan_decorating" }
            }

            task_search_base = 30
            task_search_rand = 30
            guild_road_radius = 2
            work_ticks = 100
        }
    }

    function phrase_key() : string {
        let going = int(f.action_state) == int(TombArtisanAction.going)
        return going ? "tomb_artisan_going_to_work" : "tomb_artisan_decorating"
    }
}
