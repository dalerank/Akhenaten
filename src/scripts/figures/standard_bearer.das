module standard_bearer

require figure_config

[figure(type=standard_bearer)]
struct StandardBearer : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            is_soldier = true
            category = FigureCategory.inactive
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 45; max_frames = 12 }
                Anim pole { pack = Pack.general; id = 54; max_frames = 21 }
                Anim flag_infantry { pack = Pack.general; id = 126; max_frames = 9; duration = 6 }
                Anim flag_archers { pack = Pack.general; id = 126; offset = 10; max_frames = 9; duration = 6 }
                Anim flag_chariots { pack = Pack.general; id = 126; offset = 20; max_frames = 9; duration = 6 }
                Anim sign { pack = Pack.general; id = 3 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.standard_bearer) }
            }
        }
    }
}
