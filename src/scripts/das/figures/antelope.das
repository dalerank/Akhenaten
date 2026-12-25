module antelope

require figure_config

[figure(type=antelope)]
struct Antelope : FigureRecord {
    function config(var p : figure_antelope_static_params) {
        with (p) {
            herd_size = uint8(7)
            animations.walk = Anim(pack = Pack.spr_ambient, id = 30, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_ambient, id = 31, max_frames = 8, duration = 3, loop = false)
            animations.attack = Anim(pack = Pack.spr_ambient, id = 32, max_frames = 7)
            animations.eating = Anim(pack = Pack.spr_ambient, id = 33, max_frames = 8)
            animations.idle = Anim(pack = Pack.spr_ambient, id = 34, max_frames = 8)
            animations.run = Anim(pack = Pack.spr_ambient, id = 35, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.antelope))
            category = FigureCategory.animal
            max_damage = 100
            terrain_usage = TerrainUsage.animal
            speed_mult = uint8(1)
            scared_ticks = uint8(128)
            rest_base_ticks = uint16(150)
            rest_random_ticks = uint16(150)
            no_tile_wait_ticks = uint16(100)
            dying_ticks = uint16(500)
            alert_ticks = uint16(20)
        }
    }
}
