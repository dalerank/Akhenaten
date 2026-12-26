module floods_text

require engine_natives public

function flood_quality_text(quality : int) : string {
    return loc(61, (
        quality == 100 ? 197
        : quality > 75 ? 196
        : quality > 50 ? 195
        : quality > 25 ? 194
        : quality > 0 ? 193
        : 192
    ))
}

function next_flood_text() : string {
    let quality = city_floods_expected_quality()
    let text = flood_quality_text(quality)
    return quality > 0 ? "{text} {loc(61, 204 + city_floods_expected_month())}" : text
}

function flood_phase_text() : string {
    let phases = fixed_array("farmable", "imminent", "flooding", "inundated", "contracting", "resting")
    let state = city().floods_state
    return loc("#flood_phase_{phases[state >= 1 && state <= 5 ? state : 0]}")
}

function flood_month_name() : string {
    return loc(160, 5 + clamp(city_floods_expected_month(), 0, 7) / 2)
}
