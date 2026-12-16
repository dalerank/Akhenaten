module hippo

require akhenaten
require math

let ACTION_CHOOSE = 8
let ACTION_WALK = 9
let ACTION_MOVE = 10
let ACTION_DYING = 12
let ACTION_PROWL = 13
let ACTION_REST = 18
let ACTION_GO_TO_WATER = 19
let ACTION_LOOK_FOR_PREY = 20
let ACTION_CHASE = 21
let ACTION_RETURN_TO_HERD = 23
let ACTION_SPAWNED = 24
let ACTION_CHARGE = 25
let ACTION_ANIMATE = 26

let CHOICES = fixed_array(ACTION_GO_TO_WATER, ACTION_REST, ACTION_ANIMATE, ACTION_CHARGE)

let FRAMES_WALK = 12
let FRAMES_DEATH = 8
let FRAMES_CHARGE = 7
let FRAMES_BUBBLES = 23
let WATER_SEARCH_RADIUS = 5

struct HippoMove {
    active : bool
    speed : int
    prey_id : int
}

function is_open_water(tile : int2) : bool {
    let terrain = map_terrain(tile)
    return (terrain & TERRAIN_WATER) != 0 && (terrain & TERRAIN_DIKE) == 0
}

function in_deep_water(f : Figure) : bool {
    let tile = figure_tile(f)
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
    figure_set_destination(f, tile)
    figure_route_remove(f)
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

function is_prey(f : Figure; other : FigureView) : bool {
    return (other.alive && other.figure_type != FIGURE_NONE && other.id != int(f.id)
        && other.action_state != ACTION_CORPSE && other.figure_type != figure_type(f)
        && !hippo_forbidden_prey(other.figure_type) && other.category != FIGURE_CATEGORY_INACTIVE)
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
    let center = figure_tile(f)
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
    figure_set_destination(f, figure_view(prey_id).tile)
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
    if (tile == figure_destination(f)) {
        return false
    }
    go_to(f, tile)
    return true
}

function look_for_prey(var f : Figure; var d : HippoData) {
    if (figure_in_attack(f)) {
        return
    }
    let p = hippo_params()
    d.hunt_ticks = uint8(int(d.hunt_ticks) + 1)
    if (int(d.hunt_ticks) < int(p.hunt_delay)) {
        return
    }
    d.hunt_ticks = uint8(0)
    random_reseed_from_clock()

    let prey_id = find_prey(f, int(p.hunt_radius))
    if (prey_id == 0) {
        return
    }
    target(f, prey_id)
    figure_advance_action(f, ACTION_CHASE)
    f.wait_ticks = int16(int(p.hunt_radius) * int(p.chase_ticks_per_ring))
}

function go_to_water(var f : Figure) {
    let tile = figure_tile(f)
    random_next()
    let first = random_byte() % 8
    for (i in range(8)) {
        let t = map_neighbour(tile, (first + i) % 8)
        if (is_open_water(t)) {
            go_to(f, t)
            return
        }
    }

    var best = tile
    var best_distance = WATER_SEARCH_RADIUS + 1
    for (dy in range(-WATER_SEARCH_RADIUS, WATER_SEARCH_RADIUS + 1)) {
        for (dx in range(-WATER_SEARCH_RADIUS, WATER_SEARCH_RADIUS + 1)) {
            let distance = max(abs(dx), abs(dy))
            if (distance > 0 && distance < best_distance && is_open_water(tile + int2(dx, dy))) {
                best_distance = distance
                best = tile + int2(dx, dy)
            }
        }
    }
    go_to(f, best)
}

function walk_near(var f : Figure; center : int2; first : int) : bool {
    for (i in range(HERD_LAYOUT_SPOTS)) {
        let t = center + herd_layout_offset((first + i) % HERD_LAYOUT_SPOTS)
        if (map_is_inside(t) && (map_terrain(t) & TERRAIN_IMPASSABLE_HIPPO) == 0) {
            go_to(f, t)
            figure_advance_action(f, ACTION_WALK)
            return true
        }
    }
    return false
}

function random_walk_near(var f : Figure; center : int2) : bool {
    random_next()
    return walk_near(f, center, random_byte() & 15)
}

function pick(weights : HippoWeights) : int {
    random_next()
    let roll = random_byte() % 100
    var sum = 0
    for (i in range(4)) {
        sum += int(weights[i])
        if (roll < sum) {
            return CHOICES[i]
        }
    }
    return CHOICES[3]
}

function choose_next_action(var f : Figure; var d : HippoData) {
    let p = hippo_params()
    let action = int(f.action_state)
    if (action == ACTION_CHOOSE || action == ACTION_CHARGE) {
        start_action(f, d, pick(p.choice_idle))
    } elif (action == ACTION_GO_TO_WATER) {
        start_action(f, d, pick(p.choice_in_water))
    } elif (action == ACTION_ANIMATE) {
        start_action(f, d, pick(p.choice_animating))
    } else {
        start_action(f, d, pick(p.choice_other))
    }
}

function hunt_or_choose_action(var f : Figure; var d : HippoData) {
    let prey_id = find_prey(f, int(hippo_params().hunt_radius) * 2)
    if (prey_id != 0) {
        target(f, prey_id)
        return
    }
    choose_next_action(f, d)
}

function start_action(var f : Figure; var d : HippoData; action : int) {
    let p = hippo_params()
    figure_advance_action(f, action)
    d.anim_tick = uint8(0)

    if (action == ACTION_REST) {
        random_next()
        f.wait_ticks = int16(int(p.rest_base_ticks) + random_byte() % max(1, int(p.rest_random_ticks)))
        d.frame_count = uint8(FRAMES_WALK)
    } elif (action == ACTION_GO_TO_WATER) {
        d.frame_count = uint8(FRAMES_WALK)
        go_to_water(f)
    } elif (action == ACTION_ANIMATE) {
        d.frame_count = uint8(FRAMES_WALK)
        f.wait_ticks = int16(p.animate_ticks)
    } else {
        hunt_or_choose_action(f, d)
        d.frame_count = uint8(FRAMES_CHARGE)
        f.wait_ticks = int16(p.after_hunt_ticks)
    }
}

function end_chase(var f : Figure) {
    keep_tile_direction(f)
    figure_advance_action(f, ACTION_RETURN_TO_HERD)
    f.wait_ticks = int16(int(f.index_in_formation) * 5)
}

function give_up_hunt(var f : Figure; var d : HippoData) {
    d.hunt_ticks = uint8(0)
    figure_advance_action(f, ACTION_RETURN_TO_HERD)
}

function wait_is_over(var f : Figure) : bool {
    f.wait_ticks = int16(int(f.wait_ticks) - 1)
    return int(f.wait_ticks) <= 0
}

function rest(var f : Figure; var d : HippoData) {
    if (wait_is_over(f)) {
        let destination = herd_destination(f)
        let home = herd_home(f)
        let center = tile_valid(destination) ? destination : (tile_valid(home) ? home : figure_tile(f))
        if (!random_walk_near(f, center)) {
            f.wait_ticks = int16(hippo_params().no_tile_wait_ticks)
        }
    }
    look_for_prey(f, d)
}

function return_to_herd(var f : Figure) {
    let destination = herd_destination(f)
    let home = herd_home(f)
    let tile = figure_tile(f)
    if (random_walk_near(f, tile_valid(destination) ? destination : tile)) {
        return
    }
    if (random_walk_near(f, tile_valid(home) ? home : tile)) {
        return
    }
    figure_poof(f)
}

function decide_chase(var f : Figure; var d : HippoData) : HippoMove {
    if (wait_is_over(f)) {
        give_up_hunt(f, d)
        return HippoMove()
    }
    let prey_id = int(f.target_figure_id)
    if (int(d.frame_advanced) != 0 && is_prey_alive(prey_id)) {
        follow(f, prey_id)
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
            follow(f, prey_id)
        }
    } else {
        keep_tile_direction(f)
        hunt_or_choose_action(f, d)
    }
    return HippoMove(active = true, speed = charge_speed(f), prey_id = prey_id)
}

function decide(var f : Figure; var d : HippoData; action : int) : HippoMove {
    let p = hippo_params()
    if (action == ACTION_CORPSE) {
        if (int(f.wait_ticks) == 0) {
            figure_play_die_sound(f)
        }
        d.frame_count = uint8(FRAMES_DEATH)
    } elif (action == ACTION_CHOOSE) {
        choose_next_action(f, d)
    } elif (action == ACTION_WALK || action == ACTION_MOVE || action == ACTION_GO_TO_WATER) {
        let speed = walk_speed(f)
        return HippoMove(active = speed > 0, speed = speed)
    } elif (action == ACTION_DYING) {
        if (int(f.wait_ticks) == 0) {
            figure_play_die_sound(f)
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > int(p.dying_ticks)) {
            figure_advance_action(f, ACTION_CORPSE)
        }
    } elif (action == ACTION_PROWL) {
        return HippoMove(active = true, speed = walk_speed(f))
    } elif (action == ACTION_REST) {
        rest(f, d)
    } elif (action == ACTION_LOOK_FOR_PREY) {
        look_for_prey(f, d)
    } elif (action == ACTION_CHASE) {
        return decide_chase(f, d)
    } elif (action == ACTION_RETURN_TO_HERD) {
        return_to_herd(f)
    } elif (action == ACTION_SPAWNED) {
        if (wait_is_over(f)) {
            d.anim_tick = uint8(0)
            d.frame_count = uint8(FRAMES_DEATH)
            figure_advance_action(f, ACTION_CHOOSE)
        } else {
            figure_set_flag(f, FIGURE_FLAG_INVISIBLE, true)
        }
    } elif (action == ACTION_CHARGE) {
        return decide_charge(f, d)
    } elif (action == ACTION_ANIMATE) {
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
        figure_advance_action(f, ACTION_CHOOSE)
    }
    return HippoMove()
}

function after_move(var f : Figure; var d : HippoData; action : int; move : HippoMove) {
    if (action == ACTION_PROWL) {
        look_for_prey(f, d)
    }

    let direction = int(f.direction)
    if (direction == DIR_REROUTE) {
        figure_route_remove(f)
        return
    }

    let blocked = direction == DIR_CAN_NOT_REACH
    let arrived = direction == DIR_NONE
    if (!blocked && !arrived) {
        return
    }

    if (action == ACTION_PROWL) {
        end_chase(f)
    } elif (action == ACTION_CHASE) {
        if (blocked || !is_prey_alive(move.prey_id) || !follow(f, move.prey_id)) {
            end_chase(f)
        }
    } elif (action == ACTION_CHARGE) {
        if (blocked) {
            keep_tile_direction(f)
            give_up_hunt(f, d)
        } elif (!is_prey_standing(move.prey_id) || !follow(f, move.prey_id)) {
            keep_tile_direction(f)
            hunt_or_choose_action(f, d)
        }
    } else {
        keep_tile_direction(f)
        choose_next_action(f, d)
    }
}

[export]
function figure_hippo_create(var f : Figure) {
    figure_set_move_type(f, MOVE_AMPHIBIAN)
    var d = hippo_data(f)
    d.frame_count = uint8(FRAMES_WALK)
    d.anim_tick = uint8(0)
    d.hunt_ticks = uint8(0)
}

[export]
function figure_hippo_post_load(var f : Figure) {
    figure_set_move_type(f, MOVE_AMPHIBIAN)
}

[export]
function figure_hippo_herd_moved(var f : Figure) {
    figure_advance_action(f, ACTION_CHOOSE)
}

[export]
function figure_hippo_move_to(var f : Figure) {
    figure_route_remove(f)
    figure_advance_action(f, ACTION_WALK)
}

[export]
function figure_hippo_herd_rest(var f : Figure) {
    start_action(f, *hippo_data(f), ACTION_REST)
}

[export]
function figure_hippo_action(var f : Figure) {
    city_add_animal()

    figure_set_move_type(f, MOVE_AMPHIBIAN)
    f.terrain_usage = uint8(TERRAIN_USAGE_AMPHIBIA)
    f.use_cross_country = false
    f.roam_wander_freely = false
    figure_set_flag(f, FIGURE_FLAG_INVISIBLE, false)

    var d = hippo_data(f)
    advance_frame(*d)

    if (figure_in_attack(f) || is_prey_standing(int(f.opponent_id))) {
        figure_set_flag(f, FIGURE_FLAG_IN_ATTACK, true)
        figure_play_attack_sound(f)
        figure_fight(f)
        return
    }

    let action = int(f.action_state)
    let move = decide(f, *d, action)
    if (move.active) {
        if (move.speed > 0) {
            figure_move_ticks(f, move.speed)
        }
        after_move(f, *d, action, move)
    }
}

[export]
function figure_hippo_animation(var f : Figure) {
    let action = int(f.action_state)
    if (action == ACTION_SPAWNED) {
        return
    }

    let water = in_deep_water(f)
    var key = water ? "swim_idle" : "eating"
    if (!figure_in_attack(f)) {
        if (action == ACTION_CORPSE || action == ACTION_DYING) {
            key = water ? "bubbles" : "death"
        } elif (action == ACTION_CHOOSE || action == ACTION_RETURN_TO_HERD) {
            key = water ? "swim_idle" : "idle"
        } elif (action == ACTION_WALK || action == ACTION_MOVE || action == ACTION_GO_TO_WATER
                || action == ACTION_CHASE || action == ACTION_PROWL) {
            key = water ? "swim" : "walk"
        } elif (action == ACTION_CHARGE) {
            key = water ? "swim" : "attack"
        } elif (action == ACTION_ANIMATE) {
            key = water ? "swim_animate" : "idle"
        }
    }
    figure_set_animation(f, key)
}

[export]
function figure_hippo_image(var f : Figure) {
    let action = int(f.action_state)
    if (action == ACTION_SPAWNED) {
        f.main_image_id = uint16(0)
        return
    }
    if (action != ACTION_DYING && action != ACTION_CORPSE) {
        figure_default_image(f)
        return
    }

    let water = in_deep_water(f)
    let first = figure_first_image(f, water ? "bubbles" : "death")
    if (first <= 0) {
        return
    }
    let last = (water ? FRAMES_BUBBLES : FRAMES_DEATH) - 1
    let frame = water || action == ACTION_DYING ? min(int(f.wait_ticks), last) : last
    f.main_image_id = uint16(first + frame)
}
