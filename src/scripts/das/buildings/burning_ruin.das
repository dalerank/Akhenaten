module burning_ruin

require building_base
require building_config

struct Config {
    fires : int = 4
    images_per_fire : int = 9
}

let settings = Config()

[building(type=burning_ruin)]
struct BurningRuin : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            city_sound = "burning_ruin"
            building_size = 1
            fire_proof = true
            damage_proof = true
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            flags.draw_normal_anim = true
        }
        for (i in range(settings.fires)) {
            let first = i * settings.images_per_fire
            fill(p.animations.add("base{i}"), Anim(pack = Pack.terrain, id = 36, offset = first))
            fill(p.animations.add("fire{i}"), Anim(pack = Pack.terrain, id = 36, offset = first + 1, max_frames = 8, duration = 2))
        }
        p.burning_ruin().fire_animations = settings.fires
    }
}
