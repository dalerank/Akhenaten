module predators

require figure_config
require prey

let not_raided = fixed_array(
    FigureType.asp, FigureType.scorpion, FigureType.lion, FigureType.hyena, FigureType.hippo,
    FigureType.crocodile, FigureType.antelope, FigureType.ostrich, FigureType.frog, FigureType.locust,
    FigureType.birds, FigureType.explosion, FigureType.standard_bearer, FigureType.trade_ship, FigureType.fishing_boat,
    FigureType.map_flag, FigureType.flotsam, FigureType.bubbles, FigureType.shipwreck, FigureType.indigenous_native,
    FigureType.tower_sentry, FigureType.native_trader, FigureType.arrow, FigureType.javelin, FigureType.bolt,
    FigureType.ballista, FigureType.creature
)

function add_steps(var cycle : cycle_list; steps : array<int>) {
    for (step in steps) {
        cycle.push(uint8(step))
    }
}

function predator_config(var p : predator_static_params) {
    with (p) {
        category = FigureCategory.hostile
        is_predator = true
        defense_value = 0
        missile_defense_value = int8(0)
        terrain_usage = TerrainUsage.animal
        speed_mult = uint8(1)
        dying_ticks = uint16(500)
        chase_ticks_per_ring = uint16(18)
        herd_spawn_wait_range = uint8(25)
        herd_spawn_wait_factor = uint8(4)
        herd_new_animal_wait = uint8(10)
        raid_hunt_distance = uint16(40)
        raid_chase_speed_mult = uint8(2)
        herd_blocked_terrain = uint(TERRAIN_ROCK | TERRAIN_GARDEN | TERRAIN_RUBBLE | TERRAIN_WALL | TERRAIN_GATEHOUSE
            | TERRAIN_DIKE | TERRAIN_ORE | TERRAIN_UNK_02 | TERRAIN_ROCK_NEAR_MONUMENT)
        herd_special_terrain = uint(TERRAIN_TREE | TERRAIN_ROCK | TERRAIN_WATER | TERRAIN_SHRUB | TERRAIN_GARDEN
            | TERRAIN_ROAD | TERRAIN_ELEVATION | TERRAIN_RUBBLE | TERRAIN_FLOODPLAIN | TERRAIN_MARSHLAND
            | TERRAIN_ORE | TERRAIN_UNK_02 | TERRAIN_DUNE | TERRAIN_DEEPWATER | TERRAIN_ROCK_NEAR_MONUMENT)
    }
    p.forbidden_prey.add_boats()
    for (bystander in not_raided) {
        p.raid_non_targets.push(bystander)
    }
}

[figure(type=asp)]
struct Asp : FigureRecord {
    function config(var p : predator_static_params) {
        p.predator_config()
        with (p) {
            herd_size = uint8(6)
            animations.walk = Anim(pack = Pack.expansion_spr, id = 0, max_frames = 12)
            animations.attack = Anim(pack = Pack.expansion_spr, id = 1, max_frames = 6)
            animations.death = Anim(pack = Pack.expansion_spr, id = 3, max_frames = 6, loop = false)
            animations.idle = Anim(pack = Pack.expansion_spr, id = 4, max_frames = 6)
            animations.choose = Anim(pack = Pack.expansion_spr, id = 0, max_frames = 1)
            fill(animations.add("return"), Anim(pack = Pack.expansion_spr, id = 0, max_frames = 1))
            animations.look = Anim(pack = Pack.expansion_spr, id = 4, max_frames = 1)
            animations.spawned = Anim(pack = Pack.expansion_spr, id = 0, max_frames = 8)
            animations.big_image = Anim(pack = Pack.expansion, id = 1, offset = 4)
            max_damage = 10
            attack_value = 5
            reset_frame_on_walk = true
            death_has_directions = false
            rest_base_ticks = uint16(50)
            rest_random_ticks = uint16(100)
            arrival_rest_base_ticks = uint16(0)
            no_tile_wait_ticks = uint16(0)
            no_tile_wait_random_ticks = uint16(100)
            hunt_delay = uint16(30)
            hunt_radius = uint16(6)
            herd_spawn_delay = uint8(16)
            herd_move_delay = uint8(30)
            herd_roam_radius = uint8(2)
            herd_spawn_only_when_present = false
            move_cycle.add_steps([1, 1, 1, 2])
            prowl_cycle.add_steps([2, 2, 3])
        }
    }
}

[figure(type=lion)]
struct Lion : FigureRecord {
    function config(var p : predator_static_params) {
        p.predator_config()
        with (p) {
            herd_size = uint8(4)
            animations.walk = Anim(pack = Pack.expansion_spr, id = 5, max_frames = 11)
            animations.attack = Anim(pack = Pack.expansion_spr, id = 6, max_frames = 11)
            animations.death = Anim(pack = Pack.expansion_spr, id = 7, max_frames = 6, loop = false)
            animations.rest = Anim(pack = Pack.expansion_spr, id = 8, max_frames = 10)
            animations.idle = Anim(pack = Pack.expansion_spr, id = 9, max_frames = 4, duration = 2)
            animations.choose = Anim(pack = Pack.expansion_spr, id = 5, max_frames = 1)
            animations.arrival_idle = Anim(pack = Pack.expansion_spr, id = 9, max_frames = 4)
            animations.big_image = Anim(pack = Pack.expansion, id = 1, offset = 5)
            max_damage = 12
            attack_value = 10
            reset_frame_on_walk = false
            death_has_directions = true
            rest_base_ticks = uint16(150)
            rest_random_ticks = uint16(200)
            arrival_rest_base_ticks = uint16(150)
            no_tile_wait_ticks = uint16(200)
            no_tile_wait_random_ticks = uint16(0)
            hunt_delay = uint16(18)
            hunt_radius = uint16(14)
            herd_spawn_delay = uint8(12)
            herd_move_delay = uint8(18)
            herd_roam_radius = uint8(10)
            herd_spawn_only_when_present = true
            move_cycle.add_steps([1, 1, 1, 2])
            prowl_cycle.add_steps([2, 2, 3])
        }
    }
}

[figure(type=scorpion)]
struct Scorpion : FigureRecord {
    function config(var p : predator_static_params) {
        p.predator_config()
        with (p) {
            herd_size = uint8(2)
            animations.walk = Anim(pack = Pack.expansion_spr, id = 10, max_frames = 12)
            animations.attack = Anim(pack = Pack.expansion_spr, id = 11, max_frames = 6)
            animations.death = Anim(pack = Pack.expansion_spr, id = 13, max_frames = 6, loop = false)
            animations.idle = Anim(pack = Pack.expansion_spr, id = 14, max_frames = 6)
            animations.choose = Anim(pack = Pack.expansion_spr, id = 10, max_frames = 1)
            fill(animations.add("return"), Anim(pack = Pack.expansion_spr, id = 10, max_frames = 1))
            animations.look = Anim(pack = Pack.expansion_spr, id = 14, max_frames = 1)
            animations.spawned = Anim(pack = Pack.expansion_spr, id = 10, max_frames = 8)
            animations.big_image = Anim(pack = Pack.expansion, id = 1, offset = 2)
            max_damage = 7
            attack_value = 4
            reset_frame_on_walk = true
            death_has_directions = false
            rest_base_ticks = uint16(0)
            rest_random_ticks = uint16(100)
            arrival_rest_base_ticks = uint16(0)
            no_tile_wait_ticks = uint16(0)
            no_tile_wait_random_ticks = uint16(100)
            hunt_delay = uint16(20)
            hunt_radius = uint16(6)
            herd_spawn_delay = uint8(20)
            herd_move_delay = uint8(20)
            herd_roam_radius = uint8(7)
            herd_spawn_only_when_present = false
            move_cycle.add_steps([1])
            prowl_cycle.add_steps([2])
        }
    }
}
