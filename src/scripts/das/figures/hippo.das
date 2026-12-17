module hippo

require akhenaten
require math
require figure_data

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

    forbidden_prey : int[10] = fixed_array(
        FIGURE_FISHING_BOAT, FIGURE_TRADE_SHIP, FIGURE_FERRY_BOAT,
        FIGURE_TRANSPORT_SHIP, FIGURE_WARSHIP, FIGURE_SHIPWRECK,
        FIGURE_ENEMY_TRANSPORT, FIGURE_ENEMY_WARSHIP,
        FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP, FIGURE_ENEMY_EGYPTIAN_WARSHIP
    )
}

let config = Config()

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

function is_open_water(tile : int2) : bool {
    let terrain = map_terrain(tile)
    return (terrain & TERRAIN_WATER) != 0 && (terrain & TERRAIN_DIKE) == 0
}

function in_deep_water(f : Figure) : bool {
    let tile = f.tile
    for (dy in range(-1, 2)) {
        for (dx in range(-1, 2)) {
            if ((map_terrain(tile + int2(dx, dy)) & TERRAIN_WATER) == 0) {
                return false
            }
        }
    }
    return true
}

function walk_speed(f : Figure) : int {
    let speed = int(f.speed_multiplier)
    return speed > 0 && in_deep_water(f) ? max(1, speed / 2) : speed
}

function charge_speed(f : Figure) : int {
    let speed = int(f.speed_multiplier)
    return in_deep_water(f) ? speed : speed * 2
}

function go_to(var f : Figure; tile : int2) {
    f.set_destination(tile)
    f.route_remove()
}

function keep_tile_direction(var f : Figure) {
    f.direction = f.previous_tile_direction
}

function advance_frame(var d : HippoData) {
    d.anim_tick = uint8(int(d.anim_tick) + 1)
    d.frame_advanced = uint8(0)
    if (int(d.anim_tick) >= int(d.frame_count)) {
        d.anim_tick = uint8(0)
        d.frame_advanced = uint8(1)
    }
}

function is_forbidden_prey(figure_type : int) : bool {
    for (forbidden in config.forbidden_prey) {
        if (forbidden == figure_type) {
            return true
        }
    }
    return false
}

function is_prey(f : Figure; other : FigureView) : bool {
    return (other.alive && other.figure_type != FIGURE_NONE && other.id != int(f.id)
        && other.action_state != ACTION_CORPSE && other.figure_type != f.figure_type
        && other.category != FIGURE_CATEGORY_INACTIVE && !is_forbidden_prey(other.figure_type))
}

function prey_on_tile(f : Figure; tile : int2) : int {
    if ((map_terrain(tile) & TERRAIN_DIKE) != 0) {
        return 0
    }
    var id = map_figure_at(tile)
    var steps = 0
    while (id > 0 && steps < MAX_FIGURES) {
        let other = figure_view(id)
        if (other == null) {
            return 0
        }
        if (is_prey(f, *other)) {
            return id
        }
        id = other.next_on_tile
        steps++
    }
    return 0
}

function find_prey(f : Figure; radius : int) : int {
    let center = f.tile
    let here = prey_on_tile(f, center)
    if (here != 0) {
        return here
    }
    for (distance in range(1, radius + 1)) {
        for (i in range(map_ring_start(1, distance), map_ring_end(1, distance))) {
            let id = prey_on_tile(f, center + map_ring_offset(i))
            if (id != 0) {
                return id
            }
        }
    }
    return 0
}

function target(var f : Figure; prey_id : int) {
    f.set_destination(figure_view(prey_id).tile)
    f.target_figure_id = uint16(prey_id)
}

function is_prey_alive(prey_id : int) : bool {
    let prey = figure_view(prey_id)
    return prey != null && prey.alive
}

function is_prey_standing(prey_id : int) : bool {
    let prey = figure_view(prey_id)
    return prey != null && prey.alive && prey.action_state != ACTION_CORPSE
}

function follow(var f : Figure; prey_id : int) : bool {
    let tile = figure_view(prey_id).tile
    if (tile == f.destination) {
        return false
    }
    f.go_to(tile)
    return true
}

function look_for_prey(var f : Figure; var d : HippoData) {
    if (f.in_attack) {
        return
    }
    d.hunt_ticks = uint8(int(d.hunt_ticks) + 1)
    if (int(d.hunt_ticks) < config.hunt_delay) {
        return
    }
    d.hunt_ticks = uint8(0)
    random_reseed_from_clock()

    let prey_id = find_prey(f, config.hunt_radius)
    if (prey_id == 0) {
        return
    }
    target(f, prey_id)
    f.advance_action(Action.chase)
    f.wait_ticks = int16(config.hunt_radius * config.chase_ticks_per_ring)
}

function go_to_water(var f : Figure) {
    let tile = f.tile
    random_next()
    let first = random_byte() % 8
    for (i in range(8)) {
        let t = map_neighbour(tile, (first + i) % 8)
        if (is_open_water(t)) {
            f.go_to(t)
            return
        }
    }

    var best = tile
    var best_distance = config.water_search_radius + 1
    for (dy in range(-config.water_search_radius, config.water_search_radius + 1)) {
        for (dx in range(-config.water_search_radius, config.water_search_radius + 1)) {
            let distance = max(abs(dx), abs(dy))
            if (distance > 0 && distance < best_distance && is_open_water(tile + int2(dx, dy))) {
                best_distance = distance
                best = tile + int2(dx, dy)
            }
        }
    }
    f.go_to(best)
}

function walk_near(var f : Figure; center : int2; first : int) : bool {
    for (i in range(HERD_LAYOUT_SPOTS)) {
        let t = center + herd_layout_offset((first + i) % HERD_LAYOUT_SPOTS)
        if (map_is_inside(t) && (map_terrain(t) & TERRAIN_IMPASSABLE_HIPPO) == 0) {
            f.go_to(t)
            f.advance_action(Action.walk)
            return true
        }
    }
    return false
}

function random_walk_near(var f : Figure; center : int2) : bool {
    random_next()
    return walk_near(f, center, random_byte() & 15)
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

function choose_next_action(var f : Figure; var d : HippoData) {
    let action = f.action
    if (action == Action.choose || action == Action.charge) {
        start_action(f, d, pick(config.choice_idle))
    } elif (action == Action.go_to_water) {
        start_action(f, d, pick(config.choice_in_water))
    } elif (action == Action.animate) {
        start_action(f, d, pick(config.choice_animating))
    } else {
        start_action(f, d, pick(config.choice_other))
    }
}

function hunt_or_choose_action(var f : Figure; var d : HippoData) {
    let prey_id = find_prey(f, config.hunt_radius * 2)
    if (prey_id != 0) {
        target(f, prey_id)
        return
    }
    choose_next_action(f, d)
}

function start_action(var f : Figure; var d : HippoData; action : Action) {
    f.advance_action(action)
    d.anim_tick = uint8(0)

    if (action == Action.rest) {
        random_next()
        f.wait_ticks = int16(config.rest_base_ticks + random_byte() % max(1, config.rest_random_ticks))
        d.frame_count = uint8(config.frames_walk)
    } elif (action == Action.go_to_water) {
        d.frame_count = uint8(config.frames_walk)
        go_to_water(f)
    } elif (action == Action.animate) {
        d.frame_count = uint8(config.frames_walk)
        f.wait_ticks = int16(config.animate_ticks)
    } else {
        hunt_or_choose_action(f, d)
        d.frame_count = uint8(config.frames_charge)
        f.wait_ticks = int16(config.after_hunt_ticks)
    }
}

function end_chase(var f : Figure) {
    keep_tile_direction(f)
    f.advance_action(Action.return_to_herd)
    f.wait_ticks = int16(int(f.index_in_formation) * 5)
}

function give_up_hunt(var f : Figure; var d : HippoData) {
    d.hunt_ticks = uint8(0)
    f.advance_action(Action.return_to_herd)
}

function wait_is_over(var f : Figure) : bool {
    f.wait_ticks = int16(int(f.wait_ticks) - 1)
    return int(f.wait_ticks) <= 0
}

function rest(var f : Figure; var d : HippoData) {
    if (wait_is_over(f)) {
        let destination = f.herd_destination
        let home = f.herd_home
        let center = tile_valid(destination) ? destination : (tile_valid(home) ? home : f.tile)
        if (!random_walk_near(f, center)) {
            f.wait_ticks = int16(config.no_tile_wait_ticks)
        }
    }
    look_for_prey(f, d)
}

function return_to_herd(var f : Figure) {
    let destination = f.herd_destination
    let home = f.herd_home
    let tile = f.tile
    if (random_walk_near(f, tile_valid(destination) ? destination : tile)) {
        return
    }
    if (random_walk_near(f, tile_valid(home) ? home : tile)) {
        return
    }
    f.poof()
}

function decide_chase(var f : Figure; var d : HippoData) : HippoMove {
    if (wait_is_over(f)) {
        give_up_hunt(f, d)
        return HippoMove()
    }
    let prey_id = int(f.target_figure_id)
    if (int(d.frame_advanced) != 0 && is_prey_alive(prey_id)) {
        f.follow(prey_id)
    }
    return HippoMove(active = true, speed = walk_speed(f), prey_id = prey_id)
}

function decide_charge(var f : Figure; var d : HippoData) : HippoMove {
    if (wait_is_over(f)) {
        give_up_hunt(f, d)
        return HippoMove()
    }
    let prey_id = int(f.target_figure_id)
    if (is_prey_standing(prey_id)) {
        if (int(d.frame_advanced) != 0) {
            f.follow(prey_id)
        }
    } else {
        keep_tile_direction(f)
        hunt_or_choose_action(f, d)
    }
    return HippoMove(active = true, speed = charge_speed(f), prey_id = prey_id)
}

function decide(var f : Figure; var d : HippoData; action : Action) : HippoMove {
    if (action == Action.corpse) {
        if (int(f.wait_ticks) == 0) {
            f.play_die_sound()
        }
        d.frame_count = uint8(config.frames_death)
    } elif (action == Action.choose) {
        choose_next_action(f, d)
    } elif (action == Action.walk || action == Action.move || action == Action.go_to_water) {
        let speed = walk_speed(f)
        return HippoMove(active = speed > 0, speed = speed)
    } elif (action == Action.dying) {
        if (int(f.wait_ticks) == 0) {
            f.play_die_sound()
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > config.dying_ticks) {
            f.advance_action(Action.corpse)
        }
    } elif (action == Action.prowl) {
        return HippoMove(active = true, speed = walk_speed(f))
    } elif (action == Action.rest) {
        rest(f, d)
    } elif (action == Action.look_for_prey) {
        look_for_prey(f, d)
    } elif (action == Action.chase) {
        return decide_chase(f, d)
    } elif (action == Action.return_to_herd) {
        return_to_herd(f)
    } elif (action == Action.spawned) {
        if (wait_is_over(f)) {
            d.anim_tick = uint8(0)
            d.frame_count = uint8(config.frames_death)
            f.advance_action(Action.choose)
        } else {
            f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        }
    } elif (action == Action.charge) {
        return decide_charge(f, d)
    } elif (action == Action.animate) {
        let middle = int(d.frame_count) / 2
        if (int(d.anim_tick) == middle) {
            f.wait_ticks = int16(int(f.wait_ticks) - 1)
            if (int(f.wait_ticks) > 0) {
                d.anim_tick = uint8(middle - 1)
            }
        } elif (int(d.frame_advanced) != 0) {
            choose_next_action(f, d)
        }
    } else {
        f.advance_action(Action.choose)
    }
    return HippoMove()
}

function after_move(var f : Figure; var d : HippoData; action : Action; move : HippoMove) {
    if (action == Action.prowl) {
        look_for_prey(f, d)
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

    if (action == Action.prowl) {
        end_chase(f)
    } elif (action == Action.chase) {
        if (blocked || !is_prey_alive(move.prey_id) || !f.follow(move.prey_id)) {
            end_chase(f)
        }
    } elif (action == Action.charge) {
        if (blocked) {
            keep_tile_direction(f)
            give_up_hunt(f, d)
        } elif (!is_prey_standing(move.prey_id) || !f.follow(move.prey_id)) {
            keep_tile_direction(f)
            hunt_or_choose_action(f, d)
        }
    } else {
        keep_tile_direction(f)
        choose_next_action(f, d)
    }
}

[es(type=hippo, on=create)]
function create(var f : Figure) {
    f.set_move_type(MOVE_AMPHIBIAN)
    var d = f.data(type<HippoData>)
    d.frame_count = uint8(config.frames_walk)
    d.anim_tick = uint8(0)
    d.hunt_ticks = uint8(0)
}

[es(type=hippo, on=post_load)]
function post_load(var f : Figure) {
    f.set_move_type(MOVE_AMPHIBIAN)
}

[es(type=hippo, on=acquire_attack)]
function acquire_attack(var f : Figure) {
    f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
}

[es(type=hippo, on=herd_moved)]
function herd_moved(var f : Figure) {
    f.advance_action(Action.choose)
}

[es(type=hippo, on=move_to)]
function move_to(var f : Figure) {
    f.route_remove()
    f.advance_action(Action.walk)
}

[es(type=hippo, on=herd_rest)]
function herd_rest(var f : Figure) {
    start_action(f, *f.data(type<HippoData>), Action.rest)
}

[es(type=hippo, on=action)]
function act(var f : Figure) {
    city_add_animal()

    f.set_move_type(MOVE_AMPHIBIAN)
    f.terrain_usage = uint8(TERRAIN_USAGE_AMPHIBIA)
    f.use_cross_country = false
    f.roam_wander_freely = false
    f.set_flag(FIGURE_FLAG_INVISIBLE, false)

    var d = f.data(type<HippoData>)
    advance_frame(*d)

    if (f.in_attack || is_prey_standing(int(f.opponent_id))) {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
        f.play_attack_sound()
        f.fight()
        return
    }

    let action = f.action
    let move = decide(f, *d, action)
    if (move.active) {
        if (move.speed > 0) {
            f.move_ticks(move.speed)
        }
        after_move(f, *d, action, move)
    }
}

[es(type=hippo, on=animation)]
function animate(var f : Figure) {
    let action = f.action
    if (action == Action.spawned) {
        return
    }

    let water = in_deep_water(f)
    var key = water ? "swim_idle" : "eating"
    if (!f.in_attack) {
        if (action == Action.corpse || action == Action.dying) {
            key = water ? "bubbles" : "death"
        } elif (action == Action.choose || action == Action.return_to_herd) {
            key = water ? "swim_idle" : "idle"
        } elif (action == Action.walk || action == Action.move || action == Action.go_to_water
                || action == Action.chase || action == Action.prowl) {
            key = water ? "swim" : "walk"
        } elif (action == Action.charge) {
            key = water ? "swim" : "attack"
        } elif (action == Action.animate) {
            key = water ? "swim_animate" : "idle"
        }
    }
    f.set_animation(key)
}

[es(type=hippo, on=image)]
function pick_image(var f : Figure) {
    let action = f.action
    if (action == Action.spawned) {
        f.main_image_id = uint16(0)
        return
    }
    if (action != Action.dying && action != Action.corpse) {
        f.set_default_image()
        return
    }

    let water = in_deep_water(f)
    let first = f.first_image(water ? "bubbles" : "death")
    if (first <= 0) {
        return
    }
    let last = (water ? config.frames_bubbles : config.frames_death) - 1
    let frame = water || action == Action.dying ? min(int(f.wait_ticks), last) : last
    f.main_image_id = uint16(first + frame)
}
