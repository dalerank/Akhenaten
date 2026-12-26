module crocodile

require figure_config
require figure_data
require animal
require prey
require game/map

enum Action {
    choose = 8
    walk = 9
    move = 10
    dying = 12
    prowl = 13
    rest = 18
    go_to_water = 19
    look_for_prey = 20
    chase = 21
    return_to_herd = 23
    spawned = 24
    corpse = ACTION_CORPSE
}

struct Config {
    rest_base_ticks : int = 250
    rest_random_ticks : int = 100
    no_tile_wait_ticks : int = 100
    dying_ticks : int = 500
    hunt_delay : int = 50
    hunt_radius : int = 2
    chase_ticks_per_ring : int = 18
    water_search_radius : int = 5

    water_chance_idle : int = 50
    water_chance_in_water : int = 90
    water_chance_other : int = 25

    frames_walk : int = 12
    frames_swim : int = 11
    frames_death : int = 8
    frames_bubbles : int = 23
}

let settings = Config()

struct CrocodileData {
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

[figure(type=crocodile)]
struct Crocodile : Animal {
    d : CrocodileData?

    function config(var p : figure_static_params) {
        with (p) {
            herd_size = uint8(1)
            animations.walk = Anim(pack = Pack.spr_main, id = 23, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 24, max_frames = 8, duration = 3, loop = false)
            animations.bubbles = Anim(pack = Pack.spr_ambient, id = 11, max_frames = 23, duration = 1, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 25, max_frames = 6)
            animations.swim = Anim(pack = Pack.spr_main, id = 26, max_frames = 11)
            animations.idle = Anim(pack = Pack.spr_main, id = 23, max_frames = 1, loop = false)
            animations.swim_idle = Anim(pack = Pack.spr_main, id = 27, max_frames = 11)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.crocodile))
            category = FigureCategory.hostile
            max_damage = 200
            attack_value = 7
            terrain_usage = TerrainUsage.amphibia
            speed_mult = uint8(1)
        }
    }

    function in_water() : bool {
        return (f.tile.terrain() & TERRAIN_WATER) != 0
    }

    function move_speed() : int {
        let speed = int(f.speed_multiplier)
        return speed > 0 && is_deep_water(f.tile) ? max(1, speed / 2) : speed
    }

    function advance_frame() {
        d.frame_advanced = uint8(0)
        if (is_deep_water(f.tile)) {
            d.frame_count = uint8(settings.frames_swim)
        }
        d.anim_tick = uint8(int(d.anim_tick) + 1)
        if (int(d.anim_tick) >= int(d.frame_count)) {
            d.anim_tick = uint8(0)
            d.frame_advanced = uint8(1)
        }
    }

    function start_action(state : Action) {
        f.advance_action(state)
        if (state == Action.go_to_water) {
            d.frame_count = uint8(settings.frames_swim)
            self.go_to(random_water_near(f.tile, settings.water_search_radius))
        } else {
            random_next()
            f.wait_ticks = int16(settings.rest_base_ticks + random_byte() % max(1, settings.rest_random_ticks))
            d.frame_count = uint8(settings.frames_walk)
        }
        d.anim_tick = uint8(0)
    }

    function choose_next_action() {
        let state = f.action
        var water_chance = settings.water_chance_other
        if (state == Action.choose) {
            water_chance = settings.water_chance_idle
        } elif (state == Action.go_to_water) {
            water_chance = settings.water_chance_in_water
        }
        random_next()
        self.start_action(random_byte() % 100 < water_chance ? Action.go_to_water : Action.rest)
    }

    function random_walk_near(center : Tile) : bool {
        random_next()
        let t = herd_spot(center, random_byte() % HERD_LAYOUT_SPOTS, TERRAIN_IMPASSABLE_HIPPO)
        if (!t.valid) {
            return false
        }
        self.go_to(t)
        f.advance_action(Action.walk)
        return true
    }

    function end_chase() {
        self.keep_tile_direction()
        f.advance_action(Action.return_to_herd)
        f.wait_ticks = int16(int(f.index_in_formation) * 5)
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
    }

    function follow(prey_id : int) : bool {
        let prey = figure_view(prey_id)
        if (prey == null || !prey.alive || prey.tile == f.destination) {
            return false
        }
        self.go_to(prey.tile)
        return true
    }

    function walk() {
        let speed = self.move_speed()
        if (speed <= 0) {
            return
        }
        f.move_ticks(speed)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH || direction == DIR_NONE) {
            self.keep_tile_direction()
            self.choose_next_action()
        }
    }

    function prowl() {
        let speed = self.move_speed()
        if (speed > 0) {
            f.move_ticks(speed)
        }
        self.look_for_prey()
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH || direction == DIR_NONE) {
            self.end_chase()
        }
    }

    function rest() {
        if (self.wait_is_over() && !self.random_walk_near(self.herd_center())) {
            f.wait_ticks = int16(settings.no_tile_wait_ticks)
        }
        if (int(d.frame_advanced) != 0) {
            self.look_for_prey()
        }
    }

    function chase() {
        if (self.wait_is_over()) {
            d.hunt_ticks = uint8(0)
            f.advance_action(Action.return_to_herd)
            return
        }
        let prey_id = int(f.target_figure_id)
        self.follow(prey_id)
        let speed = self.move_speed()
        if (speed > 0) {
            f.move_ticks(speed)
        }
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH || (direction == DIR_NONE && !self.follow(prey_id))) {
            self.end_chase()
        }
    }

    function return_to_herd() {
        let destination = f.herd_destination
        let home = f.herd_home
        let tile = f.tile
        if (!self.random_walk_near(destination.valid ? destination : tile)
                && !self.random_walk_near(home.valid ? home : tile)) {
            f.poof()
        }
    }

    function create() {
        f.set_move_type(MOVE_AMPHIBIAN)
        d.frame_count = uint8(settings.frames_walk)
        d.anim_tick = uint8(0)
        d.hunt_ticks = uint8(0)
    }

    function post_load() {
        f.set_move_type(MOVE_AMPHIBIAN)
    }

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function herd_moved() {
        f.advance_action(Action.choose)
    }

    function herd_rest() {
        self.start_action(Action.rest)
    }

    function move_to() {
        f.route_remove()
        f.advance_action(Action.walk)
    }

    function action() {
        city_add_animal()

        f.set_move_type(MOVE_AMPHIBIAN)
        f.terrain_usage = uint8(TERRAIN_USAGE_AMPHIBIA)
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
            self.choose_next_action()
        } elif (state == Action.walk || state == Action.move || state == Action.go_to_water) {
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
            self.rest()
        } elif (state == Action.look_for_prey) {
            self.look_for_prey()
        } elif (state == Action.chase) {
            self.chase()
        } elif (state == Action.return_to_herd) {
            self.return_to_herd()
        } elif (state == Action.spawned) {
            if (self.wait_is_over()) {
                d.anim_tick = uint8(0)
                d.frame_count = uint8(settings.frames_death)
                f.advance_action(Action.choose)
            } else {
                f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            }
        } else {
            f.advance_action(Action.choose)
        }
    }

    function animation() {
        let state = f.action
        if (state == Action.spawned) {
            return
        }

        let water = self.in_water()
        var key = water ? "swim_idle" : "idle"
        if (f.in_attack) {
            key = "attack"
        } elif (state == Action.corpse || state == Action.dying) {
            key = water ? "bubbles" : "death"
        } elif (state == Action.choose) {
            key = "idle"
        } elif (state == Action.walk || state == Action.move || state == Action.go_to_water
                || state == Action.chase || state == Action.prowl) {
            key = water ? "swim" : "walk"
        } elif (state == Action.return_to_herd) {
            key = "walk"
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

        let water = self.in_water()
        let first = f.first_image(water ? "bubbles" : "death")
        if (first <= 0) {
            return
        }
        let last = (water ? settings.frames_bubbles : settings.frames_death) - 1
        let frame = water || state == Action.dying ? min(int(f.wait_ticks), last) : last
        f.main_image_id = uint16(first + frame)
    }
}
