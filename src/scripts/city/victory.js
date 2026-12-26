log_info("akhenaten: city victory started")

city.victory = extend(__city_victory, {
    set_reason: __city_victory_set_goal

    houses_of_required_level: function() {
        var min_level = city.winning.housing_level.enabled ? city.winning.housing_level.goal : 0
        return city.count_houses_at_least(min_level)
    },

    is_housing_condition_met: function() {
        if (!city.winning.housing_count.enabled) {
            return true
        }
        return city.victory.houses_of_required_level() >= city.winning.housing_count.goal
    },

    end_year: __city_victory_end_year,
    defeat_options: __city_victory_defeat_options,
    lower_difficulty: __city_victory_lower_difficulty
})
