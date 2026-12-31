module missiles

require figure_config
require figure_data
require walker_actions

struct Config {
    speed : int = 4
    flight_ticks : int = 120
    default_attack : int = 10
    attack_timeout : int = 6
    player_faction : int = 1
    experience_per_defense : int = 20
    docked_warship_defense : int = 2
    javelin_max_defense : int = 20
    javelin_damage_base : int = 20
    javelin_max_experience : int = 100
}

let settings = Config()

let no_experience_from = fixed_array(
    FigureType.crocodile, FigureType.hyena, FigureType.hippo, FigureType.asp, FigureType.lion, FigureType.scorpion,
    FigureType.birds, FigureType.ostrich, FigureType.antelope, FigureType.robber
)

[config_table]
function missile_rules(var t : missile_rules_t) {
    t {
        max_defense = 20
        damage_base = 30
        facing_away_penalty = 4
        single_line_bonus = 4
        mop_up_penalty = 2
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

    function attack_of(shooter : Figure) : int {
        let attack = int(shooter.params().missile_attack_value)
        return attack > 0 ? attack : int(d.attack)
    }

    function experience_bonus(target : Figure) : int {
        if (int(target.faction_id) != settings.player_faction) {
            return 0
        }
        let legion & = unsafe(get_formation(int(target.formation_id)))
        return (int(legion.experience) + settings.experience_per_defense / 2) / settings.experience_per_defense
    }

    function damage_to(var target : Figure; attack, bonus : int) : int {
        let defense = int(target.params().missile_defense_value) + bonus
        return target.damage + target.missile_damage(attack, defense)
    }

    function die(var target : Figure) {
        target.kill()
        target.wait_ticks = int16(0)
        target.play_die_sound()
    }

    function wound(var target : Figure; damage : int; dies : bool) {
        target.set_damage(dies ? target.max_damage + 1 : damage)
        if (dies) {
            self.die(target)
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

    function flight(step : int) {
        if (self.strike() || step != int(FlightStep.crossing)) {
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
            flight_speed = settings.speed
            flight_ticks = settings.flight_ticks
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
        let damage = self.damage_to(*target, self.attack_of(*f), self.experience_bonus(*target))
        let dies = damage > target.max_damage
        self.wound(*target, int(uint8(damage)), dies)
        if (dies) {
            self.lose_morale(formation)
        }
        self.remember_shooter(formation)
        return true
    }
}

[figure(type=spear)]
struct Spear : Missile {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 20
            terrain_usage = TerrainUsage.any
            flight_speed = settings.speed
            flight_ticks = settings.flight_ticks
            image_directions = 32
            image_shadow = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 198; max_frames = 32 }
                Anim shadow { pack = Pack.spr_main; id = 199; max_frames = 32 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.spear) }
            }
        }
    }

    function is_ship(target : Figure) : bool {
        let kind = target.figure_type
        return kind == FigureType.warship || kind == FigureType.transport_ship || kind == FigureType.fishing_boat
    }

    function defense_bonus(target : Figure) : int {
        if (target.is_soldier) {
            return self.experience_bonus(target)
        }
        let docked = (target.figure_type == FigureType.warship && int(target.faction_id) == settings.player_faction
            && int(target.action_state) == int(WarshipAction.docked))
        return docked ? settings.docked_warship_defense : 0
    }

    function strike_ship(var ship : Figure) {
        let shooter & = unsafe(get_figure(int(d.shooter_id)))
        if (shooter.alive) {
            let damage = self.damage_to(ship, self.attack_of(shooter), self.defense_bonus(ship))
            self.wound(ship, damage, damage >= ship.max_damage)
        }
    }

    function strike_walker(var target : Figure) {
        let formation = int(target.formation_id)
        let damage = self.damage_to(target, self.attack_of(*f), self.defense_bonus(target))
        let dies = damage > target.max_damage
        self.wound(target, damage, dies)
        if (dies && formation != 0) {
            self.lose_morale(formation)
        }
        self.remember_shooter(formation)
    }

    function strike() : bool {
        var target = city_target_at(f.tile)
        if (target == null) {
            return false
        }
        if (self.is_ship(*target)) {
            self.strike_ship(*target)
        } else {
            self.strike_walker(*target)
        }
        return true
    }
}

[figure(type=javelin)]
struct Javelin : Missile {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 5
            terrain_usage = TerrainUsage.any
            flight_speed = settings.speed
            flight_ticks = settings.flight_ticks
            image_directions = 32
            image_shadow = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 32 }
                Anim shadow { pack = Pack.spr_main; id = 1; max_frames = 32 }
                Anim tower { pack = Pack.spr_ambient; id = 44; max_frames = 32 }
                Anim tower_shadow { pack = Pack.spr_ambient; id = 43; max_frames = 32 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.javelin) }
            }
        }
    }

    function attack_by(shooter : Figure) : int {
        let kind = shooter.figure_type
        if (kind == FigureType.ballista || kind == FigureType.warship) {
            return int(shooter.params().missile_attack_value)
        }
        let legion & = unsafe(get_formation(int(shooter.formation_id)))
        return int(figure_params(legion.figure_type).missile_attack_value)
    }

    function javelin_damage(target : Figure; attack : int) : int {
        let scale = settings.javelin_damage_base
        let defense = min(int(target.params().missile_defense_value), settings.javelin_max_defense)
        return attack > 0 ? max((scale - defense) * attack / scale, 0) : 0
    }

    function gives_experience(target : Figure) : bool {
        for (kind in no_experience_from) {
            if (target.figure_type == kind) {
                return false
            }
        }
        return true
    }

    function gain_experience(shooter : Figure) {
        if (int(shooter.faction_id) == settings.player_faction) {
            var legion & = unsafe(get_formation(int(shooter.formation_id)))
            legion.experience = uint16(min(int(legion.experience) + 1, settings.javelin_max_experience))
        }
    }

    function strike_ship(var ship : Figure; damage : int) : bool {
        let sinks = damage >= ship.max_hit_points
        ship.set_damage(min(damage, ship.max_hit_points))
        if (sinks) {
            self.die(ship)
        }
        return sinks
    }

    function strike_target(var target : Figure; damage : int; shooter : Figure) : bool {
        let dies = damage > target.max_damage
        self.wound(target, damage, dies)
        if (dies && self.gives_experience(target)) {
            self.gain_experience(shooter)
        }
        return dies
    }

    function strike() : bool {
        var target = attack_target_at(f.tile)
        if (target == null) {
            return false
        }
        let shooter & = unsafe(get_figure(int(d.shooter_id)))
        if (shooter.figure_type == FigureType.warship && !shooter.alive) {
            return true
        }

        let formation = int(target.formation_id)
        let damage = target.damage + self.javelin_damage(*target, self.attack_by(shooter))
        let dies = target.is_boat ? self.strike_ship(*target, damage) : self.strike_target(*target, damage, shooter)
        if (dies && formation != 0) {
            self.lose_morale(formation)
        }
        self.remember_shooter(formation)
        return true
    }

    function start_animation() {
        let shooter = unsafe(get_figure(int(d.shooter_id))).figure_type
        let from_tower = shooter == FigureType.tower_sentry || shooter == FigureType.ballista
        f.set_animation(from_tower ? "tower" : "walk")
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
            flight_speed = settings.speed
            flight_ticks = settings.flight_ticks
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
        let damage = self.damage_to(*target, self.attack_of(*f), self.experience_bonus(*target))
        let dies = damage > target.max_damage
        self.wound(*target, damage, dies)
        if (dies) {
            self.lose_morale(int(target.formation_id))
        }
        return true
    }
}
