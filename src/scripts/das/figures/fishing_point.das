module fishing_point

require figure_config
require figure_data

enum Action {
    bubbles = 196
    jump = 197
}

struct Config {
    frames : int = 24
    first_frame_mask : int = 31
    pause : int = 25
    random_pause : int = 100
    progress_steps : int = 14
    bubbles : int = 5
    random_bubbles : int = 10
}

struct FishingPointData {
    offset : int16
    max_step : int16
    current_step : int16
    frame : uint8
    pause : uint8
    pause_ticks : uint8
}

let settings = Config()

let drift_offsets = fixed_array(
    int2(0, 0), int2(0, -2), int2(-2, 0), int2(1, 2), int2(2, 0), int2(-3, 1), int2(4, -3), int2(-2, 4), int2(0, 0)
)

[script_call]
function spawn_fishing_point(at : int2) : int {
    random_next()
    var f = figure_create(FigureType.fishing_point, Tile(at.x, at.y), DIR_TOP_RIGHT)
    let first_frame = random_crt() & settings.first_frame_mask
    if (int(f.id) == 0) {
        return 0
    }
    var d = f.data(type<FishingPointData>)
    d.frame = uint8(first_frame)
    d.pause = uint8(0)
    d.pause_ticks = uint8(0)
    f.set_animation_frame(random_byte() & 31)
    f.progress_on_tile = uint8(random_byte() & 7)
    f.advance_action(int(Action.bubbles))
    f.set_cross_country_destination(f.destination)
    f.set_animation("point")
    return int(f.id)
}

[figure(type=fishing_point)]
struct FishingPoint : FigureRecord {
    d : FishingPointData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            terrain_usage = TerrainUsage.any
            render_on_flat_tiles = true
            can_move_by_water = true

            animations {
                Anim point { pack = Pack.spr_ambient; id = 8; max_frames = 22; duration = 4 }
                Anim bubbles { pack = Pack.spr_ambient; id = 11; max_frames = 22; duration = 4 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 95 }
            }
        }
    }

    function splash() {
        if (int(d.frame) < settings.frames) {
            d.frame = uint8(int(d.frame) + 1)
            random_next()
            d.pause = uint8(random_crt() % settings.random_pause)
            return
        }
        d.frame = uint8(settings.frames)
        d.pause_ticks = uint8(int(d.pause_ticks) + 1)
        if (int(d.pause_ticks) >= int(d.pause) + settings.pause) {
            d.pause_ticks = uint8(0)
            d.frame = uint8(0)
        }
    }

    function drift(animation_finished : bool) {
        if (blood_river_active()) {
            return
        }
        let target = f.source_tile + drift_offsets[int(d.offset) % length(drift_offsets)]
        if (f.is_crossing && f.destination == target && f.crosses_only(TERRAIN_DEEPWATER)) {
            f.move_cross_country(1)
            return
        }
        if (!animation_finished) {
            return
        }
        let progress = int(f.progress_on_tile) + 1
        f.progress_on_tile = uint8(progress > settings.progress_steps ? 0 : progress)
        for (_ in range(length(drift_offsets))) {
            d.offset = int16((int(d.offset) + 1) % length(drift_offsets))
            if (f.turn_across(f.source_tile + drift_offsets[int(d.offset)], TERRAIN_DEEPWATER)) {
                break
            }
        }
    }

    function action() {
        self.splash()
        f.terrain_usage = uint8(TerrainUsage.any)
        f.use_cross_country = true
        let animation_finished = f.animation_frame == 0
        if (game_feature("gameplay_change_fishing_points_drift")) {
            self.drift(animation_finished)
        }
        if (!animation_finished) {
            return
        }
        let state = int(f.action_state)
        if (state == int(Action.bubbles)) {
            d.current_step = int16(int(d.current_step) + 1)
            if (int(d.current_step) > int(d.max_step)) {
                d.current_step = int16(0)
                f.advance_action(int(Action.jump))
            }
        } elif (state == int(Action.jump)) {
            f.advance_action(int(Action.bubbles))
            d.max_step = int16(settings.bubbles + int(d.pause) % settings.random_bubbles)
        }
    }

    function animation() {
        f.set_animation(int(f.action_state) == int(Action.jump) ? "point" : "bubbles")
    }

    function image() {
        f.main_image_id = uint16(f.animation_image())
    }
}
