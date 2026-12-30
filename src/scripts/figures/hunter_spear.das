module hunter_spear

require figure_config

[config_table]
function hunter_spear_rules(var t : hunter_spear_rules_t) {
    t {
        speed = 3
        flight_ticks = 104
        image_directions = 32
        orientation_mult = 4
    }
}

[figure(type=hunter_spear)]
struct HunterSpear : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 6
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 44; max_frames = 32 }
                Anim shadow { pack = Pack.spr_ambient; id = 43; max_frames = 32 }
                Anim central { pack = Pack.spr_main; id = 50; max_frames = 5 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.hunter_spear) }
            }
        }
    }
}

[figure(type=antelope_hunter_javelin)]
struct AntelopeHunterJavelin : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 6
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 44; max_frames = 12 }
                Anim shadow { pack = Pack.spr_ambient; id = 43; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.hunter_spear) }
            }
        }
    }
}
