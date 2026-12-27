module burning_ruin

require building_base
require building_config

struct Config {
    fires : int = 4
    images_per_fire : int = 9
    burn_days : int = 32
    random_burned_days : int = 8
    spread_days : int = 8
    spread_days_desert : int = 4
    spread_odds : int = 4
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
    }

    function burned_days() : int {
        return settings.burn_days + 1 - int(b.fire_duration)
    }

    function on_create(orientation : int) {
        b.base_on_create(orientation)
        let burned = int(b.map_random_7bit) % settings.random_burned_days + 1
        b.fire_duration = int16(settings.burn_days + 1 - burned)
        let fire = b.tile.random % settings.fires
        b.set_animation("fire{fire}")
        b.stand_on_map("base{fire}")
    }

    function on_tick(refresh_only : int) {
        b.base_on_tick(refresh_only)
        if (b.state != BuildingState.rubble && int(b.fire_duration) <= 0) {
            b.fall_to_rubble()
        }
    }

    function update_animation() {
        b.play_animation = int(b.fire_duration) > 0
    }

    function spreads_today() : bool {
        let spread_days = scenario_climate() == CLIMATE_DESERT ? settings.spread_days_desert : settings.spread_days
        if (b.has_plague || self.burned_days() % spread_days != 0) {
            return false
        }
        random_next()
        return int(b.map_random_7bit) % settings.spread_odds == random_short() % settings.spread_odds
    }

    function spread() : bool {
        for (turn in fixed_array(0, -1, 1)) {
            let direction = (fire_spread_direction() + turn + 8) % 8
            var next = b.tile.neighbour(direction).building
            if (next != null && next.catches_fire) {
                next.burn_down()
                return true
            }
        }
        return false
    }

    function update() : bool {
        if (b.state == BuildingState.rubble || int(b.fire_duration) < 0) {
            return true
        }
        b.fire_duration = int16(int(b.fire_duration) - 1)
        if (int(b.fire_duration) <= 0) {
            disable_undo()
            b.fall_to_rubble()
            return true
        }
        return self.spreads_today() && self.spread()
    }
}

[script_call]
function burning_ruin_update(id : int) : bool {
    var ruin = BurningRuin(b = building_at(id))
    return ruin.b != null && ruin.update()
}
