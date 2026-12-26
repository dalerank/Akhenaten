module hyena

require figure_config
require figure_data
require animal
require prey

enum Action {
    choose = 8
    walk = 9
    move = 10
    dying = 12
    prowl = 13
    rest = 18
    idle = 19
    look_for_prey = 20
    chase = 21
    return_to_herd = 23
    spawned = 24
    corpse = ACTION_CORPSE
}

struct Config {
    rest_base_ticks : int = 150
    rest_random_ticks : int = 100
    no_tile_wait_ticks : int = 100
    dying_ticks : int = 500
    hunt_delay : int = 16
    hunt_radius : int = 10
    chase_ticks_per_ring : int = 18
    prowl_speed_factor : int = 2

    frames_walk : int = 12
    frames_rest : int = 6
    frames_still : int = 1
    frames_spawned : int = 8
    frames_death : int = 6
}

let settings = Config()

struct HyenaData {
    hunt_ticks : uint8
    anim_tick : uint8
    frame_count : uint8
    frame_advanced : uint8
}

function operator . action(f : Figure) : Action {
    return unsafe(reinterpret<Action>(int(f.action_state)))
}

function advance_action(var f : Figure; action : Action) {
    f.advance_action(int(action))
}

[figure(type=hyena)]
struct Hyena : Animal {
    d : HyenaData?

    function config(var p : figure_static_params) {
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
        }
    }

    function advance_frame() {
        d.frame_advanced = uint8(0)
        d.anim_tick = uint8(int(d.anim_tick) + 1)
        if (int(d.anim_tick) >= int(d.frame_count)) {
            d.anim_tick = uint8(0)
            d.frame_advanced = uint8(1)
        }
    }

    function wait_for_rest() {
        random_next()
        f.wait_ticks = int16(settings.rest_base_ticks + random_byte() % max(1, settings.rest_random_ticks))
    }

    function start_rest_or_idle() {
        random_next()
        f.advance_action((random_byte() & 1) != 0 ? Action.rest : Action.idle)
        d.frame_count = uint8(settings.frames_rest)
        self.wait_for_rest()
        d.anim_tick = uint8(0)
    }

    function random_walk_near_herd() : bool {
        random_next()
        let t = herd_spot(self.herd_center(), random_byte() % HERD_LAYOUT_SPOTS, TERRAIN_IMPASSABLE_HYENA)
        if (!t.valid) {
            return false
        }
        self.go_to(t)
        f.advance_action(Action.walk)
        d.frame_count = uint8(settings.frames_walk)
        return true
    }

    function end_chase() {
        self.keep_tile_direction()
        f.advance_action(Action.return_to_herd)
        f.wait_ticks = int16(int(f.index_in_formation) * 5)
        d.frame_count = uint8(settings.frames_still)
    }

    function look_for_prey() {
        if (f.in_attack) {
            return
        }
        d.hunt_ticks = uint8(int(d.hunt_ticks) + 1)
        if (int(d.hunt_ticks) < settings.hunt_delay) {
            return
        }
        d.hunt_ticks = uint8(0)
        random_reseed_from_clock()

        let prey_id = f.find_prey(settings.hunt_radius)
        if (prey_id == 0) {
            return
        }
        f.set_destination(figure_view(prey_id).tile)
        f.target_figure_id = uint16(prey_id)
        f.advance_action(Action.chase)
        f.wait_ticks = int16(settings.hunt_radius * settings.chase_ticks_per_ring)
        d.frame_count = uint8(settings.frames_walk)
    }

    function follow_prey() {
        let prey = figure_view(int(f.target_figure_id))
        if (prey != null && prey.alive && prey.tile != f.destination) {
            self.go_to(prey.tile)
        }
    }

    function move(speed : int) {
        if (speed > 0) {
            f.move_ticks(speed)
        }
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH || direction == DIR_NONE) {
            self.end_chase()
        }
    }

    function walk() {
        let speed = int(f.speed_multiplier)
        if (speed <= 0) {
            return
        }
        f.move_ticks(speed)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH) {
            self.keep_tile_direction()
            f.advance_action(Action.choose)
            f.wait_ticks = int16(int(f.index_in_formation) * 5)
        } elif (direction == DIR_NONE) {
            self.keep_tile_direction()
            self.start_rest_or_idle()
        }
    }

    function prowl() {
        self.move(int(f.speed_multiplier) * settings.prowl_speed_factor)
        if (int(d.frame_advanced) != 0) {
            self.look_for_prey()
        }
    }

    function chase() {
        let frame_advanced = int(d.frame_advanced) != 0
        if (self.wait_is_over() && frame_advanced) {
            d.hunt_ticks = uint8(0)
            f.advance_action(Action.return_to_herd)
            return
        }
        if (frame_advanced) {
            self.follow_prey()
        }
        self.move(int(f.speed_multiplier))
    }

    function create() {
        f.set_move_type(MOVE_TERRAIN)
        d.frame_count = uint8(settings.frames_walk)
        d.anim_tick = uint8(0)
        d.hunt_ticks = uint8(0)
    }

    function post_load() {
        f.set_move_type(MOVE_TERRAIN)
    }

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function herd_moved() {
        f.advance_action(Action.choose)
    }

    function herd_rest() {
        f.advance_action(Action.rest)
        self.wait_for_rest()
        d.frame_count = uint8(settings.frames_rest)
    }

    function move_to() {
        f.route_remove()
        f.advance_action(Action.walk)
        d.frame_count = uint8(settings.frames_walk)
    }

    function action() {
        city_add_animal()

        f.set_move_type(MOVE_TERRAIN)
        f.terrain_usage = uint8(TERRAIN_USAGE_ANIMAL)
        f.use_cross_country = false
        f.roam_wander_freely = false
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)

        self.advance_frame()

        if (f.in_attack || is_standing(int(f.opponent_id))) {
            f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
            f.play_attack_sound()
            f.fight()
            return
        }

        let state = f.action
        if (state == Action.corpse) {
            return
        } elif (state == Action.choose) {
            self.keep_tile_direction()
            self.start_rest_or_idle()
        } elif (state == Action.walk || state == Action.move) {
            self.walk()
        } elif (state == Action.dying) {
            if (int(f.wait_ticks) == 0) {
                f.play_die_sound()
            }
            f.wait_ticks = int16(int(f.wait_ticks) + 1)
            if (int(f.wait_ticks) > settings.dying_ticks) {
                f.advance_action(Action.corpse)
            }
        } elif (state == Action.prowl) {
            self.prowl()
        } elif (state == Action.rest) {
            if (self.wait_is_over() && !self.random_walk_near_herd()) {
                f.wait_ticks = int16(settings.no_tile_wait_ticks)
            }
            self.look_for_prey()
        } elif (state == Action.idle) {
            if (self.wait_is_over()) {
                f.advance_action(Action.choose)
            }
        } elif (state == Action.look_for_prey) {
            self.look_for_prey()
        } elif (state == Action.chase) {
            self.chase()
        } elif (state == Action.return_to_herd) {
            if (!self.random_walk_near_herd()) {
                f.advance_action(Action.rest)
                f.wait_ticks = int16(settings.no_tile_wait_ticks)
                d.frame_count = uint8(settings.frames_rest)
            }
        } elif (state == Action.spawned) {
            if (self.wait_is_over()) {
                d.anim_tick = uint8(0)
                d.frame_count = uint8(settings.frames_spawned)
                f.advance_action(Action.choose)
            } else {
                f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            }
        } else {
            d.frame_count = uint8(settings.frames_still)
            f.advance_action(Action.choose)
        }
    }

    function animation() {
        let state = f.action
        if (state == Action.spawned) {
            return
        }

        var key = "idle"
        if (f.in_attack) {
            key = "attack"
        } elif (state == Action.corpse || state == Action.dying) {
            key = "death"
        } elif (state == Action.choose || state == Action.walk || state == Action.move || state == Action.prowl
                || state == Action.chase || state == Action.return_to_herd) {
            key = "walk"
        } elif (state == Action.rest) {
            key = "eating"
        }
        f.set_animation(key)
    }

    function image() {
        let state = f.action
        if (state == Action.spawned) {
            f.main_image_id = uint16(0)
            return
        }
        if (state != Action.dying && state != Action.corpse) {
            f.set_default_image()
            return
        }
        let first = f.first_image("death")
        if (first > 0) {
            f.main_image_id = uint16(first + min(int(f.wait_ticks), settings.frames_death - 1))
        }
    }
}
