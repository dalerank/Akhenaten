module birds

require figure_config

[figure(type=birds)]
struct Birds : FigureRecord {
    function config(var p : figure_birds_static_params) {
        with (p) {
            herd_size = uint8(7)
            animations.walk = Anim(pack = Pack.spr_main, id = 114, max_frames = 25)
            animations.death = Anim(pack = Pack.spr_main, id = 115, max_frames = 25, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.birds))
            category = FigureCategory.animal
            max_damage = 100
            terrain_usage = TerrainUsage.animal
            speed_mult = uint8(1)
            scared_ticks = uint8(128)
            rest_base_ticks = uint16(150)
            rest_random_ticks = uint16(150)
            no_tile_wait_ticks = uint16(100)
            dying_ticks = uint16(500)
        }
    }
}
