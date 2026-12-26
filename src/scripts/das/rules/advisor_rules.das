module advisor_rules

[config_table]
function advisor_comment_rules(var rules : advisor_comment_rules_t) {
    with (rules) {
        sentiment_low = 50
        sentiment_fair = 100
        migration_max_armed_figures = 3
        migration_newcomers_strong = 5
        migration_percentage_strong = 80
        employment_balanced_unemployment = 5
        employment_balanced_workers_needed = 5
        unemployment_urgent = 17
        unemployment_serious = 10
        unemployment_important = 5
        labor_shortage_urgent = 20
        labor_shortage_serious = 10
        food_stocks_low_percent = 50
        food_supply_plenty_percent = 150
        food_supply_enough_percent = 110
        food_supply_barely_enough_percent = 95
        food_supply_slightly_short_percent = 85
        food_supply_short_percent = 70
        angry_god_mood = 40
        very_angry_god_mood = 20
        happy_god_mood = 60
        thefts_many = 10
        thefts_several = 5
        thefts_some = 2
        requests_counted = 5
        requests_some_max = 2
        requests_several_max = 4
    }
}

[config_table]
function chief_advisor_rules(var rules : chief_advisor_rules_t) {
    with (rules) {
        sentiment_white_from = 30
        sentiment_green_from = 50
        sentiment_cause_below = 50
        migration_max_armed_figures = 3
        migration_newcomers_strong = 5
        migration_percentage_strong = 80
        unemployment_urgent = 18
        unemployment_serious = 11
        unemployment_important = 6
        unemployment_tolerable = 1
        workers_needed_urgent = 21
        workers_needed_serious = 11
        workers_needed_important = 6
        employment_balanced_below = 6
        food_stocks_low_percent = 50
        food_supply_plenty_percent = 150
        food_supply_enough_percent = 110
        food_supply_barely_enough_percent = 95
        food_supply_slightly_short_percent = 85
        food_supply_short_percent = 70
        health_white_from = 20
        health_green_from = 30
        angry_god_mood = 30
        very_angry_god_mood = 20
        happy_god_mood = 70
        thefts_many = 10
        thefts_several = 5
        thefts_some = 2
        requests_counted = 5
        requests_some_max = 2
        requests_several_max = 4
        flood_quality_step = 20
    }
}
