module victory

[config_table]
function victory_rules(var rules : victory_rules_t) {
    with (rules) {
        time_limit_extra_years.set(7, 2, 0, 0, 0)
        lost_population_extra_enemies = 2
        lost_population_fraction = 4
        lower_difficulty_max = 1
    }
}
