module locust

require plague_random
require figure_data
require figure_config
require ../buildings/farm.das

enum Action {
    waiting = 120
    going_to_field = 121
    eating = 122
    flying_off = 123
}

struct Config {
    countdown_after_plague : int = 2632
    countdown_fly_off : int = 1000
    months_before_flood : int = 2
    locusts_per_farm : int = 9
    square_side : int = 3
    max_start_delay : int = 300
    happiness_loss : int = 15
}

struct LocustData {
    farm_id : uint16
}

let settings = Config()

[script_call]
function start_locust_plague() {
    plagues().locusts_countdown = -1
    houses_change_happiness(-settings.happiness_loss)
}

function strikes_in(month : int) : bool {
    let before_flood = flood_season_month() - 1
    let flood_month = before_flood < 0 ? before_flood + 12 : before_flood
    let strike = month + settings.months_before_flood
    return flood_month == strike || flood_month == strike - 12
}

function swarm(farm : Building) : int {
    let width = map_size().x
    var count = 0
    for (i in range(settings.locusts_per_farm)) {
        let offset = random_15bit() % max(1, width / 4)
        var f = figure_create(FigureType.locust, Tile(width * 7 / 8 - offset, width * 3 / 8 - offset), DIR_TOP_RIGHT)
        if (!f.alive) {
            continue
        }
        data(*f, type<LocustData>).farm_id = uint16(int(farm.id))
        f.wait_ticks = int16(random_15bit() % settings.max_start_delay)
        f.set_destination(farm.tile + int2(i / settings.square_side, i % settings.square_side))
        count++
    }
    return count
}

[script_call]
function locusts_month(month : int) {
    if (plagues().locusts_countdown != -1 || !strikes_in(month)) {
        return
    }
    plagues().locusts_countdown = settings.countdown_after_plague
    var locusts = 0
    for (id in range(1, MAX_BUILDINGS)) {
        var farm & = unsafe(get_building(id))
        if (farm.state != BuildingState.unused && farm.is_farm) {
            locusts += swarm(farm)
            dismiss_laborer(farm)
        }
    }
    play_soundtrack("plague_locusts")
    log_info("[disaster] locusts hit the farms, locusts={locusts} countdown={plagues().locusts_countdown}")
}

[figure(type=locust)]
struct Locust : FigureRecord {
    d : LocustData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            minimap_color = MinimapFigureColor.animal
            max_damage = 10
            attack_value = 0
            terrain_usage = TerrainUsage.anywhere

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 30; max_frames = 6 }
                Anim eating { pack = Pack.expansion_spr; id = 32; max_frames = 6 }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 7 }
            }
        }
    }

    function create() {
        f.terrain_usage = uint8(TerrainUsage.anywhere)
        f.set_move_type(MOVE_AMPHIBIAN)
        f.advance_action(int(Action.waiting))
    }

    function wait() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.restart_animation()
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) >= 1) {
            return
        }
        if (f.route_add()) {
            f.advance_action(int(Action.going_to_field))
        } else {
            f.poof()
        }
    }

    function fly() : int {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.move_ticks(int(f.speed_multiplier))
        return int(f.direction)
    }

    function go_to(var field : Building) {
        let direction = self.fly()
        if (direction == DIR_REROUTE) {
            f.advance_action(int(Action.waiting))
            f.wait_ticks = int16(1)
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH) {
            field.distance_from_entry = int16(0)
            f.poof()
        } elif (direction == DIR_NONE) {
            f.advance_action(int(Action.eating))
            f.set_destination(field.tile)
        }
    }

    function eat(var field : Building) {
        let countdown = plagues().locusts_countdown
        let cap = max(0, countdown - settings.countdown_fly_off)
        if (field.progress > cap) {
            field.progress = cap
            field.update_farm_tiles()
        }
        if (countdown <= settings.countdown_fly_off) {
            let width = map_size().x
            let offset = random_15bit() % max(1, width / 4)
            f.set_destination(Tile(width * 3 / 8 - offset + 2, width * 7 / 8 - offset - 2))
            f.roam_length = int16(0)
            f.advance_action(int(Action.flying_off))
        }
    }

    function fly_off() {
        let direction = self.fly()
        if (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH || direction == DIR_NONE) {
            f.poof()
        }
    }

    function action() {
        f.terrain_usage = uint8(TerrainUsage.anywhere)
        var field & = unsafe(get_building(int(d.farm_id)))
        if (field.state != BuildingState.valid && field.state != BuildingState.mothballed) {
            f.poof()
            return
        }
        let state = int(f.action_state)
        if (state == int(Action.waiting)) {
            self.wait()
        } elif (state == int(Action.going_to_field)) {
            self.go_to(field)
        } elif (state == int(Action.eating)) {
            self.eat(field)
        } elif (state == int(Action.flying_off)) {
            self.fly_off()
        } elif (state != ACTION_CORPSE) {
            f.advance_action(int(Action.waiting))
        }
    }

    function animation() {
        f.set_animation(int(f.action_state) == int(Action.eating) ? "eating" : "walk")
    }

    function image() {
        f.main_image_id = uint16(f.animation_image())
    }
}
