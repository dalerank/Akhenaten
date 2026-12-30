module mission_info

require engine_natives

let MAP_TEXTS = 44
let ERA_TEXTS = 20
let RECORD_TEXTS = 298
let MONTHS_TEXT = int2(148, 15)
let NO_BRIEFING = -1

struct BriefingTexts {
    campaigns : string
    missions : int2
    first_text : int
}

let BRIEFING_TEXTS = fixed_array(
    BriefingTexts(campaigns = "Pharaoh", missions = int2(0, 37), first_text = 200),
    BriefingTexts(campaigns = "Valley of the Kings, Ramses II", missions = int2(38, 44), first_text = 447),
    BriefingTexts(campaigns = "Ancient Conquerors, Cleopatra's Capital", missions = int2(45, 52), first_text = 439)
)

function briefing_text(id : int) : int {
    for (row in BRIEFING_TEXTS) {
        if (id >= row.missions.x && id <= row.missions.y) {
            return row.first_text + id - row.missions.x
        }
    }
    return NO_BRIEFING
}

[script_call]
function mission_title(id : int) : string {
    let title = lang_message_title_text(briefing_text(id))
    if (!empty(title)) {
        return title
    }
    let fallback = id < 0 ? "" : mission_card(id).selection_title
    return empty(fallback) ? "No title" : fallback
}

[script_call]
function mission_goal_lines() : string {
    if (city().open_play) {
        return loc(145, 0)
    }
    var lines = goal_line("culture", 129) + goal_line("prosperity", 130) + goal_line("kingdom", 132)
    lines += goal_line("population", 133)
    if (mission_goal("housing_count") > 0) {
        lines += "{mission_goal("housing_count")} {loc(29, mission_goal("housing_level"))}\n"
    }
    return lines
}

function goal_line(name : string; text_id : int) : string {
    let value = mission_goal(name)
    return value > 0 ? "{loc(MAP_TEXTS, text_id)} {value}\n" : ""
}

function start_year_text() : string {
    let year = city().start_year
    if (year < 0) {
        return "{-year} {loc(ERA_TEXTS, 0)}"
    }
    return game_locale_year_before_ad() != 0 ? "{year} {loc(ERA_TEXTS, 1)}" : "{loc(ERA_TEXTS, 1)} {year}"
}

function months_text(months : int) : string {
    return months >= 24 ? "{months / 12} {loc(RECORD_TEXTS, 9)}" : "{months} {loc(MONTHS_TEXT.x, MONTHS_TEXT.y)}"
}

function time_limit_text() : string {
    if (city().open_play) {
        return ""
    }
    let win & = unsafe(win_criteria())
    if (win.survival_time.enabled) {
        return "{loc(MAP_TEXTS, 55)}: {months_text(win.survival_time.years * 12)}"
    }
    return win.time_limit.enabled ? "{loc(MAP_TEXTS, 54)}: {months_text(win.time_limit.years * 12)}" : ""
}

function monument_goal_lines() : string {
    var lines = ""
    for (slot in 0..3) {
        if (monument_goal(slot) > 0) {
            lines += "{loc(198, monument_goal(slot))}\n"
        }
    }
    return empty(lines) ? loc(198, 0) : lines
}
