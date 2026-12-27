module native

require figure_config

[figure(type=indigenous_native)]
struct Native : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.native
            max_damage = 10
            max_roam_length = 800
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.enemy_barbarian; id = 3; max_frames = 12 }
                Anim death { pack = Pack.enemy_barbarian; id = 4; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_barbarian; id = 5; max_frames = 12; loop = false }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.indigenous_native) }
            }
        }
    }
}

[figure(type=native_trader)]
struct NativeTrader : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.native
            max_damage = 10

            animations {
                Anim walk { pack = Pack.spr_main; id = 45; max_frames = 12 }
                Anim body { pack = Pack.spr_main; id = 43 }
                Anim corpse { pack = Pack.spr_main; id = 44 }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
            }
        }
    }
}
