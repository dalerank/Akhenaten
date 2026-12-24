module frog

require service_walker
require figure_config

let frog_jokes = fixed_array(
    "ribbit", "plague", "pad", "pharaoh", "flies", "happy",
    "croak", "swarm", "happiness", "nile", "amphibious", "meta"
)

[figure(type=frog)]
struct Frog : ServiceWalker {
    function config(var p : figure_frog_static_params) {
        p.sounds.add_quotes("frog_joke", frog_jokes)
        with (p) {
            animations.walk = Anim(pack = Pack.expansion_spr, id = 22, max_frames = 9)
            animations.death = Anim(pack = Pack.expansion_spr, id = 25, max_frames = 6, loop = false)
            animations.big_image = Anim(pack = Pack.expansion, id = 1, offset = 6)
            animations.icon = Anim(pack = Pack.expansion, id = 32)
            category = FigureCategory.inactive
            max_damage = 10
            attack_value = 0
            terrain_usage = TerrainUsage.amphibia
            house_chance = uint8(50)
            people_percent = uint8(65)
            max_start_delay = uint16(150)
            road_radius = uint8(2)
            move_chance = uint8(50)
            ticks_per_amount = uint16(816)
            happiness_loss = uint8(15)
            ptah_curse_amount = uint8(6)
        }
    }

    function phrase_key() : string {
        return "frog_joke_{frog_jokes[crt_random(length(frog_jokes))]}"
    }
}
