// Goal lines must not use '@' (invisible Julius prefix) — missing glyph became '?'.
// Map-selection must omit monuments rating (Pharaoh 0x0041E5C0 skips label 0x83).

function run_test() {
    __win_criteria.culture.enabled = true
    __win_criteria.culture.goal = 65
    var line = __das_call('mission_goal_lines')
    var ok = line.indexOf("@") < 0 && line.indexOf("?") < 0 && line.indexOf("65") >= 0
    __log_info_native(ok
        ? "[goal-line] ok: " + line
        : "[goal-line] fail: " + line)

    // Bridges-style: monuments rating 13 alone. Selection panel must not print it.
    __win_criteria.culture.enabled = false
    __win_criteria.prosperity.enabled = false
    __win_criteria.kingdom.enabled = false
    __win_criteria.population.enabled = false
    __win_criteria.housing_count.enabled = false
    __win_criteria.housing_level.enabled = false
    __win_criteria.monuments.enabled = true
    __win_criteria.monuments.goal = 13

    var mon_ok = scenario.monuments_goal == 13
    var lines = __das_call('mission_goal_lines')
    __log_info_native(mon_ok && lines == ""
        ? "[goal-line] no-monument-rating ok: mon=" + scenario.monuments_goal
        : "[goal-line] no-monument-rating fail: [" + lines + "] mon=" + scenario.monuments_goal)

    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog("[goal-line] ok")
        && __test_find_inlog("[goal-line] no-monument-rating ok")
}
