module health_rules

[config_table]
function city_health_rules(var rules : city_health_rules_t) {
    with (rules) {
        coverage_factor = 0.01
        mortuary_points = 25
        physician_points = 15
        food_points = 10
        second_food_points = 5
        third_food_points = 5
        physician_and_food_points = 40
        monthly_step = 2
        plague_house_days = 30

        population_bonus.add(pop = 200, bonus = 100)
        population_bonus.add(pop = 400, bonus = 90)
        population_bonus.add(pop = 600, bonus = 80)
        population_bonus.add(pop = 800, bonus = 70)
        population_bonus.add(pop = 1000, bonus = 60)
        population_bonus.add(pop = 1100, bonus = 50)
        population_bonus.add(pop = 1200, bonus = 40)
        population_bonus.add(pop = 1300, bonus = 30)
        population_bonus.add(pop = 1400, bonus = 20)
        population_bonus.add(pop = 1500, bonus = 10)

        tutorial_health = 75
        bast_altar_percentage = 105
        sick_months = 2
        risk_max = 1000

        disease_health_level = 50
        disease_health_weight = 2

        malaria_marsh_distance = 55
        malaria_marsh_weight = 2
        malaria_climates.add(climate = Climate.central, hint = "water counts as one tile away", measure_water = false, water_distance = 1, bonus = 16, divisor = 1)
        malaria_climates.add(climate = Climate.northern, hint = "measured water distance", measure_water = true, bonus = 16, divisor = 1)
        malaria_climates.add(climate = Climate.desert, hint = "smaller bonus, halved change", measure_water = true, bonus = 8, divisor = 2)
        malaria_radius_health_step = 20
        malaria_max_radius = 4
        malaria_radius_bonus_months.set([Month.october, Month.november, Month.december])

        plague_chance = 40

        warning_min_population = 300
        warning_always_below = 20
        warnings.add(below = 10, falling = "#city_health_appalling_plague_imminent")
        warnings.add(below = 20, falling = "#city_health_terrible_plague_likely", rising = "#plague_likely_health_improving")
        warnings.add(below = 30, falling = "#city_health_worsening_serious_risk", rising = "#risk_of_plague_but_improving")
        warnings.add(below = 40, falling = "#city_health_getting_worse_plague_could_strike", rising = "#health_improving_plague_still_possible")
    }
}
