module standard_bearer

require figure_config

[figure(type=standard_bearer)]
struct StandardBearer : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 45, max_frames = 12)
            animations.pole = Anim(pack = Pack.general, id = 54, max_frames = 21)
            animations.flag_infantry = Anim(pack = Pack.general, id = 126, max_frames = 9, duration = 6)
            animations.flag_archers = Anim(pack = Pack.general, id = 126, offset = 10, max_frames = 9, duration = 6)
            animations.flag_chariots = Anim(pack = Pack.general, id = 126, offset = 20, max_frames = 9, duration = 6)
            animations.sign = Anim(pack = Pack.general, id = 3)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.standard_bearer))
            is_soldier = true
            category = FigureCategory.inactive
            terrain_usage = TerrainUsage.any
        }
    }
}
