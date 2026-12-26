module rating_rules

[config_table]
function culture_rating(var rating : culture_rating_params_t) {
    with (rating) {
        records.add(coverage = "jugglers", points = [5, 15, 25, 40, 55, 75, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "musicians", points = [10, 20, 30, 45, 60, 80, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "dancers", points = [15, 25, 35, 50, 65, 85, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "senet", points = [50, 55, 65, 75, 85, 95, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "zoo", points = [70, 75, 80, 85, 90, 95, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "religion", points = [0, 10, 25, 40, 60, 85, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "school", points = [40, 45, 50, 60, 75, 85, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "library", points = [60, 65, 70, 75, 80, 90, 100], limits = [0, 20, 40, 60, 80, 100])
        records.add(coverage = "dentist", points = [15, 20, 25, 35, 50, 65, 100], limits = [0, 20, 40, 60, 80, 90])
        records.add(coverage = "physician", points = [20, 25, 30, 40, 55, 70, 100], limits = [0, 20, 40, 60, 80, 90])
        records.add(coverage = "mortuary", points = [35, 45, 55, 70, 85, 100, 100], limits = [0, 20, 40, 60, 80, 100])
        bonus_limits.set([0, 20, 40, 60, 80, 100])
        bonus_margin = 30
        bonus_points = 5
    }
}

[config_table]
function prosperity_rating(var rating : prosperity_rating_params_t) {
    with (rating) {
        months.set([0, 3, 6, 9])
        finance_profit = 5
        finance_construction_profit = 3
        finance_loss = -8
        finance_construction_loss = -5
        trade = 1
        workers_needed = -1
        unemployment_low = 5
        unemployment_low_change = 2
        unemployment_limits.set([5, 10, 15, 20])
        unemployment_changes.set([0, -1, -2, -3])
        food_types_min = 2
        few_food_types_change = -1
        wage_above.set([6, 1])
        wage_above_changes.set([2, 1])
        wage_below.set([-10, -5, 0])
        wage_below_changes.set([-3, -2, -1])
        ra_oracle_wage_bonus = -2
        huts_share = 95
        huts_change = -1
        manors_share = 10
        manors_change = 2
        tribute_not_paid_change = -1
        senet_change = 1
        completed_monument_change = 1
    }
}
