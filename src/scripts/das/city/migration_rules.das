module migration_rules

[config_table]
function migration_defaults(var rules : city_migration_defaults_t) {
    with (rules) {
        max_immigration_amount_per_batch = uint8(4)
        max_emigration_amount_per_batch = uint8(4)
        max_newcomers_per_update = uint8(12)
        max_leftovers_per_update = uint8(12)
    }
}

[config_table]
function migration_sentiment_influence(var steps : sentiment_step_t_list_16) {
    steps.add(sentiment = 71, percentage = 100)
    steps.add(sentiment = 61, percentage = 75)
    steps.add(sentiment = 50, percentage = 50)
    steps.add(sentiment = 41, percentage = 0)
    steps.add(sentiment = 31, percentage = -10)
    steps.add(sentiment = 21, percentage = -25)
    steps.add(sentiment = 0, percentage = -50)
}

[config_table]
function migration_unemployment_percentage(var steps : unemployment_step_t_list_16) {
    steps.add(unemployment = 100, percentage = -240)
    steps.add(unemployment = 90, percentage = -220)
    steps.add(unemployment = 80, percentage = -200)
    steps.add(unemployment = 70, percentage = -180)
    steps.add(unemployment = 60, percentage = -160)
    steps.add(unemployment = 50, percentage = -140)
    steps.add(unemployment = 40, percentage = -120)
    steps.add(unemployment = 30, percentage = -100)
    steps.add(unemployment = 25, percentage = -80)
    steps.add(unemployment = 20, percentage = -40)
    steps.add(unemployment = 15, percentage = -20)
    steps.add(unemployment = 10, percentage = -10)
    steps.add(unemployment = 0, percentage = 0)
}
