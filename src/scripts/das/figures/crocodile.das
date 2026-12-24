module crocodile

require figure_config
require prey

[figure(type=crocodile)]
struct Crocodile : FigureRecord {
    function config(var p : figure_crocodile_static_params) {
        with (p) {
            herd_size = uint8(1)
            animations.walk = Anim(pack = Pack.spr_main, id = 23, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 24, max_frames = 8, duration = 3, loop = false)
            animations.bubbles = Anim(pack = Pack.spr_ambient, id = 11, max_frames = 23, duration = 1, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 25, max_frames = 6)
            animations.swim = Anim(pack = Pack.spr_main, id = 26, max_frames = 11)
            animations.idle = Anim(pack = Pack.spr_main, id = 23, max_frames = 1, loop = false)
            animations.swim_idle = Anim(pack = Pack.spr_main, id = 27, max_frames = 11)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.crocodile))
            category = FigureCategory.hostile
            max_damage = 200
            attack_value = 7
            terrain_usage = TerrainUsage.amphibia
            speed_mult = uint8(1)
            rest_base_ticks = uint16(250)
            rest_random_ticks = uint16(100)
            no_tile_wait_ticks = uint16(100)
            dying_ticks = uint16(500)
            hunt_delay = uint16(50)
            hunt_radius = uint16(2)
            chase_ticks_per_ring = uint16(18)
            water_chance_idle = uint8(50)
            water_chance_in_water = uint8(90)
            water_chance_other = uint8(25)
        }
        p.forbidden_prey.add_boats()
    }
}
