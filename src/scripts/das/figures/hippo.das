module hippo

require figure_config
require figure_data
require animal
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
    charge = 25
    animate = 26
    corpse = ACTION_CORPSE
}

struct Choices {
    water : int
    rest : int
    animate : int
    charge : int
}

struct Config {
    rest_base_ticks : int = 250
    rest_random_ticks : int = 100
    no_tile_wait_ticks : int = 100
    dying_ticks : int = 500
    hunt_delay : int = 90
    hunt_radius : int = 4
    chase_ticks_per_ring : int = 18
    animate_ticks : int = 20
    after_hunt_ticks : int = 200
    water_search_radius : int = 5

    frames_walk : int = 12
    frames_death : int = 8
    frames_charge : int = 7
    frames_bubbles : int = 23

    choice_idle : Choices = Choices(water = 50, rest = 50)
    choice_in_water : Choices = Choices(water = 75, rest = 5, animate = 20)
    choice_animating : Choices = Choices(water = 90, rest = 1, animate = 9)
    choice_other : Choices = Choices(water = 29, rest = 70, charge = 1)

    forbidden_prey : FigureType[10] = fixed_array(
        FigureType.fishing_boat, FigureType.trade_ship, FigureType.ferry_boat,
        FigureType.transport_ship, FigureType.warship, FigureType.shipwreck,
        FigureType.enemy_transport, FigureType.enemy_warship,
        FigureType.enemy_egyptian_transport_ship, FigureType.enemy_egyptian_warship
    )
}

let settings = Config()

struct HippoData {
    hunt_ticks : uint8
    anim_tick : uint8
    frame_count : uint8
    frame_advanced : uint8
}

struct HippoMove {
    active : bool
    speed : int
    prey_id : int
}

function operator . action(f : Figure) : Action {
    return unsafe(reinterpret<Action>(int(f.action_state)))
}

function advance_action(var f : Figure; action : Action) {
    f.advance_action(int(action))
}

function is_forbidden_prey(figure_type : FigureType) : bool {
    for (forbidden in settings.forbidden_prey) {
        if (forbidden == figure_type) {
            return true
        }
    }
    return false
}

function is_prey_alive(prey_id : int) : bool {
    let prey = figure_view(prey_id)
    return prey != null && prey.alive
}

function is_prey_standing(prey_id : int) : bool {
    let prey = figure_view(prey_id)
    return prey != null && prey.alive && prey.action_state != ACTION_CORPSE
}

function pick(choices : Choices) : Action {
    random_next()
    var roll = random_byte() % 100
    if (roll < choices.water) {
        return Action.go_to_water
    }
    roll -= choices.water
    if (roll < choices.rest) {
        return Action.rest
    }
    roll -= choices.rest
    return roll < choices.animate ? Action.animate : Action.charge
}

[figure(type=hippo)]
struct Hippo : Animal {
    d : HippoData?

    function config(var p : figure_static_params) {
        with (p) {
            herd_size = uint8(3)
            animations.walk = Anim(pack = Pack.spr_ambient, id = 22, max_frames = 12)
            animations.idle = Anim(pack = Pack.spr_ambient, id = 22, max_frames = 1)
            animations.death = Anim(pack = Pack.spr_ambient, id = 23, max_frames = 8, duration = 3, loop = false)
            animations.attack = Anim(pack = Pack.spr_ambient, id = 24, max_frames = 7)
            animations.swim = Anim(pack = Pack.spr_ambient, id = 25, max_frames = 12)
            animations.swim_animate = Anim(pack = Pack.spr_ambient, id = 26, max_frames = 12)
            animations.swim_idle = Anim(pack = Pack.spr_ambient, id = 27, max_frames = 12)
            animations.eating = Anim(pack = Pack.spr_ambient, id = 28, max_frames = 12)
            animations.bubbles = Anim(pack = Pack.spr_ambient, id = 11, max_frames = 23, duration = 1, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.hippo))
            category = FigureCategory.hostile
            max_damage = 250
            attack_value = 12
            terrain_usage = TerrainUsage.amphibia
            speed_mult = uint8(1)
        }
    }

    function in_deep_water() : bool {
        let tile = f.tile
        for (dy in range(-1, 2)) {
            for (dx in range(-1, 2)) {
                if (((tile + int2(dx, dy)).terrain() & TERRAIN_WATER) == 0) {
                    return false
                }
            }
        }
        return true
    }

    function walk_speed() : int {
        let speed = int(f.speed_multiplier)
        return speed > 0 && self.in_deep_water() ? max(1, speed / 2) : speed
    }

    function charge_speed() : int {
        let speed = int(f.speed_multiplier)
        return self.in_deep_water() ? speed : speed * 2
    }

    function go_to(tile : Tile) {
        f.set_destination(tile)
        f.route_remove()
    }

    function keep_tile_direction() {
        f.direction = f.previous_tile_direction
    }

    function advance_frame() {
        d.anim_tick = uint8(int(d.anim_tick) + 1)
        d.frame_advanced = uint8(0)
        if (int(d.anim_tick) >= int(d.frame_count)) {
            d.anim_tick = uint8(0)
            d.frame_advanced = uint8(1)
        }
    }

    function is_prey(other : FigureView) : bool {
        return (other.alive && other.figure_type != FigureType.none && other.id != int(f.id)
            && other.action_state != ACTION_CORPSE && other.figure_type != f.figure_type
            && other.category != FIGURE_CATEGORY_INACTIVE && !is_forbidden_prey(other.figure_type))
    }

    function prey_on_tile(tile : Tile) : int {
        if ((tile.terrain() & TERRAIN_DIKE) != 0) {
            return 0
        }
        var id = tile.figure_id()
        var steps = 0
        while (id > 0 && steps < MAX_FIGURES) {
            let other = figure_view(id)
            if (other == null) {
                return 0
            }
            if (self.is_prey(*other)) {
                return id
            }
            id = other.next_on_tile
            steps++
        }
        return 0
    }

    function find_prey(radius : int) : int {
        let center = f.tile
        let here = self.prey_on_tile(center)
        if (here != 0) {
            return here
        }
        for (distance in range(1, radius + 1)) {
            for (i in range(map_ring_start(1, distance), map_ring_end(1, distance))) {
                let id = self.prey_on_tile(center + map_ring_offset(i))
                if (id != 0) {
                    return id
                }
            }
        }
        return 0
    }

    function target(prey_id : int) {
        f.set_destination(figure_view(prey_id).tile)
        f.target_figure_id = uint16(prey_id)
    }

    function follow(prey_id : int) : bool {
        let tile = figure_view(prey_id).tile
        if (tile == f.destination) {
            return false
        }
        self.go_to(tile)
        return true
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

        let prey_id = self.find_prey(settings.hunt_radius)
        if (prey_id == 0) {
            return
        }
        self.target(prey_id)
        f.advance_action(Action.chase)
        f.wait_ticks = int16(settings.hunt_radius * settings.chase_ticks_per_ring)
    }

    function go_to_water() {
        let tile = f.tile
        random_next()
        let first = random_byte() % 8
        for (i in range(8)) {
            let t = tile.neighbour((first + i) % 8)
            if (is_open_water(t)) {
                self.go_to(t)
                return
            }
        }

        var best = tile
        var best_distance = settings.water_search_radius + 1
        for (dy in range(-settings.water_search_radius, settings.water_search_radius + 1)) {
            for (dx in range(-settings.water_search_radius, settings.water_search_radius + 1)) {
                let distance = max(abs(dx), abs(dy))
                if (distance > 0 && distance < best_distance && is_open_water(tile + int2(dx, dy))) {
                    best_distance = distance
                    best = tile + int2(dx, dy)
                }
            }
        }
        self.go_to(best)
    }

    function walk_near(center : Tile; first : int) : bool {
        let t = herd_spot(center, first, TERRAIN_IMPASSABLE_HIPPO)
        if (!t.valid) {
            return false
        }
        self.go_to(t)
        f.advance_action(Action.walk)
        return true
    }

    function random_walk_near(center : Tile) : bool {
        random_next()
        return self.walk_near(center, random_byte() & 15)
    }

    function choose_next_action() {
        let state = f.action
        if (state == Action.choose || state == Action.charge) {
            self.start_action(pick(settings.choice_idle))
        } elif (state == Action.go_to_water) {
            self.start_action(pick(settings.choice_in_water))
        } elif (state == Action.animate) {
            self.start_action(pick(settings.choice_animating))
        } else {
            self.start_action(pick(settings.choice_other))
        }
    }

    function hunt_or_choose_action() {
        let prey_id = self.find_prey(settings.hunt_radius * 2)
        if (prey_id != 0) {
            self.target(prey_id)
            return
        }
        self.choose_next_action()
    }

    function start_action(state : Action) {
        f.advance_action(state)
        d.anim_tick = uint8(0)

        if (state == Action.rest) {
            random_next()
            f.wait_ticks = int16(settings.rest_base_ticks + random_byte() % max(1, settings.rest_random_ticks))
            d.frame_count = uint8(settings.frames_walk)
        } elif (state == Action.go_to_water) {
            d.frame_count = uint8(settings.frames_walk)
            self.go_to_water()
        } elif (state == Action.animate) {
            d.frame_count = uint8(settings.frames_walk)
            f.wait_ticks = int16(settings.animate_ticks)
        } else {
            self.hunt_or_choose_action()
            d.frame_count = uint8(settings.frames_charge)
            f.wait_ticks = int16(settings.after_hunt_ticks)
        }
    }

    function end_chase() {
        self.keep_tile_direction()
        f.advance_action(Action.return_to_herd)
        f.wait_ticks = int16(int(f.index_in_formation) * 5)
    }

    function give_up_hunt() {
        d.hunt_ticks = uint8(0)
        f.advance_action(Action.return_to_herd)
    }

    function wait_is_over() : bool {
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        return int(f.wait_ticks) <= 0
    }

    function rest() {
        if (self.wait_is_over()) {
            if (!self.random_walk_near(self.herd_center())) {
                f.wait_ticks = int16(settings.no_tile_wait_ticks)
            }
        }
        self.look_for_prey()
    }

    function return_to_herd() {
        let destination = f.herd_destination
        let home = f.herd_home
        let tile = f.tile
        if (self.random_walk_near(destination.valid ? destination : tile)) {
            return
        }
        if (self.random_walk_near(home.valid ? home : tile)) {
            return
        }
        f.poof()
    }

    function decide_chase() : HippoMove {
        if (self.wait_is_over()) {
            self.give_up_hunt()
            return HippoMove()
        }
        let prey_id = int(f.target_figure_id)
        if (int(d.frame_advanced) != 0 && is_prey_alive(prey_id)) {
            self.follow(prey_id)
        }
        return HippoMove(active = true, speed = self.walk_speed(), prey_id = prey_id)
    }

    function decide_charge() : HippoMove {
        if (self.wait_is_over()) {
            self.give_up_hunt()
            return HippoMove()
        }
        let prey_id = int(f.target_figure_id)
        if (is_prey_standing(prey_id)) {
            if (int(d.frame_advanced) != 0) {
                self.follow(prey_id)
            }
        } else {
            self.keep_tile_direction()
            self.hunt_or_choose_action()
        }
        return HippoMove(active = true, speed = self.charge_speed(), prey_id = prey_id)
    }

    function decide(state : Action) : HippoMove {
        if (state == Action.corpse) {
            if (int(f.wait_ticks) == 0) {
                f.play_die_sound()
            }
            d.frame_count = uint8(settings.frames_death)
        } elif (state == Action.choose) {
            self.choose_next_action()
        } elif (state == Action.walk || state == Action.move || state == Action.go_to_water) {
            let speed = self.walk_speed()
            return HippoMove(active = speed > 0, speed = speed)
        } elif (state == Action.dying) {
            if (int(f.wait_ticks) == 0) {
                f.play_die_sound()
            }
            f.wait_ticks = int16(int(f.wait_ticks) + 1)
            if (int(f.wait_ticks) > settings.dying_ticks) {
                f.advance_action(Action.corpse)
            }
        } elif (state == Action.prowl) {
            return HippoMove(active = true, speed = self.walk_speed())
        } elif (state == Action.rest) {
            self.rest()
        } elif (state == Action.look_for_prey) {
            self.look_for_prey()
        } elif (state == Action.chase) {
            return self.decide_chase()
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
        } elif (state == Action.charge) {
            return self.decide_charge()
        } elif (state == Action.animate) {
            let middle = int(d.frame_count) / 2
            if (int(d.anim_tick) == middle) {
                f.wait_ticks = int16(int(f.wait_ticks) - 1)
                if (int(f.wait_ticks) > 0) {
                    d.anim_tick = uint8(middle - 1)
                }
            } elif (int(d.frame_advanced) != 0) {
                self.choose_next_action()
            }
        } else {
            f.advance_action(Action.choose)
        }
        return HippoMove()
    }

    function after_move(state : Action; move : HippoMove) {
        if (state == Action.prowl) {
            self.look_for_prey()
        }

        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
            return
        }

        let blocked = direction == DIR_CAN_NOT_REACH
        let arrived = direction == DIR_NONE
        if (!blocked && !arrived) {
            return
        }

        if (state == Action.prowl) {
            self.end_chase()
        } elif (state == Action.chase) {
            if (blocked || !is_prey_alive(move.prey_id) || !self.follow(move.prey_id)) {
                self.end_chase()
            }
        } elif (state == Action.charge) {
            if (blocked) {
                self.keep_tile_direction()
                self.give_up_hunt()
            } elif (!is_prey_standing(move.prey_id) || !self.follow(move.prey_id)) {
                self.keep_tile_direction()
                self.hunt_or_choose_action()
            }
        } else {
            self.keep_tile_direction()
            self.choose_next_action()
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

    function move_to() {
        f.route_remove()
        f.advance_action(Action.walk)
    }

    function herd_rest() {
        self.start_action(Action.rest)
    }

    function action() {
        city_add_animal()

        f.set_move_type(MOVE_AMPHIBIAN)
        f.terrain_usage = uint8(TERRAIN_USAGE_AMPHIBIA)
        f.use_cross_country = false
        f.roam_wander_freely = false
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)

        self.advance_frame()

        if (f.in_attack || is_prey_standing(int(f.opponent_id))) {
            f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
            f.play_attack_sound()
            f.fight()
            return
        }

        let state = f.action
        let move = self.decide(state)
        if (move.active) {
            if (move.speed > 0) {
                f.move_ticks(move.speed)
            }
            self.after_move(state, move)
        }
    }

    function animation() {
        let state = f.action
        if (state == Action.spawned) {
            return
        }

        let water = self.in_deep_water()
        var key = water ? "swim_idle" : "eating"
        if (!f.in_attack) {
            if (state == Action.corpse || state == Action.dying) {
                key = water ? "bubbles" : "death"
            } elif (state == Action.choose || state == Action.return_to_herd) {
                key = water ? "swim_idle" : "idle"
            } elif (state == Action.walk || state == Action.move || state == Action.go_to_water
                    || state == Action.chase || state == Action.prowl) {
                key = water ? "swim" : "walk"
            } elif (state == Action.charge) {
                key = water ? "swim" : "attack"
            } elif (state == Action.animate) {
                key = water ? "swim_animate" : "idle"
            }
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

        let water = self.in_deep_water()
        let first = f.first_image(water ? "bubbles" : "death")
        if (first <= 0) {
            return
        }
        let last = (water ? settings.frames_bubbles : settings.frames_death) - 1
        let frame = water || state == Action.dying ? min(int(f.wait_ticks), last) : last
        f.main_image_id = uint16(first + frame)
    }
}
