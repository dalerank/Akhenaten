module missiles

require figure_config
require figure_data

struct Config {
    speed : int = 4
    flight_ticks : int = 120
    default_attack : int = 10
    attack_timeout : int = 6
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
        spear_image_directions = 32
        spear_orientation_mult = 4
        facing_away_penalty = 4
        single_line_bonus = 4
        mop_up_penalty = 2
        attack_timeout = int16(settings.attack_timeout)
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

struct MissileData {
    attack : int8
    image_direction : int8
    shooter_id : uint16
}

struct Missile : FigureRecord {
    d : MissileData?

    function strike() : bool {
        return false
    }

    function attack_value() : int {
        let attack = int(f.params().missile_attack_value)
        return attack > 0 ? attack : int(d.attack)
    }

    function defense_of(target : Figure) : int {
        let defense = int(target.params().missile_defense_value)
        if (int(target.faction_id) != settings.player_faction) {
            return defense
        }
        let legion & = unsafe(get_formation(int(target.formation_id)))
        return defense + (int(legion.experience) + settings.experience_per_defense / 2) / settings.experience_per_defense
    }

    function wound(var target : Figure; damage : int; dies : bool) {
        target.set_damage(dies ? target.max_damage + 1 : damage)
        if (dies) {
            target.kill()
            target.wait_ticks = int16(0)
            target.play_die_sound()
        }
    }

    function lose_morale(formation : int) {
        var legion & = unsafe(get_formation(formation))
        legion.update_morale_after_death()
    }

    function remember_shooter(formation : int) {
        if (formation != 0) {
            let shooter & = unsafe(get_figure(int(d.shooter_id)))
            var legion & = unsafe(get_formation(formation))
            legion.missile_attack_timeout = int16(settings.attack_timeout)
            legion.missile_attack_formation_id = shooter.formation_id
        }
    }

    function fly() {
        let step = f.fly_cross_country(settings.speed, settings.flight_ticks)
        if (step == FlightStep.flying) {
            return
        }
        if (step == FlightStep.expired || self.strike() || step == FlightStep.landed) {
            f.poof()
        }
    }

    function create() {
        d.attack = int8(settings.default_attack)
    }
}

[figure(type=arrow)]
struct Arrow : Missile {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 6
            terrain_usage = TerrainUsage.any
            image_directions = 16
            image_offset = 16

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 12 }
                Anim shadow { pack = Pack.spr_main; id = 1; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.arrow) }
            }
        }
    }

    function strike() : bool {
        var target = city_target_at(f.tile)
        if (target == null) {
            return false
        }
        let formation = int(target.formation_id)
        let damage = target.damage + (*target).missile_damage(self.attack_value(), self.defense_of(*target))
        let dies = damage > target.max_damage
        self.wound(*target, int(uint8(damage)), dies)
        if (dies) {
            self.lose_morale(formation)
        }
        self.remember_shooter(formation)
        return true
    }

    function action() {
        self.fly()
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

[figure(type=bolt)]
struct Bolt : Missile {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 100
            terrain_usage = TerrainUsage.any
            image_directions = 16
            image_offset = 32

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 16 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.bolt) }
            }
        }
    }

    function strike() : bool {
        var target = attack_target_at(f.tile)
        if (target == null) {
            return false
        }
        let damage = target.damage + (*target).missile_damage(self.attack_value(), self.defense_of(*target))
        let dies = damage > target.max_damage
        self.wound(*target, damage, dies)
        if (dies) {
            self.lose_morale(int(target.formation_id))
        }
        return true
    }

    function action() {
        self.fly()
        f.set_default_image()
    }
}
