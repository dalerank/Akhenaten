module locust

require figure_config

[figure(type=locust)]
struct Locust : FigureRecord {
    function config(var p : figure_locust_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.expansion_spr, id = 30, max_frames = 6)
            animations.eating = Anim(pack = Pack.expansion_spr, id = 32, max_frames = 6)
            animations.big_image = Anim(pack = Pack.expansion, id = 1, offset = 7)
            category = FigureCategory.inactive
            max_damage = 10
            attack_value = 0
            terrain_usage = TerrainUsage.anywhere
            countdown_after_plague = 2632
            countdown_fly_off = 1000
            months_before_flood = uint8(2)
            locusts_per_farm = uint8(9)
            square_side = uint8(3)
            max_start_delay = uint16(300)
            happiness_loss = uint8(15)
        }
    }
}
