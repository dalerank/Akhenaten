module speed_options

require engine_natives
require game/script_events

let STEP = 10
let FULL_SPEED = 100
let FAST_STEP = 100
let FASTEST_GAME = 1000
let SLOWEST_GAME = 10
let TICK_FUDGE_MS = 2
let MILLIS_PER_TICK = fixed_array(0, 20, 35, 55, 80, 110, 160, 240, 350, 500, 700)

function rounded_option(name : string) : int {
    return int(floor(game_option(name) + 0.5))
}

function step_option(name : string; increase : bool) {
    let speed = rounded_option(name) + (increase ? STEP : -STEP)
    set_game_option(name, float(clamp(speed, 0, FULL_SPEED)))
}

function next_game_speed(speed : int; increase : bool) : int {
    if (increase && speed >= FULL_SPEED) {
        return speed < FASTEST_GAME ? speed + FAST_STEP : speed
    }
    if (!increase && speed > FULL_SPEED) {
        return speed - FAST_STEP
    }
    return clamp(speed + (increase ? STEP : -STEP), SLOWEST_GAME, FULL_SPEED)
}

[on_event]
function on_scroll_speed(ev : event_change_scroll_speed) {
    step_option("gameopt_scroll_speed", ev.increase)
}

[on_event]
function on_middle_mouse_pan_speed(ev : event_change_middle_mouse_pan_speed) {
    step_option("gameopt_middle_mouse_pan_speed", ev.increase)
}

[on_event]
function on_clouds_speed(ev : event_change_clouds_speed) {
    step_option("gameopt_clouds_speed", ev.increase)
}

[on_event]
function on_game_speed(ev : event_change_gamespeed) {
    let speed = next_game_speed(rounded_option("gameopt_game_speed"), ev.increase)
    set_game_option("gameopt_game_speed", float(speed))
    emit(event_update_game_tick_timer(reserved = 0))
}

[on_event]
function on_update_tick_timer(ev : event_update_game_tick_timer) {
    let slowdown = (FULL_SPEED - min(rounded_option("gameopt_game_speed"), FULL_SPEED)) / STEP
    game_set_tick_timer_ms(MILLIS_PER_TICK[min(slowdown, length(MILLIS_PER_TICK) - 1)] + TICK_FUDGE_MS)
}

[on_event]
function on_toggle_pause(ev : event_toggle_pause) {
    game_set_paused(!game_paused())
}
