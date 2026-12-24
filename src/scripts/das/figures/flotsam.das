module flotsam

require service_walker
require figure_config

let plato_quotes = fixed_array(
    "unexamined", "cave", "wise", "courage", "knowledge", "opinion",
    "love", "justice", "music", "ignorance", "excess", "war",
    "meta"
)

[figure(type=flotsam)]
struct Flotsam : ServiceWalker {
    function config(var p : figure_flotsam_static_params) {
        p.sounds.add_quotes("flotsam_plato", plato_quotes)
        with (p) {
            animations.walk = Anim(pack = Pack.general, id = 153)
            animations.debris_a = Anim(pack = Pack.general, id = 154)
            animations.debris_b = Anim(pack = Pack.general, id = 155)
            animations.sinking = Anim(pack = Pack.general, id = 156)
            animations.special = Anim(pack = Pack.general, id = 163)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.flotsam))
            category = FigureCategory.inactive
            max_damage = 0
            max_alive = uint8(1)
            spawn_chance_pct = uint8(12)
            terrain_usage = TerrainUsage.any
        }
    }

    function phrase_key() : string {
        return "flotsam_plato_{plato_quotes[crt_random(length(plato_quotes))]}"
    }
}
