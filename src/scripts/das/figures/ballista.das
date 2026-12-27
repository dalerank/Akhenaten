module ballista

require figure_config

[config_table]
function ballista_rules(var t : ballista_rules_t) {
    t {
        search_ticks = 20
        aim_ticks = 10
        reload_ticks = 23
    }
}

[figure(type=ballista)]
struct Ballista : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 100
            missile_delay = 100
            missile_range = 15
            terrain_usage = TerrainUsage.walls

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 17; max_frames = 8 }
                Anim fire { pack = Pack.spr_ambient; id = 19; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.ballista) }
            }
        }
    }
}
