module flotsam

require service_walker
require figure_data
require figure_config

enum Kind {
    bobbing = 0
    debris_a = 1
    debris_b = 2
    sinking = 3
}

enum Action {
    waiting = 8
    floating = 9
}

struct Config {
    max_alive : int = 1
    spawn_chance_pct : int = 12
}

struct FlotsamData {
    frame : int16
    skip_tick : bool
}

let settings = Config()
let SUNK = -1
let bob_frames = fixed_array(0, 1, 2, 3, 4, 4, 4, 3, 2, 1, 0, 0)
let debris_frames = fixed_array(0, 1, 1, 2, 2, 3, 3, 4, 4, 4, 3, 2, 1, 0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 0)
let sinking_frames = fixed_array(
    0, 0, 1, 1, 2, 2, 3, 3, 4, 4, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK, SUNK
)

let kinds = fixed_array(
    Kind.sinking, Kind.debris_a, Kind.sinking, Kind.debris_b, Kind.debris_a,
    Kind.sinking, Kind.debris_b, Kind.sinking, Kind.debris_b, Kind.debris_a,
    Kind.sinking, Kind.sinking, Kind.debris_b, Kind.sinking, Kind.sinking,
    Kind.sinking, Kind.debris_a, Kind.debris_b, Kind.bobbing, Kind.debris_a
)

let plato_quotes = fixed_array(
    "unexamined", "cave", "wise", "courage", "knowledge", "opinion",
    "love", "justice", "music", "ignorance", "excess", "war",
    "meta"
)

function river_ready() : bool {
    return river_entry().valid && river_exit().valid && mission().flotsam_enabled
}

function count_alive() : int {
    var count = 0
    for (id in range(1, MAX_FIGURES)) {
        let other = figure_view(id)
        if (other.alive && other.figure_type == FigureType.flotsam) {
            count++
        }
    }
    return count
}

[script_call]
function spawn_flotsam(kind : int) : int {
    if (!river_ready() || count_alive() >= settings.max_alive) {
        return 0
    }
    var f = figure_create(FigureType.flotsam, river_entry(), DIR_TOP_RIGHT)
    let id = int(f.id)
    if (id <= 0) {
        return 0
    }
    let given = kind >= int(Kind.bobbing) && kind <= int(Kind.sinking)
    f.set_resource(given ? kind : int(kinds[random_crt() % length(kinds)]))
    f.wait_ticks = int16(0)
    f.set_destination(river_exit())
    f.advance_action(int(Action.floating))
    f.set_flag(FIGURE_FLAG_INVISIBLE, false)
    return id
}

[script_call]
function flotsam_day() {
    if (!game_feature("gameplay_city_flotsam_enabled") || !river_ready()) {
        return
    }
    if (random_crt() % 100 < settings.spawn_chance_pct) {
        spawn_flotsam(-1)
    }
}

[figure(type=flotsam)]
struct Flotsam : ServiceWalker {
    d : FlotsamData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.general; id = 153 }
                Anim debris_a { pack = Pack.general; id = 154 }
                Anim debris_b { pack = Pack.general; id = 155 }
                Anim sinking { pack = Pack.general; id = 156 }
                Anim special { pack = Pack.general; id = 163 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.flotsam) }
            }

            sounds.add_quotes("flotsam_plato", plato_quotes)
        }
    }

    function create() {
        f.set_move_type(MOVE_DEEPWATER)
    }

    function wait() {
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) < 1) {
            f.advance_action(int(Action.floating))
            f.wait_ticks = int16(0)
            f.set_destination(river_exit())
        }
    }

    function float_on() {
        d.skip_tick = !d.skip_tick
        if (!d.skip_tick) {
            return
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        f.move_ticks(1)
        f.height_adjusted_ticks = uint8(0)
        let direction = int(f.direction)
        if (direction == DIR_NONE || direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }

    function action() {
        f.set_move_type(MOVE_DEEPWATER)
        if (!river_exit().valid) {
            f.poof()
            return
        }
        f.terrain_usage = uint8(TerrainUsage.any)
        let state = int(f.action_state)
        if (state == int(Action.waiting)) {
            self.wait()
        } elif (state == int(Action.floating)) {
            self.float_on()
        } else {
            f.poof()
        }
        if (f.alive) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, int(f.action_state) != int(Action.floating))
        }
    }

    function animation() {
        let frames = int(f.resource) == int(Kind.bobbing) ? length(bob_frames) : length(debris_frames)
        let next = int(d.frame) + 1
        d.frame = int16(next < 0 || next >= frames ? 0 : next)
    }

    function show(key : string; frame : int) {
        if (frame == SUNK) {
            f.main_image_id = uint16(0)
            f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            return
        }
        f.main_image_id = uint16(f.first_image(key) + frame)
        if (int(f.action_state) == int(Action.floating)) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        }
    }

    function image() {
        let kind = int(f.resource)
        let frame = int(d.frame)
        if (kind == int(Kind.debris_a)) {
            self.show("debris_a", debris_frames[frame % length(debris_frames)])
        } elif (kind == int(Kind.debris_b)) {
            self.show("debris_b", debris_frames[frame % length(debris_frames)])
        } elif (kind == int(Kind.sinking)) {
            self.show("sinking", sinking_frames[frame % length(sinking_frames)])
        } else {
            self.show(int(f.min_max_seen) != 0 ? "special" : "walk", bob_frames[frame % length(bob_frames)])
        }
    }

    function phrase_key() : string {
        return "flotsam_plato_{plato_quotes[crt_random(length(plato_quotes))]}"
    }
}
