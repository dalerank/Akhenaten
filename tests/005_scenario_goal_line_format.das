require tests/integral_test

// Goal lines must not use '@' (invisible Julius prefix): the missing glyph became '?'.
// Map selection must omit the monuments rating (Pharaoh 0x0041E5C0 skips label 0x83).

[export]
function run_test() {
    set_win_criteria_culture_enabled(1)
    set_win_criteria_culture_goal(65)
    let line = mission_goal_lines()
    check(find(line, "@") < 0 && find(line, "?") < 0 && find(line, "65") >= 0, "the culture goal line: {line}")

    set_win_criteria_culture_enabled(0)
    set_win_criteria_prosperity_enabled(0)
    set_win_criteria_kingdom_enabled(0)
    set_win_criteria_population_enabled(0)
    set_win_criteria_housing_count_enabled(0)
    set_win_criteria_housing_level_enabled(0)
    set_win_criteria_monuments_enabled(1)
    set_win_criteria_monuments_goal(13)
    check_equal(win_criteria().monuments.goal, 13, "the monuments goal")
    check_equal(mission_goal_lines(), "", "the lines without the monuments rating")
}
