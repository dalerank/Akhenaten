module frog

require service_walker
require plague_random
require figure_data
require figure_config

enum Action {
    waiting = 120
    going_to_house = 121
    entering_house = 122
}

struct Config {
    house_chance : int = 50
    people_percent : int = 65
    max_start_delay : int = 150
    road_radius : int = 2
    move_chance : int = 50
    ticks_per_amount : int = 816
    happiness_loss : int = 15
    ptah_curse_amount : int = 6
    days_in_month : int = 16
    ticks_in_month : int = 50 * 16
    max_infest_days : int = 255
}

struct FrogData {
    house_id : uint16
}

let settings = Config()

let frog_jokes = fixed_array(
    "ribbit", "plague", "pad", "pharaoh", "flies", "happy",
    "croak", "swarm", "happiness", "nile", "amphibious", "meta"
)

function straight_distance(a, b : Tile) : int {
    let dx = a.x - b.x
    let dy = a.y - b.y
    return int(sqrt(float(dx * dx + dy * dy)))
}

function find_water(from : Tile) : Tile {
    let size = map_size()
    let limit = max(size.x, size.y)
    let marsh = nearest_terrain(from, TERRAIN_MARSHLAND, limit)
    let water = nearest_terrain(from, TERRAIN_WATER, limit)
    let to_marsh = marsh.valid ? straight_distance(from, marsh) : limit
    let to_water = water.valid ? straight_distance(from, water) : limit
    if (to_marsh > to_water && to_water < limit) {
        return water
    }
    if (to_marsh < to_water && to_marsh < limit) {
        return marsh
    }
    return Tile()
}

[script_call]
function create_frog(house_id : int; at : int2) : int {
    var house & = unsafe(get_building(house_id))
    var f = figure_create(FigureType.frog, Tile(at.x, at.y), DIR_TOP_RIGHT)
    if (!f.alive) {
        return 0
    }
    data(*f, type<FrogData>).house_id = uint16(house_id)
    house.fill_slot(BuildingSlot.immigrant, *f)
    f.wait_ticks = int16(random_15bit() % settings.max_start_delay)
    let id = int(f.id)
    log_info("Created frog {id} at: {at.x}, {at.y}, headed for building: {house_id}")
    return id
}

function infest_by_chance(house : Building) {
    if (random_15bit() % 100 >= settings.house_chance) {
        return
    }
    let water = find_water(house.tile)
    if (water.valid) {
        create_frog(int(house.id), int2(water.x, water.y))
    }
}

[script_call]
function infest_house(house_id : int) {
    var house & = unsafe(get_building(house_id))
    if (house.is_lived_in) {
        let months = plagues().frogs_countdown / settings.ticks_in_month
        house.infest(clamp(max(1, months) * settings.days_in_month, 1, settings.max_infest_days))
    }
}

[script_call]
function start_frog_plague(amount : int) {
    plagues().frogs_countdown = amount * settings.ticks_per_amount
    var houses : array<int>
    var level = 0
    var people = 0
    each_house($(var b : Building) {
        if (b.is_lived_in) {
            houses.push(int(b.id))
            level = max(level, int(b.building_type))
            people += b.house_population
        }
    })
    let target = people * settings.people_percent / 100
    var sum = 0
    while (level >= int(BuildingType.house_crude_hut) && sum < target) {
        for (id in houses) {
            let house & = unsafe(get_building(id))
            if (int(house.building_type) == level) {
                sum += house.house_population
                if (sum <= target) {
                    infest_by_chance(house)
                }
            }
        }
        level--
    }
    play_soundtrack("plague_frogs")
    houses_change_happiness(-settings.happiness_loss)
    log_info("[disaster] frogs amount={amount} countdown={plagues().frogs_countdown} target={target}")
}

[script_call]
function start_ptah_frogs() {
    start_frog_plague(settings.ptah_curse_amount)
}

[figure(type=frog)]
struct Frog : ServiceWalker {
    d : FrogData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            minimap_color = MinimapFigureColor.animal
            max_damage = 10
            attack_value = 0
            terrain_usage = TerrainUsage.amphibia

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 22; max_frames = 9 }
                Anim death { pack = Pack.expansion_spr; id = 25; max_frames = 6; loop = false }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 6 }
                Anim icon { pack = Pack.expansion; id = 32 }
            }

            sounds.add_quotes("frog_joke", frog_jokes)
        }
    }

    function hop() {
        f.terrain_usage = uint8(TerrainUsage.amphibia)
        f.set_move_type(MOVE_AMPHIBIAN)
    }

    function create() {
        self.hop()
        f.advance_action(int(Action.waiting))
    }

    function post_load() {
        self.hop()
    }

    function wait(house : Building) {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) > 0) {
            return
        }
        let road = house.closest_road(settings.road_radius)
        if (!road.valid) {
            f.poof()
            return
        }
        f.set_destination(road)
        f.roam_length = int16(0)
        f.advance_action(int(Action.going_to_house))
    }

    function go_to(var house : Building) {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        if (random_15bit() % 100 < settings.move_chance) {
            f.move_ticks(int(f.speed_multiplier))
        }
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.advance_action(int(Action.waiting))
            f.wait_ticks = int16(1)
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH) {
            house.clear_slot(BuildingSlot.immigrant)
            house.distance_from_entry = int16(0)
            f.poof()
        } elif (direction == DIR_NONE) {
            f.advance_action(int(Action.entering_house))
            f.set_destination(house.tile)
            f.set_cross_country_destination(house.tile)
            f.roam_length = int16(0)
        }
    }

    function enter(var house : Building) {
        f.use_cross_country = true
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        if (f.move_cross_country(1)) {
            infest_house(int(house.id))
            house.clear_slot(BuildingSlot.immigrant)
            f.poof()
            return
        }
        f.set_flag(FIGURE_FLAG_INVISIBLE, int(f.in_building_wait_ticks) != 0)
    }

    function action() {
        self.hop()
        var house & = unsafe(get_building(int(d.house_id)))
        if (!house.is_lived_in || !house.slot_holds(BuildingSlot.immigrant, *f)) {
            f.poof()
            return
        }
        let state = int(f.action_state)
        if (state == int(Action.waiting)) {
            self.wait(house)
        } elif (state == int(Action.going_to_house)) {
            self.go_to(house)
        } elif (state == int(Action.entering_house)) {
            self.enter(house)
        } elif (state != ACTION_CORPSE) {
            f.advance_action(int(Action.waiting))
        }
    }

    function animation() {
        f.set_animation(int(f.action_state) == ACTION_CORPSE || !f.alive ? "death" : "walk")
    }

    function phrase_key() : string {
        return "frog_joke_{frog_jokes[crt_random(length(frog_jokes))]}"
    }
}
