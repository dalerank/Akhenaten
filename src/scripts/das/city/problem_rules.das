module problem_rules

[config_table]
function city_problem_rules(var rules : city_problem_rules_t) {
    with (rules) {
        calm_weight = uint8(1)
        undefended_invasion_weight = uint8(8)
        health_below.add(value = 20, weight = 8)
        health_below.add(value = 30, weight = 6)
        health_below.add(value = 40, weight = 4)
        food_months_below.add(value = 1, weight = 6)
        food_months_below.add(value = 2, weight = 4)
        worker_shortage_above.add(value = 20, weight = 8)
        worker_shortage_above.add(value = 10, weight = 6)
        worker_shortage_above.add(value = 5, weight = 4)
        lowest_god_mood_below.add(value = 21, weight = 6)
        lowest_god_mood_below.add(value = 31, weight = 4)
        kingdom_below.add(value = 1, weight = 8)
        kingdom_below.add(value = 20, weight = 6)
        kingdom_below.add(value = 40, weight = 4)
        unemployment_above.add(value = 17, weight = 8)
        unemployment_above.add(value = 10, weight = 6)
        unemployment_above.add(value = 5, weight = 4)
        entertainment_below.add(value = 1, weight = 6)
        entertainment_below.add(value = 20, weight = 4)
    }
}
