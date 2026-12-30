module predators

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
    idle = 19
    look_for_prey = 20
    chase = 21
    return_to_herd = 23
    spawned = 24
    raid_look = 25
    raid_chase = 26
    raid_attack = 27
    raid_investigate = 28
    corpse = ACTION_CORPSE
}

struct StepCycle {
    length : int = 1
    ticks : int = 1
    last_ticks : int = 1
}

struct PredatorConfig {
    herd_size : int
    reset_frame_on_walk : bool
    death_has_directions : bool

    rest_base_ticks : int
    rest_random_ticks : int = 100
    arrival_rest_base_ticks : int
    no_tile_wait_ticks : int
    no_tile_wait_random_ticks : int
    dying_ticks : int = 500
    hunt_delay : int
    hunt_radius : int
    chase_ticks_per_ring : int = 18
    move_cycle : StepCycle = StepCycle(length = 4, ticks = 1, last_ticks = 2)
    prowl_cycle : StepCycle = StepCycle(length = 3, ticks = 2, last_ticks = 3)

    herd_spawn_delay : int
    herd_move_delay : int
    herd_roam_radius : int
    herd_spawn_only_when_present : bool
    herd_spawn_wait_range : int = 25
    herd_spawn_wait_factor : int = 4
    herd_new_animal_wait : int = 10
    herd_impassable : int = (TERRAIN_WATER | TERRAIN_MARSHLAND | TERRAIN_ROCK | TERRAIN_GARDEN | TERRAIN_RUBBLE
        | TERRAIN_WALL | TERRAIN_GATEHOUSE | TERRAIN_DIKE | TERRAIN_ORE | TERRAIN_UNK_02
        | TERRAIN_ROCK_NEAR_MONUMENT)

    raid_hunt_distance : int = 40
    raid_speed : int = 1
    raid_chase_speed : int = 2
    raid_roam_step : int = 4
    raid_roam_bias : int = 8
    raid_roam_distance : int = 32
}

let not_raided = fixed_array(
    FigureType.asp, FigureType.scorpion, FigureType.lion, FigureType.hyena, FigureType.hippo,
    FigureType.crocodile, FigureType.antelope, FigureType.ostrich, FigureType.frog, FigureType.locust,
    FigureType.birds, FigureType.explosion, FigureType.standard_bearer, FigureType.trade_ship, FigureType.fishing_boat,
    FigureType.map_flag, FigureType.flotsam, FigureType.bubbles, FigureType.shipwreck, FigureType.indigenous_native,
    FigureType.tower_sentry, FigureType.native_trader, FigureType.arrow, FigureType.javelin, FigureType.bolt,
    FigureType.ballista, FigureType.creature
)

struct PredatorData {
    hunt_ticks : uint8
    frame : uint8
    curse_raid : uint8
    frame_count : uint8
    raid_days_left : uint16
    move_step : uint8
}

function operator . action(f : Figure) : Action {
    return unsafe(reinterpret<Action>(int(f.action_state)))
}

function advance_action(var f : Figure; action : Action) {
    f.advance_action(int(action))
}

function start_curse_raid(var f : Figure; days : int) {
    var d = f.data(type<PredatorData>)
    d.curse_raid = uint8(1)
    d.raid_days_left = uint16(max(1, days))
    f.advance_action(Action.raid_look)
}

function animation_of(action : Action) : string {
    if (action == Action.choose) {
        return "choose"
    } elif (action == Action.walk) {
        return "walk"
    } elif (action == Action.move) {
        return "move"
    } elif (action == Action.prowl) {
        return "prowl"
    } elif (action == Action.rest) {
        return "rest"
    } elif (action == Action.idle) {
        return "idle"
    } elif (action == Action.look_for_prey) {
        return "look"
    } elif (action == Action.chase) {
        return "chase"
    } elif (action == Action.return_to_herd) {
        return "return"
    } elif (action == Action.spawned) {
        return "spawned"
    } elif (action == Action.raid_look) {
        return "raid_look"
    } elif (action == Action.raid_chase) {
        return "raid_chase"
    } elif (action == Action.raid_attack) {
        return "raid_attack"
    } elif (action == Action.raid_investigate) {
        return "raid_investigate"
    }
    return ""
}

function fallback_animation(key : string) : string {
    if (key == "arrival_rest") {
        return "rest"
    } elif (key == "raid_attack") {
        return "attack"
    } elif (key == "rest" || key == "look" || key == "spawned" || key == "raid_look" || key == "arrival_idle") {
        return "idle"
    } elif (key == "move" || key == "prowl" || key == "chase" || key == "return" || key == "raid_chase"
            || key == "raid_investigate") {
        return "walk"
    }
    return ""
}

function known_animation(var f : Figure; wanted : string) : string {
    var key = wanted
    while (!f.has_animation(key)) {
        let fallback = fallback_animation(key)
        if (fallback == "") {
            return key
        }
        key = fallback
    }
    return key
}

function visible_prey_on_tile(hunter : Figure; tile : Tile) : int {
    var id = tile.figure_id()
    if (id == 0 || (tile.terrain() & TERRAIN_DIKE) != 0) {
        return 0
    }
    var steps = 0
    while (id > 0 && steps < MAX_FIGURES) {
        let other = figure_view(id)
        if (other == null) {
            return 0
        }
        if (other.valid && hunter.is_food(*other)) {
            return id
        }
        id = other.next_on_tile
        steps++
    }
    return 0
}

function find_prey_in_squares(hunter : Figure; rings : int) : int {
    let center = hunter.tile
    let last = map_square_start(rings + 1)
    var i = map_square_next_figure(center, 0, last, hunter.figure_type)
    while (i < last) {
        let id = hunter.visible_prey_on_tile(center + map_square_offset(i))
        if (id != 0) {
            return id
        }
        i = map_square_next_figure(center, i + 1, last, hunter.figure_type)
    }
    return 0
}

function find_quiet_tile(center : Tile; radius, impassable : int) : Tile {
    for (i in range(radius + 1)) {
        let ring = radius - i
        for (spot in range(map_square_start(ring), map_square_start(ring + 1))) {
            let t = center + map_square_offset(spot)
            if (is_passable(t, impassable) && t.desirability() == 0 && animal_can_travel(center, t)) {
                return t
            }
        }
    }
    return Tile()
}

function predator_config(var p : figure_static_params) {
    p {
        category = FigureCategory.hostile
        is_predator = true
        defense_value = 0
        missile_defense_value = 0
        terrain_usage = TerrainUsage.animal
        speed_mult = 1
    }
}

struct Predator : Animal {
    d : PredatorData?
    settings : PredatorConfig = PredatorConfig()

    function set_frame_count(key : string) {
        d.frame_count = uint8(f.animation_ticks(key))
    }

    function set_action_frames(action : Action) {
        if (action == Action.walk || action == Action.move) {
            return
        }
        let key = animation_of(action)
        if (key != "") {
            self.set_frame_count(f.known_animation(key))
        }
    }

    function apply_action_frames() {
        let state = f.action
        if (state == Action.corpse) {
            self.set_frame_count("death")
        } elif (f.in_attack) {
            self.set_frame_count("attack")
        } elif (state == Action.dying) {
            self.set_frame_count("death")
        } else {
            self.set_action_frames(state)
        }
    }

    function step(cycle : StepCycle) {
        let last = int(d.move_step) >= cycle.length - 1
        d.move_step = uint8(last ? 0 : int(d.move_step) + 1)
        f.move_ticks((last ? cycle.last_ticks : cycle.ticks) * int(f.speed_multiplier))
    }

    function wait_for_rest(base_ticks : int) {
        random_next()
        f.wait_ticks = int16(random_short() % settings.rest_random_ticks + base_ticks)
    }

    function wait_for_tile() {
        if (settings.no_tile_wait_random_ticks == 0) {
            f.wait_ticks = int16(settings.no_tile_wait_ticks)
            return
        }
        random_next()
        f.wait_ticks = int16(random_short() % settings.no_tile_wait_random_ticks)
    }

    function walk_near_herd() : bool {
        random_next()
        let tile = f.tile
        let herd = f.herd
        let center = herd.in_use ? herd.destination : tile
        let first = random_short() % HERD_LAYOUT_SPOTS
        for (i in range(HERD_LAYOUT_SPOTS)) {
            let t = center + herd_layout_offset((first + i) % HERD_LAYOUT_SPOTS)
            if (t.inside() && animal_can_travel(tile, t) && t.figure_id() == 0
                    && is_passable(t, settings.herd_impassable)) {
                self.go_to(t)
                f.advance_action(Action.walk)
                return true
            }
        }
        return false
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

        let prey_id = f.find_prey_in_squares(settings.hunt_radius)
        if (prey_id == 0) {
            return
        }
        f.set_destination(figure_view(prey_id).tile)
        f.advance_action(Action.chase)
        f.wait_ticks = int16(settings.hunt_radius * settings.chase_ticks_per_ring)
        f.target_figure_id = uint16(prey_id)
    }

    function arrive() {
        self.keep_tile_direction()
        random_next()
        let resting = (random_short() & 1) != 0
        f.advance_action(resting ? Action.rest : Action.idle)
        self.set_frame_count(f.known_animation(resting ? "arrival_rest" : "arrival_idle"))
        self.wait_for_rest(settings.arrival_rest_base_ticks)
        if (settings.reset_frame_on_walk) {
            d.frame = uint8(0)
        }
    }

    function walk() {
        self.step(settings.move_cycle)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH) {
            self.keep_tile_direction()
            f.advance_action(Action.choose)
            f.wait_ticks = int16(int(f.index_in_formation) * 5)
        } elif (direction == DIR_NONE) {
            self.arrive()
        }
    }

    function hunt(cycle : StepCycle) {
        self.step(cycle)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH || direction == DIR_NONE) {
            self.end_chase()
        }
    }

    function rest() {
        if (self.wait_is_over()) {
            if (!self.walk_near_herd()) {
                self.wait_for_tile()
            } elif (settings.reset_frame_on_walk) {
                d.frame = uint8(0)
            }
        }
        self.look_for_prey()
    }

    function chase(frame_advanced : bool) {
        if (self.wait_is_over() && frame_advanced) {
            f.wait_ticks = int16(0)
            d.hunt_ticks = uint8(0)
            f.advance_action(Action.return_to_herd)
            return
        }
        let prey = figure_view(int(f.target_figure_id))
        if (frame_advanced && prey != null && prey.tile != f.destination) {
            self.go_to(prey.tile)
        }
        self.hunt(settings.move_cycle)
    }

    function live(state : Action; frame_advanced : bool) {
        if (state == Action.choose) {
            self.keep_tile_direction()
            random_next()
            f.advance_action((random_short() & 1) != 0 ? Action.rest : Action.idle)
            self.wait_for_rest(settings.rest_base_ticks)
        } elif (state == Action.walk || state == Action.move) {
            self.walk()
        } elif (state == Action.dying) {
            if (int(f.wait_ticks) == 0) {
                f.play_die_sound()
            }
            f.wait_ticks = int16(int(f.wait_ticks) + 1)
            if (int(f.wait_ticks) > settings.dying_ticks) {
                f.kill()
            }
        } elif (state == Action.prowl) {
            self.hunt(settings.prowl_cycle)
            if (frame_advanced) {
                self.look_for_prey()
            }
        } elif (state == Action.rest) {
            self.rest()
        } elif (state == Action.idle) {
            if (self.wait_is_over()) {
                f.advance_action(Action.choose)
            }
        } elif (state == Action.look_for_prey) {
            self.look_for_prey()
        } elif (state == Action.chase) {
            self.chase(frame_advanced)
        } elif (state == Action.return_to_herd) {
            if (!self.walk_near_herd()) {
                f.advance_action(Action.rest)
                self.wait_for_tile()
            }
        } else {
            self.set_action_frames(Action.choose)
            f.advance_action(Action.choose)
        }
    }

    function leave_den() {
        if (self.wait_is_over()) {
            d.frame = uint8(0)
            self.set_action_frames(Action.spawned)
            f.advance_action(Action.choose)
        }
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
    }

    function release_target() {
        let target_id = int(f.target_figure_id)
        if (target_id == 0) {
            return
        }
        if (figure_view(target_id).targeted_by_figure_id == int(f.id)) {
            set_targeted_by(target_id, 0)
        }
        f.target_figure_id = uint16(0)
    }

    function is_raided(id : int) : bool {
        if (id == int(f.id) || !is_standing(id)) {
            return false
        }
        let prey_type = figure_view(id).figure_type
        for (bystander in not_raided) {
            if (prey_type == bystander) {
                return false
            }
        }
        return true
    }

    function find_raid_target() : int {
        let tile = f.tile
        var nearest = 0
        var nearest_distance = settings.raid_hunt_distance + 1
        var id = 0
        while (true) {
            id = next_figure(id)
            if (id == 0) {
                break
            }
            if (!self.is_raided(id)) {
                continue
            }
            let other = figure_view(id)
            let offset = other.tile - tile
            var distance = max(abs(offset.x), abs(offset.y))
            if (other.targeted_by_figure_id != 0) {
                if (is_alive(other.targeted_by_figure_id)) {
                    distance *= 2
                } else {
                    set_targeted_by(id, 0)
                }
            }
            if (distance < nearest_distance) {
                nearest_distance = distance
                nearest = id
            }
        }
        return nearest
    }

    function look_for_raid_target() {
        self.release_target()
        let target_id = self.find_raid_target()
        if (target_id != 0) {
            f.target_figure_id = uint16(target_id)
            set_targeted_by(target_id, int(f.id))
            f.advance_action(Action.raid_chase)
            return
        }
        let herd = f.herd
        let tile = f.tile
        f.advance_action(Action.raid_investigate)
        f.set_destination(random_around_point(herd.in_use ? herd.tile : tile, tile, settings.raid_roam_step,
            settings.raid_roam_bias, settings.raid_roam_distance))
    }

    function raid_go_to(tile : Tile) {
        f.do_goto(tile, TERRAIN_USAGE_ANIMAL, int(Action.raid_look), int(Action.raid_look))
        let direction = int(f.direction)
        if (direction == DIR_CAN_NOT_REACH || direction == DIR_REROUTE) {
            f.direction = uint8(DIR_TOP_RIGHT)
            f.advance_action(Action.raid_look)
        }
    }

    function raid_attack(target_id : int) {
        let tile = f.tile
        let target_tile = figure_view(target_id).tile
        let direction = tile.direction_to(target_tile)
        f.direction = uint8(direction == DIR_NONE ? DIR_TOP_RIGHT : direction)
        if (target_tile != tile) {
            f.advance_action(Action.raid_chase)
            return
        }
        f.attack(target_id)
        if (!is_standing(target_id)) {
            self.release_target()
            f.route_remove()
            f.advance_action(Action.raid_look)
        }
    }

    function raid() {
        f.speed_multiplier = uint8(settings.raid_speed)
        let state = f.action
        let target_id = int(f.target_figure_id)
        if (state == Action.raid_chase) {
            f.speed_multiplier = uint8(settings.raid_chase_speed)
            if (!self.is_raided(target_id)) {
                self.release_target()
                f.advance_action(Action.raid_look)
            } elif (figure_view(target_id).tile == f.tile) {
                f.advance_action(Action.raid_attack)
            } else {
                self.raid_go_to(figure_view(target_id).tile)
            }
        } elif (state == Action.raid_attack) {
            if (is_standing(target_id)) {
                self.raid_attack(target_id)
            } else {
                self.release_target()
                f.advance_action(Action.raid_look)
            }
        } elif (state == Action.raid_investigate) {
            self.raid_go_to(f.destination)
        } else {
            self.look_for_raid_target()
        }
    }

    function create() {
        f.set_move_type(MOVE_TERRAIN)
        d.hunt_ticks = uint8(0)
        d.frame = uint8(0)
        d.curse_raid = uint8(0)
        d.frame_count = uint8(0)
        d.raid_days_left = uint16(0)
        d.move_step = uint8(0)
    }

    function post_load() {
        f.set_move_type(MOVE_TERRAIN)
        if (int(d.raid_days_left) == 0) {
            d.curse_raid = uint8(0)
        }
    }

    function before_poof() {
        self.release_target()
    }

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function start_raid(days : int) {
        start_curse_raid(*f, days)
    }

    function update_day() {
        if (int(d.curse_raid) == 0) {
            return
        }
        if (int(d.raid_days_left) > 0) {
            d.raid_days_left = uint16(int(d.raid_days_left) - 1)
        }
        if (int(d.raid_days_left) == 0) {
            f.poof()
        }
    }

    function action() {
        d.frame = uint8(int(d.frame) + 1)
        let frame_advanced = int(d.frame) >= int(d.frame_count)
        if (frame_advanced) {
            d.frame = uint8(0)
        }

        f.terrain_usage = uint8(TERRAIN_USAGE_ANIMAL)
        city_add_animal()
        f.set_move_type(MOVE_TERRAIN)
        f.use_cross_country = false
        f.roam_wander_freely = false
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)

        let state = f.action
        if (state != Action.corpse && !f.in_attack && int(d.curse_raid) != 0) {
            self.raid()
        } else {
            self.apply_action_frames()
            if (state == Action.corpse) {
                pass
            } elif (f.in_attack) {
                f.play_attack_sound()
                f.fight()
            } elif (state == Action.spawned) {
                self.leave_den()
                return
            } else {
                self.live(state, frame_advanced)
            }
        }

        if (int(d.frame) >= int(d.frame_count)) {
            d.frame = uint8(0)
        }
    }

    function animation() {
        let state = f.action
        if (state == Action.corpse || state == Action.dying) {
            f.set_animation("death")
        } elif (f.in_attack) {
            f.set_animation("attack")
        } else {
            let key = animation_of(state)
            if (key != "") {
                f.set_animation(f.known_animation(key))
            }
        }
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
        let last = max(0, f.animation_frames("death") - 1)
        let frame = clamp(int(f.wait_ticks), 0, last)
        let first = f.first_image("death")
        f.main_image_id = uint16(settings.death_has_directions ? first + frame * 8 + f.image_direction : first + frame)
    }

    function add_to_herd(var herd : Formation; var animal : Figure; wait_ticks : int) {
        animal.action_state = int16(Action.spawned)
        animal.formation_id = int16(herd.id)
        animal.wait_ticks = int16(wait_ticks)
    }

    function herd_spawn(var herd : Formation) {
        let home = herd.tile
        let count = int(herd.max_figures)
        herd.home = home
        herd.destination = home
        for (i in range(count)) {
            random_next()
            var spot = i
            for (tries in range(HERD_LAYOUT_SPOTS)) {
                if (is_passable(home + formation_layout_offset(FORMATION_TORTOISE, spot), settings.herd_impassable)) {
                    break
                }
                spot = spot + 1 < HERD_LAYOUT_SPOTS ? spot + 1 : 0
            }
            random_next()
            let den = home + formation_layout_offset(FORMATION_TORTOISE, spot)
            var animal = figure_create(herd.figure_type, den.inside() ? den : home, random_short() & 7)
            random_next()
            let wait = random_short() % settings.herd_spawn_wait_range
            self.add_to_herd(herd, *animal, wait * settings.herd_spawn_wait_factor)
            animal.index_in_formation = uint8(i)
        }
    }

    function breed(var herd : Formation) {
        random_next()
        let home = herd.home
        let first = random_short() % HERD_LAYOUT_SPOTS
        for (i in range(HERD_LAYOUT_SPOTS)) {
            let spot = (first + i) % HERD_LAYOUT_SPOTS
            let t = home + herd_layout_offset(spot)
            if (is_passable(t, settings.herd_impassable) && t.building_id() == 0) {
                random_next()
                let den = home + formation_layout_offset(FORMATION_TORTOISE, spot)
                var animal = figure_create(herd.figure_type, den, random_short() & 7)
                self.add_to_herd(herd, *animal, settings.herd_new_animal_wait)
                return
            }
        }
    }

    function roam(var herd : Formation) {
        var radius = settings.herd_roam_radius / 2
        if (radius != 0) {
            radius += random_crt() % radius
        }

        let destination = herd.destination
        let home = herd.home
        var target = home
        var wander = destination == home
        if (!wander) {
            random_next()
            wander = (random_short() & 7) != 0
        }
        if (wander) {
            target = find_quiet_tile(destination, radius, settings.herd_impassable)
            if (!target.valid) {
                return
            }
        }
        let spot = herd.free_spot_near(target)
        if (spot.valid) {
            herd.destination = spot
        }
    }

    function herd_update(var herd : Formation) {
        herd.max_figures = uint8(settings.herd_size)
        let count = int(herd.num_figures)
        if (count < settings.herd_size && (count != 0 || !settings.herd_spawn_only_when_present)) {
            herd.herd_spawn_delay = uint8(int(herd.herd_spawn_delay) + 1)
            if (int(herd.herd_spawn_delay) > settings.herd_spawn_delay) {
                herd.herd_spawn_delay = uint8(0)
                self.breed(herd)
            }
            return
        }

        herd.advance_ticks = herd.advance_ticks + 1
        if (herd.advance_ticks > settings.herd_move_delay) {
            herd.advance_ticks = 0
            herd.herd_direction = uint8(0)
            self.roam(herd)
        }
    }
}

[figure(type=asp)]
struct Asp : Predator {
    override settings = PredatorConfig(
        herd_size = 6, reset_frame_on_walk = true,
        rest_base_ticks = 50, no_tile_wait_random_ticks = 100, hunt_delay = 30, hunt_radius = 6,
        herd_spawn_delay = 16, herd_move_delay = 30, herd_roam_radius = 2
    )

    function config(var p : figure_static_params) {
        p.predator_config()
        p {
            herd_size = uint8(settings.herd_size)
            max_damage = 10
            attack_value = 5

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 0; max_frames = 12 }
                Anim attack { pack = Pack.expansion_spr; id = 1; max_frames = 6 }
                Anim death { pack = Pack.expansion_spr; id = 3; max_frames = 6; loop = false }
                Anim idle { pack = Pack.expansion_spr; id = 4; max_frames = 6 }
                Anim choose { pack = Pack.expansion_spr; id = 0; max_frames = 1 }
                Anim "return" { pack = Pack.expansion_spr; id = 0; max_frames = 1 }
                Anim look { pack = Pack.expansion_spr; id = 4; max_frames = 1 }
                Anim spawned { pack = Pack.expansion_spr; id = 0; max_frames = 8 }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 4 }
            }
        }
    }
}

[figure(type=lion)]
struct Lion : Predator {
    override settings = PredatorConfig(
        herd_size = 4, death_has_directions = true,
        rest_base_ticks = 150, rest_random_ticks = 200, arrival_rest_base_ticks = 150, no_tile_wait_ticks = 200,
        hunt_delay = 18, hunt_radius = 14,
        herd_spawn_delay = 12, herd_move_delay = 18, herd_roam_radius = 10, herd_spawn_only_when_present = true
    )

    function config(var p : figure_static_params) {
        p.predator_config()
        p {
            herd_size = uint8(settings.herd_size)
            max_damage = 12
            attack_value = 10

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 5; max_frames = 11 }
                Anim attack { pack = Pack.expansion_spr; id = 6; max_frames = 11 }
                Anim death { pack = Pack.expansion_spr; id = 7; max_frames = 6; loop = false }
                Anim rest { pack = Pack.expansion_spr; id = 8; max_frames = 10 }
                Anim idle { pack = Pack.expansion_spr; id = 9; max_frames = 4; duration = 2 }
                Anim choose { pack = Pack.expansion_spr; id = 5; max_frames = 1 }
                Anim arrival_idle { pack = Pack.expansion_spr; id = 9; max_frames = 4 }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 5 }
            }
        }
    }
}

[figure(type=scorpion)]
struct Scorpion : Predator {
    override settings = PredatorConfig(
        herd_size = 2, reset_frame_on_walk = true,
        no_tile_wait_random_ticks = 100, hunt_delay = 20, hunt_radius = 6,
        move_cycle = StepCycle(), prowl_cycle = StepCycle(ticks = 2, last_ticks = 2),
        herd_spawn_delay = 20, herd_move_delay = 20, herd_roam_radius = 7
    )

    function config(var p : figure_static_params) {
        p.predator_config()
        p {
            herd_size = uint8(settings.herd_size)
            max_damage = 7
            attack_value = 4

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 10; max_frames = 12 }
                Anim attack { pack = Pack.expansion_spr; id = 11; max_frames = 6 }
                Anim death { pack = Pack.expansion_spr; id = 13; max_frames = 6; loop = false }
                Anim idle { pack = Pack.expansion_spr; id = 14; max_frames = 6 }
                Anim choose { pack = Pack.expansion_spr; id = 10; max_frames = 1 }
                Anim "return" { pack = Pack.expansion_spr; id = 10; max_frames = 1 }
                Anim look { pack = Pack.expansion_spr; id = 14; max_frames = 1 }
                Anim spawned { pack = Pack.expansion_spr; id = 10; max_frames = 8 }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 2 }
            }
        }
    }
}
