module animals shared public

require tests/integral_test public

enum AnimalAction {
    choose = 8
    walk = 9
    move = 10
    dying = 12
    prowl = 13
    alert = 14
    flee = 16
    rest = 18
    idle = 19
    look_for_prey = 20
    chase = 21
    return_to_herd = 23
    spawned = 24
    animate = 26
    corpse = 149
}

let HERD_SPAWN_SPOTS = fixed_array(
    int2(0, 0), int2(0, -1), int2(1, 0), int2(0, 1), int2(-1, 0), int2(1, -1), int2(1, 1), int2(-1, 1),
    int2(-1, -1), int2(1, -1), int2(1, 1), int2(-1, 1), int2(-1, -1), int2(1, 0), int2(-1, 0), int2(0, 0)
)

let HERD_ROAMING_SPOTS = fixed_array(
    int2(0, 0), int2(2, 1), int2(-1, -1), int2(1, 1), int2(1, 0), int2(-1, 1), int2(3, 1), int2(-2, -1),
    int2(0, 2), int2(-4, 0), int2(-1, 3), int2(0, 3), int2(1, 4), int2(4, 0), int2(2, 3), int2(-3, 2)
)

let CORPSE_TICKS = 128
let DYING_TICKS = 500
let ORACLE_UPGRADE = 2
let FIGURE_STATE_DYING = 3
let HUNTERS = fixed_array(FigureType.ostrich_hunter, FigureType.antelope_hunter, FigureType.birds_hunter)

function unpack_tile(packed : int) : int2 {
    return int2(packed >> 16, packed & int(0xffff))
}

function find_herd_tile(kind : FigureType) : int2 {
    let packed = test_find_accessible_herd_tile(kind)
    if (packed < 0) {
        panic("no herd tile for {kind}")
    }
    return unpack_tile(packed)
}

function set_animal(id : int; action : AnimalAction; wait : int) {
    test_figure_set_action(id, int(action))
    test_figure_set_wait_ticks(id, wait)
}

function check_action(id : int; action : AnimalAction; what : string) : bool {
    let got = figure_get_action_state(id)
    return got == int(action) ? pass_check() : fail_check("{what}: the action {got}, want {action}")
}

function check_action(id : int; actions : array<AnimalAction>; what : string) : bool {
    let got = figure_get_action_state(id)
    for (action in actions) {
        if (got == int(action)) {
            return pass_check()
        }
    }
    return fail_check("{what}: the action {got}, want one of {actions}")
}

function check_animation(id : int; action : AnimalAction; animation : string) {
    test_figure_set_action(id, int(action))
    test_figure_update_animation(id)
    check_equal(figure_get_anim_key(id), animation, "the animation of {action}")
}

function check_appears(id : int) {
    set_animal(id, AnimalAction.spawned, 2)
    test_figure_action_perform(id)
    check_equal(test_figure_is_visible(id), 0, "the visibility of a new animal while it waits")
    test_figure_set_wait_ticks(id, 0)
    test_figure_action_perform(id)
    check_action(id, AnimalAction.choose, "after the wait of a new animal")
    check_equal(test_figure_is_visible(id), 1, "the visibility of a new animal after its wait")
}

function check_choice(id : int) {
    test_figure_set_action(id, int(AnimalAction.choose))
    test_figure_action_perform(id)
    check_action(id, [AnimalAction.rest, AnimalAction.idle], "the choice")
}

function check_rest_ends(id : int; walk : AnimalAction) {
    set_animal(id, AnimalAction.rest, 0)
    test_figure_action_perform(id)
    check_action(id, [walk, AnimalAction.rest], "after the rest")
    if (figure_get_action_state(id) == int(walk)) {
        let destination = figure_get_destination_tile(id)
        check(destination.x >= 0 && destination.y >= 0, "the walk has a destination, {destination}")
    }
}

function check_dies(id : int) {
    set_animal(id, AnimalAction.dying, DYING_TICKS)
    test_figure_action_perform(id)
    check_action(id, AnimalAction.corpse, "after the dying ticks")
}

function check_scared_by_damage(kind : FigureType) {
    city_remove_figures(int(kind))
    let animal = create_figure(kind, int2(20, 20))
    set_animal(animal, AnimalAction.rest, 50)
    test_figure_apply_damage(animal, 1)
    test_figure_action_perform(animal)
    check_action(animal, [AnimalAction.flee, AnimalAction.alert, AnimalAction.move], "a hurt animal")
    check(figure_is_scared(animal), "a hurt animal is scared")
}

function check_chase_ends(kind : FigureType; ticks : int) {
    city_remove_figures(int(kind))
    let animal = create_figure(kind, int2(20, 20))
    test_figure_set_wait_ticks(animal, 0)
    ticks_in_action(animal, AnimalAction.chase, ticks)
    check_action(animal, AnimalAction.return_to_herd, "after the chase")
}

function check_attack(beast, prey : int; tile : int2) {
    test_figure_set_action(beast, int(AnimalAction.rest))
    check_equal(test_figure_combat_attack_at(beast, tile.x, tile.y), 1, "the attack on a citizen on its tile")
    check_equal(test_figure_get_opponent_id(beast), prey, "its opponent")
}

function check_fight(kind : FigureType) {
    city_remove_figures(int(kind))
    city_remove_figures(int(FigureType.immigrant))
    let tile = int2(22, 22)
    let prey = create_figure(FigureType.immigrant, tile)
    let beast = create_figure(kind, tile)
    check_attack(beast, prey, tile)
    let healthy = test_figure_get_damage(prey)
    for (_ in range(16)) {
        test_figure_action_perform(beast)
    }
    let alive = test_figure_is_alive(prey) != 0
    check(test_figure_in_attack(beast) == 1 || !alive, "the attack goes on while the prey is alive")
    check(!alive || test_figure_get_damage(prey) > healthy, "the prey is hurt or dead")
}

function ticks_in_action(id : int; action : AnimalAction; ticks : int) : int {
    test_figure_set_action(id, int(action))
    for (tick in range(1, ticks + 1)) {
        test_figure_action_perform(id)
        if (figure_get_action_state(id) != int(action)) {
            return tick
        }
    }
    return 0
}

// Kill the prey instead of removing it: a removed figure stays on the tile grid until its own action runs,
// a corpse is never prey.
function with_prey(kind, prey_kind : FigureType; tile, prey_tile : int2; look : block<(beast, prey : int) : void>) {
    city_remove_animals()
    let beast = create_figure(kind, tile)
    let prey = create_figure(prey_kind, prey_tile)
    invoke(look, beast, prey)
    test_figure_kill(prey)
    city_remove_animals()
}

function check_bite(beast, prey : int; tile : int2; attack : int) {
    check_attack(beast, prey, tile)
    let healthy = test_figure_get_damage(prey)
    for (_ in range(30)) {
        if (test_figure_get_damage(prey) == healthy) {
            test_figure_action_perform(beast)
        }
    }
    check_equal(test_figure_get_damage(prey) - healthy, attack, "the damage of a bite")
}

struct HuntRules {
    delay : int
    radius : int
    attack : int
}

function check_predator_hunt(kind : FigureType; rules : HuntRules) {
    let tile = find_herd_tile(kind)
    let look = AnimalAction.look_for_prey
    with_prey(kind, FigureType.immigrant, tile, tile + int2(3, 0), $(beast, prey : int) {
        check_equal(ticks_in_action(beast, look, 2 * rules.delay), rules.delay, "the first search for prey")
        check_action(beast, AnimalAction.chase, "with a citizen near")
        check_equal(figure_get_target_figure_id(beast), prey, "the target of the chase")
        check_equal(test_figure_get_wait_ticks(beast), 18 * rules.radius, "the ticks of the chase")
    })

    let far = rules.radius + 1
    let far_tile = tile + int2(tile.x + far < map_size().x - 2 ? far : -far, 0)
    with_prey(kind, FigureType.immigrant, tile, far_tile, $(beast, prey : int) {
        let start = ticks_in_action(beast, look, 2 * rules.delay + 1)
        check_equal(start, 0, "the start of a hunt for a citizen {far} tiles away")
    })
    with_prey(kind, FigureType.fishing_boat, tile, tile + int2(1, 0), $(beast, prey : int) {
        check_equal(ticks_in_action(beast, look, rules.delay + 1), 0, "the start of a hunt for a boat")
    })
    with_prey(kind, FigureType.immigrant, tile, tile + int2(1, 0), $(beast, prey : int) {
        test_figure_set_wait_ticks(beast, 100)
        check_equal(ticks_in_action(beast, AnimalAction.idle, 40), 0, "the start of a hunt of an idle animal")
    })
    with_prey(kind, FigureType.immigrant, tile, tile, $(beast, prey : int) {
        check_bite(beast, prey, tile, rules.attack)
    })
}

struct HerdRules {
    size : int
    spawn_delay : int
    move_delay : int
    reach : int
    emptied_updates : int
    emptied_size : int
}

function living_herd(herd : int; kind : FigureType) : array<int> {
    var animals : array<int>
    for (i in range(16)) {
        let id = test_formation_figure(herd, i)
        if (id > 0 && figure_get_type(id) == int(kind) && test_figure_is_alive(id) != 0) {
            animals.push(id)
        }
    }
    return <- animals
}

function set_spawn_random() {
    test_random_set_state(int(0x1234567), int(0x7654321))
}

function check_new_herd(kind : FigureType; animals : array<int>; home : int2) {
    set_spawn_random()
    for (id, spot in animals, HERD_SPAWN_SPOTS) {
        for (_ in range(3)) {
            test_random_generate_next()
        }
        check_action(id, AnimalAction.spawned, "a new {kind}")
        check_equal(test_figure_get_wait_ticks(id), test_random_1_15bit() % 25 * 4, "the wait of a new {kind}")
        check_equal(int2(test_figure_tile_x(id), test_figure_tile_y(id)), home + spot, "the tile of a new {kind}")
    }
}

function check_respawn(herd : int; kind : FigureType; animals : array<int>; rules : HerdRules) {
    test_figure_kill(animals[rules.size - 1])
    for (update in range(1, rules.spawn_delay + 1)) {
        test_herd_update(herd)
        check_equal(length(living_herd(herd, kind)), rules.size - 1, "the herd after {update} updates")
    }
    test_herd_update(herd)
    let after <- living_herd(herd, kind)
    check_equal(length(after), rules.size, "the herd after the spawn delay")
    for (id in after) {
        if (find_index(animals, id) < 0) {
            check_action(id, AnimalAction.spawned, "the respawned {kind}")
            check_equal(test_figure_get_wait_ticks(id), 10, "the wait of the respawned {kind}")
        }
    }
}

function check_herd_moves(herd : int; rules : HerdRules) {
    let from = test_formation_destination(herd)
    for (update in range(1, rules.move_delay + 1)) {
        test_herd_update(herd)
        check_equal(test_formation_destination(herd), from, "the destination after {update} updates")
    }
    test_crt_srand(777)
    test_crt_sync_state31()
    let after_one_draw = test_crt_sync_state31()
    test_crt_srand(777)
    test_herd_update(herd)
    check_equal(test_crt_sync_state31(), after_one_draw, "a move takes one random number")
    let to = test_formation_destination(herd)
    check_not_equal(to, from, "the destination after the move delay")
    let moved = abs(unpack_tile(to) - unpack_tile(from))
    check(max(moved.x, moved.y) <= rules.reach, "the herd moves by {moved}, not more than {rules.reach}")
}

function check_predator_herd(kind : FigureType; rules : HerdRules) {
    city_remove_animals()
    let home = find_herd_tile(kind)
    set_spawn_random()
    let herd = test_create_herd(home.x, home.y, kind, rules.size)
    let animals <- living_herd(herd, kind)
    if (!check_equal(length(animals), rules.size, "the new herd")) {
        return
    }
    check_new_herd(kind, animals, home)
    check_respawn(herd, kind, animals, rules)
    check_herd_moves(herd, rules)

    for (id in living_herd(herd, kind)) {
        test_figure_kill(id)
    }
    for (_ in range(rules.emptied_updates)) {
        test_herd_update(herd)
    }
    check_equal(length(living_herd(herd, kind)), rules.emptied_size, "the emptied herd")
}

struct RestRules {
    base : int
    arrival_base : int
    random : int = 100
}

function create_lone_animal(kind : FigureType) : int {
    city_remove_animals()
    let home = map_center()
    check(!map_terrain_is(home, TERRAIN_WATER), "land in the middle of the map")
    let animal = test_formation_figure(test_create_herd(home.x, home.y, kind, 1), 0)
    check(animal != 0, "a herd with one {kind}")
    return animal
}

function next_random(count : int) : array<int> {
    var numbers : array<int>
    test_random_set_state(int(0x2468ace), int(0x1357bdf))
    for (_ in range(count)) {
        test_random_generate_next()
        numbers.push(test_random_1_15bit())
    }
    test_random_set_state(int(0x2468ace), int(0x1357bdf))
    return <- numbers
}

function roaming_spot(animal, index : int) : int2 {
    let center = test_formation_destination(test_figure_get_formation_id(animal))
    return unpack_tile(center) + HERD_ROAMING_SPOTS[index % 16]
}

function check_walk_to(animal : int; tile : int2; what : string) {
    set_animal(animal, AnimalAction.rest, 1)
    next_random(1)
    test_figure_action_perform(animal)
    check_action(animal, AnimalAction.walk, what)
    check_equal(figure_get_destination_tile(animal), tile, what)
}

function check_idle_cycle(animal : int; rest : RestRules) {
    set_animal(animal, AnimalAction.spawned, 2)
    test_figure_action_perform(animal)
    check_action(animal, AnimalAction.spawned, "a new animal waits")
    check_equal(test_figure_is_visible(animal), 0, "the visibility of a new animal while it waits")
    test_figure_action_perform(animal)
    check_action(animal, AnimalAction.choose, "after the wait of a new animal")

    let choice <- next_random(2)
    test_figure_action_perform(animal)
    check_action(animal, choice[0] % 2 == 1 ? AnimalAction.rest : AnimalAction.idle, "the choice")
    check_equal(test_figure_get_wait_ticks(animal), choice[1] % rest.random + rest.base, "the wait of the choice")

    set_animal(animal, AnimalAction.idle, 2)
    test_figure_action_perform(animal)
    check_action(animal, AnimalAction.idle, "one tick before the end of the idle wait")
    test_figure_action_perform(animal)
    check_action(animal, AnimalAction.choose, "after the idle wait")

    let first = next_random(1)[0]
    let spot = roaming_spot(animal, first)
    check_walk_to(animal, spot, "the drawn spot")
    map_terrain_add(spot, TERRAIN_GARDEN)
    check_walk_to(animal, roaming_spot(animal, first + 1), "the spot after a blocked one")
    map_terrain_remove(spot, TERRAIN_GARDEN)

    check(ticks_in_action(animal, AnimalAction.walk, 400) != 0, "the walk ends")
    check_action(animal, [AnimalAction.rest, AnimalAction.idle], "after the walk")
    let wait = test_figure_get_wait_ticks(animal)
    check(wait >= rest.arrival_base && wait < rest.arrival_base + rest.random, "the wait after the walk, {wait}")
}

function check_corpse(id : int) {
    test_figure_kill(id)
    test_figure_set_wait_ticks(id, 0)
    for (tick in range(1, CORPSE_TICKS)) {
        test_figure_action_perform_dying(id)
        if (!figure_is_valid(id) || figure_get_action_state(id) != int(AnimalAction.corpse)) {
            fail_check("no corpse on tick {tick}")
            return
        }
    }
    check_equal(figure_get_anim_key(id), "death", "the animation of the corpse")
    test_figure_action_perform_dying(id)
    check(!figure_is_valid(id), "the corpse is removed on tick {CORPSE_TICKS}")
}

function check_predator_death(kind : FigureType; hit_points : int) {
    city_remove_animals()
    let tile = find_herd_tile(kind)
    let killed = create_figure(kind, tile)
    check_equal(test_figure_max_damage(killed), hit_points, "the hit points of {kind}")
    check_corpse(killed)

    let dying = create_figure(kind, tile)
    set_animal(dying, AnimalAction.dying, DYING_TICKS - 1)
    test_figure_action_perform(dying)
    check_action(dying, AnimalAction.dying, "before the last dying tick")
    test_figure_action_perform(dying)
    check_action(dying, AnimalAction.corpse, "after the last dying tick")
}

function death_image(id, wait : int) : int {
    test_figure_set_wait_ticks(id, wait)
    return test_figure_death_frame(id)
}

function check_death_images(kind : FigureType; images_per_tick : int) {
    let dying = create_figure(kind, find_herd_tile(kind))
    test_figure_set_action(dying, int(AnimalAction.dying))
    test_figure_update_animation(dying)
    let second = death_image(dying, 2)
    check_equal(death_image(dying, 3) - second, images_per_tick, "the death image one tick later")
    check_equal(death_image(dying, 9) - second, 3 * images_per_tick, "the last death image")
}

function place_hunting_lodge() : int {
    test_set_treasury(10000)
    let lodge = test_building_place(BuildingType.hunting_lodge)
    check_building_placed(lodge, BuildingType.hunting_lodge)
    return lodge
}

function place_staffed_lodge() : int {
    let lodge = place_hunting_lodge()
    test_building_set_workers(lodge, 6)
    test_building_force_road_access(lodge)
    return lodge
}

function count_hunters() : int {
    var hunters = 0
    for (kind in HUNTERS) {
        hunters += test_count_figures(kind)
    }
    return hunters
}

function place_osiris_complex() : int {
    let complex = test_building_place(BuildingType.temple_complex_osiris)
    check_building_placed(complex, BuildingType.temple_complex_osiris)
    check_equal(city_temple_complex_id(int(BuildingType.temple_complex_osiris)), complex, "the Osiris complex of the city")
    return complex
}

struct Hunt {
    lodge : int
    tile : int2
    hunter : int
    prey : int
    others : int2
    hunting : bool
    killed : bool
    wrong_target : bool
    shots : int

    function add_animal(kind : FigureType; offset : int2) : int {
        let animal = create_figure(kind, tile + offset)
        test_figure_set_action(animal, int(AnimalAction.idle))
        test_figure_set_speed(animal, 0)
        return animal
    }

    function hold_animals() {
        test_figure_set_speed(prey, 0)
        for (i in range(2)) {
            if (others[i] != 0) {
                test_figure_set_speed(others[i], 0)
            }
        }
    }

    function is_hunting() : bool {
        if (!figure_is_valid(hunter)) {
            return false
        }
        let target = figure_get_target_figure_id(hunter)
        if (target != 0 && target != prey) {
            wrong_target = true
        }
        return figure_get_action_state(hunter) == int(OstrichHunterAction.hunt)
    }

    function wait_for_hunt() : bool {
        for (_ in range(30)) {
            test_pump_frames(1)
            if (self.is_hunting()) {
                return true
            }
        }
        return false
    }

    function shoot() {
        if (shots < 4) {
            if (test_hunter_force_shot(hunter) != 0) {
                shots++
            }
            test_pump_frames(20)
        }
    }

    function prey_is_gone() : bool {
        return (!figure_is_valid(prey) || figure_get_state(prey) == FIGURE_STATE_DYING
            || test_figure_get_damage(prey) >= 100)
    }

    function prey_is_hunted() : bool {
        let action = figure_get_action_state(prey)
        return self.prey_is_gone() || action == int(AnimalAction.dying) || action == int(AnimalAction.corpse)
    }

    function run(is_over : block<() : bool>) {
        for (_ in range(80)) {
            self.hold_animals()
            hunting = self.wait_for_hunt() || hunting
            if (hunting && !killed) {
                self.shoot()
            }
            killed = killed || self.prey_is_hunted()
            if (killed && invoke(is_over)) {
                break
            }
        }
        check(hunting, "the hunter hunts")
        check(killed, "the prey is killed after {shots} shots")
    }
}

function start_hunt(hunter_kind, prey_kind : FigureType; prey_distance : int) : Hunt {
    test_reload_city_session()
    var hunt = Hunt()
    hunt.lodge = place_hunting_lodge()
    hunt.tile = building_tile(hunt.lodge)
    hunt.prey = hunt.add_animal(prey_kind, int2(prey_distance, 0))
    hunt.hunter = create_figure(hunter_kind, hunt.tile + int2(4, 0))
    test_figure_set_home(hunt.hunter, hunt.lodge)
    test_figure_set_action(hunt.hunter, int(OstrichHunterAction.recalculate))
    return hunt
}

function lodge_meat(lodge : int) : int {
    return get_building(lodge).stored_resource(Resource.gamemeat)
}
