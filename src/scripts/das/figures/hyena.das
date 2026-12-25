module hyena

require figure_config
require prey

[figure(type=hyena)]
struct Hyena : FigureRecord {
    function config(var p : figure_hyena_static_params) {
        with (p) {
            herd_size = uint8(7)
            animations.walk = Anim(pack = Pack.spr_main, id = 161, max_frames = 12)
            animations.attack = Anim(pack = Pack.spr_main, id = 162, max_frames = 6)
            animations.death = Anim(pack = Pack.spr_main, id = 163, max_frames = 8, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.spr_main, id = 164, max_frames = 6)
            animations.eating = Anim(pack = Pack.spr_main, id = 165, max_frames = 6)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.hyena))
            category = FigureCategory.hostile
            max_damage = 100
            attack_value = 6
            missile_defense_value = int8(0)
            terrain_usage = TerrainUsage.animal
            speed_mult = uint8(1)
            rest_base_ticks = uint16(150)
            rest_random_ticks = uint16(100)
            no_tile_wait_ticks = uint16(100)
            dying_ticks = uint16(500)
            hunt_delay = uint16(16)
            hunt_radius = uint16(10)
            chase_ticks_per_ring = uint16(18)
            prowl_speed_factor = uint8(2)
        }
        p.forbidden_prey.add_boats()
    }
}
