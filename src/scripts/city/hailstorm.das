module hailstorm

require engine_natives
require game/script_events

struct HailTarget {
    kind : FigureType
    chance : int
}

struct HailstormChances {
    just_created : int = 25
    soldier : int = 50
    enemy : int = 50
    boat : int = 50
    other : int = 75
}

struct HailstormConfig {
    chances : HailstormChances = HailstormChances()
    created_action : int = 8
    happiness_loss : int = 15
    ticks : int = 408
}

struct HailstormLook {
    ticks_between_flashes : int = 136
    flash_ticks : int = 9
    flash_flicker : int2 = int2(-66, 58)
    sky_height : int = 30
    darkness : uint = 0x80000000
    hailstone_color : uint = 0xffffffff
    hailstone_step : int = 128
}

let settings = HailstormConfig()
let look = HailstormLook()

let animal_chances = fixed_array<HailTarget>(
    HailTarget(kind = FigureType.crocodile, chance = 50),
    HailTarget(kind = FigureType.hyena, chance = 50),
    HailTarget(kind = FigureType.hippo, chance = 50),
    HailTarget(kind = FigureType.asp, chance = 50),
    HailTarget(kind = FigureType.lion, chance = 50),
    HailTarget(kind = FigureType.scorpion, chance = 50)
)

function hail_chance(var f : Figure) : int {
    let chances = settings.chances
    if (int(f.action_state) == settings.created_action) {
        return chances.just_created
    }
    if (f.is_soldier) {
        return chances.soldier
    }
    if (f.is_enemy) {
        return chances.enemy
    }
    for (animal in animal_chances) {
        if (f.figure_type == animal.kind) {
            return animal.chance
        }
    }
    return f.is_boat ? chances.boat : chances.other
}

[script_call]
function start_hailstorm() {
    var killed = 0
    for (id in range(1, MAX_FIGURES)) {
        if (!figure_view(id).valid) {
            continue
        }
        var f & = unsafe(get_figure(id))
        random_next()
        let roll = random_short() % 100
        if (roll <= hail_chance(f) && f.alive) {
            f.kill()
            killed++
        }
    }
    play_soundtrack("plague_hailstorm")
    houses_change_happiness(-settings.happiness_loss)
    plagues().hailstorm_countdown = settings.ticks
    log_info("[disaster] hailstorm killed={killed}")
}

struct FlashLight {
    brightness : int
    limits : int2 = int2(0, 255)
}

function flash_step(countdown : int) : int {
    let period = look.ticks_between_flashes
    return (period - countdown % period) % period
}

function flash_light(countdown, steps : int) : FlashLight {
    let flicker = look.flash_flicker
    let storm = uint(game_simtime_absolute_tick(true) + countdown)
    let flash = uint(countdown + steps)
    var light = FlashLight()
    for (step in range(steps + 1)) {
        let change = flicker.x + int(random_hash(storm, flash, uint(step)) % uint(flicker.y - flicker.x + 1))
        light.brightness += change
        light.limits = clamp(light.limits + int2(change), int2(0), int2(255))
    }
    return light
}

[on_event]
function draw_hailstorm(ev : event_draw_hud) {
    let countdown = plagues().hailstorm_countdown
    if (countdown <= 0 || !window_is_city_view()) {
        return
    }
    let view = camera_view_rect()
    let top = max(view.y, look.sky_height)
    let pos = int2(view.x, top)
    let size = int2(view.z, view.y + view.w - top)
    let step = flash_step(countdown)
    if (step < look.flash_ticks) {
        let light = flash_light(countdown, step)
        ui_turn_grey(pos, size, light.brightness, light.limits)
        return
    }
    ui_fill_rect(pos, size - int2(1), look.darkness)
    ui_dot_rows(pos, size, look.hailstone_step, uint(countdown), look.hailstone_color)
}
