require tests/integral_test

let PANEL = "sidebar_window_expanded"
let CHIEF = "advisor_chief_window"
let FEATURE = "gameui_enhanced_nilometer"
let NUBT = 0
let PERWADJYT = 2

struct FloodQuality {
    quality : int
    text : int
}

let QUALITIES = fixed_array(
    FloodQuality(quality = 100, text = 197),
    FloodQuality(quality = 76, text = 196),
    FloodQuality(quality = 51, text = 195),
    FloodQuality(quality = 26, text = 194),
    FloodQuality(quality = 1, text = 193),
    FloodQuality(quality = 0, text = 192)
)

struct FloodPhase {
    state : FloodState
    key : string
    water : bool
}

let PHASES = fixed_array(
    FloodPhase(state = FloodState.imminent, key = "#flood_phase_imminent"),
    FloodPhase(state = FloodState.flooding, key = "#flood_phase_flooding", water = true),
    FloodPhase(state = FloodState.inundated, key = "#flood_phase_inundated", water = true),
    FloodPhase(state = FloodState.contracting, key = "#flood_phase_contracting", water = true),
    FloodPhase(state = FloodState.resting, key = "#flood_phase_resting"),
    FloodPhase(state = FloodState.farmable, key = "#flood_phase_farmable")
)

function panel_text(element : string) : string {
    test_draw_frames(1)
    return test_window_ui_text(PANEL, element)
}

function advisor_lines() : int {
    show_advisor(Advisor.chief)
    let lines = test_window_list_size(CHIEF, "chief_report_list")
    ui_window_city_show()
    test_pump_frames(2)
    return lines
}

function check_shown_with_floodplains() {
    set_city_floods_has_floodplains(true)
    check(city().nilometer_shown, "the nilometer is shown with floodplains")
    set_city_floods_has_floodplains(false)
    check(!city().nilometer_shown, "the nilometer is hidden without floodplains")
    set_city_floods_has_floodplains(true)
}

function check_feature() {
    set_feature(FEATURE, false)
    let plain = advisor_lines()
    set_city_floods_state(FloodState.imminent)
    let before = panel_text("nilometer_phase")
    check(before != loc("#flood_phase_imminent"), "the panel has no phase without the feature")

    set_feature(FEATURE, true)
    check_equal(panel_text("nilometer_phase"), loc("#flood_phase_imminent"), "the phase with the feature")
    check_equal(advisor_lines(), plain + 2, "the lines of the chief advisor with the feature")
}

function check_quality() {
    for (step in QUALITIES) {
        set_city_floods_quality_next(step.quality)
        let text = panel_text("nilometer_quality")
        check(starts_with(text, loc(61, step.text)), "the flood of {step.quality}: got {text}")
    }
}

function check_phases() {
    set_city_floods_flood_progress(5)
    for (phase in PHASES) {
        set_city_floods_state(phase.state)
        let level = phase.water ? " (25/30)" : ""
        check_equal(panel_text("nilometer_phase"), "{loc(phase.key)}{level}", "the panel in the phase {phase.state}")
    }
}

function check_water_level(progress, level : int) {
    set_city_floods_state(FloodState.flooding)
    set_city_floods_flood_progress(progress)
    check_equal(panel_text("nilometer_phase"), "{loc("#flood_phase_flooding")} ({level}/30)", "the water at {progress}")
}

function check_hidden_by_mission() {
    game_load_mission(NUBT, 0)
    set_city_floods_has_floodplains(true)
    check(city().nilometer_hidden && !city().nilometer_shown, "Nubt hides the nilometer")
    set_city_floods_state(FloodState.resting)
    let resting = loc("#flood_phase_resting")
    check(panel_text("nilometer_phase") != resting, "the panel has no phase in Nubt")
}

[export]
function run_test() {
    check(!game_feature_default_bool(FEATURE), "the nilometer is off by default")
    game_load_mission(PERWADJYT, 0)
    ui_window_city_show()
    check_shown_with_floodplains()
    check_feature()
    check_quality()
    check_phases()
    check_water_level(5, 25)
    check_water_level(40, 0)
    check_water_level(-3, 30)
    check_hidden_by_mission()
}
