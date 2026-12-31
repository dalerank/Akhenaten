module missiles

require figure_config
require figure_data

struct Config {
    speed : int = 4
    flight_ticks : int = 120
    image_directions : int = 16
    bolt_image_offset : int = 32
    bolt_orientation_mult : int = 2
    default_attack : int = 10
    player_faction : int = 1
    experience_per_defense : int = 20
}

let settings = Config()

[config_table]
function missile_rules(var t : missile_rules_t) {
    t {
        speed = int16(settings.speed)
        flight_ticks = int16(settings.flight_ticks)
        max_defense = 20
        damage_base = 30
        arrow_image_offset = 16
        image_directions = int16(settings.image_directions)
        spear_image_directions = 32
        spear_orientation_mult = 4
        facing_away_penalty = 4
        single_line_bonus = 4
        mop_up_penalty = 2
        attack_timeout = 6
        docked_warship_bonus = 2
    }
}

[config_table]
function javelin_rules(var t : javelin_rules_t) {
    t {
        speed = 4
        flight_ticks = 120
        max_defense = 20
        damage_base = 20
        image_directions = 32
        orientation_mult = 4
        max_experience = 100
        attack_timeout = 6
    }
}

[figure(type=arrow)]
struct Arrow : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 6
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 12 }
                Anim shadow { pack = Pack.spr_main; id = 1; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.arrow) }
            }
        }
    }
}

[figure(type=spear)]
struct Spear : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 20
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 198; max_frames = 32 }
                Anim shadow { pack = Pack.spr_main; id = 199; max_frames = 32 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.spear) }
            }
        }
    }
}

[figure(type=javelin)]
struct Javelin : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 5
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 44; max_frames = 32 }
                Anim shadow { pack = Pack.spr_ambient; id = 43; max_frames = 32 }
                Anim tower { pack = Pack.spr_main; id = 198; max_frames = 32 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.javelin) }
            }
        }
    }
}

struct MissileData {
    attack : int8
    image_direction : int8
    shooter_id : uint16
}

[figure(type=bolt)]
struct Bolt : FigureRecord {
    d : MissileData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 100
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 16 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.bolt) }
            }
        }
    }

    function attack_value() : int {
        let attack = int(f.params().missile_attack_value)
        return attack > 0 ? attack : int(d.attack)
    }

    function experience_bonus(target : Figure) : int {
        if (int(target.faction_id) != settings.player_faction) {
            return 0
        }
        let legion & = unsafe(get_formation(int(target.formation_id)))
        return (int(legion.experience) + settings.experience_per_defense / 2) / settings.experience_per_defense
    }

    function hit(var target : Figure) {
        let defense = int(target.params().missile_defense_value) + self.experience_bonus(target)
        let damage = target.damage + target.missile_damage(self.attack_value(), defense)
        let max_damage = target.max_damage
        target.set_damage(min(damage, max_damage + 1))
        if (damage > max_damage) {
            target.kill()
            target.wait_ticks = int16(0)
            target.play_die_sound()
            var legion & = unsafe(get_formation(int(target.formation_id)))
            legion.update_morale_after_death()
        }
    }

    function create() {
        d.attack = int8(settings.default_attack)
    }

    function action() {
        f.use_cross_country = true
        f.progress_on_tile = uint8(int(f.progress_on_tile) + 1)
        if (int(f.progress_on_tile) > settings.flight_ticks) {
            f.poof()
            return
        }

        let landed = f.move_cross_country(settings.speed)
        var target = attack_target_at(f.tile)
        if (target != null) {
            self.hit(*target)
        }
        if (landed || target != null) {
            f.poof()
        }
        self.image()
    }

    function image() {
        let turn = int(f.direction) - settings.bolt_orientation_mult * view_orientation()
        let frame = (turn + settings.image_directions) % settings.image_directions
        f.main_image_id = uint16(f.first_image("walk") + settings.bolt_image_offset + frame)
    }
}
