log_info("akhenaten: health started")

city_health_rules {
    coverage_factor: 0.01
    mortuary_points: 25
    physician_points: 15
    food_points: 10
    second_food_points: 5
    third_food_points: 5
    physician_and_food_points: 40
    monthly_step: 2
    // Remake sick-house model: days a house stays plagued.
    plague_house_days: 30

    population_bonus [
        { pop: 200, bonus: 100 }
        { pop: 400, bonus: 90 }
        { pop: 600, bonus: 80 }
        { pop: 800, bonus: 70 }
        { pop: 1000, bonus: 60 }
        { pop: 1100, bonus: 50 }
        { pop: 1200, bonus: 40 }
        { pop: 1300, bonus: 30 }
        { pop: 1400, bonus: 20 }
        { pop: 1500, bonus: 10 }
    ]

    tutorial_health: 75
    bast_altar_percentage: 105
    sick_months: 2
    risk_max: 1000

    disease_health_level: 50
    disease_health_weight: 2

    malaria_marsh_distance: 55
    malaria_marsh_weight: 2
    malaria_climates [
        { climate: CLIMATE_CENTRAL, hint: "central: water counts as one tile away", measure_water: false, water_distance: 1, bonus: 16, divisor: 1 }
        { climate: CLIMATE_NORTHERN, hint: "northern: measured water distance", measure_water: true, water_distance: 0, bonus: 16, divisor: 1 }
        { climate: CLIMATE_DESERT, hint: "desert: smaller bonus, halved change", measure_water: true, water_distance: 0, bonus: 8, divisor: 2 }
    ]
    malaria_radius_health_step: 20
    malaria_max_radius: 4
    malaria_radius_bonus_months [ MONTH_OCTOBER, MONTH_NOVEMBER, MONTH_DECEMBER ]

    plague_chance: 40

    warning_min_population: 300
    warning_always_below: 20
    warnings [
        { index: 0, hint: "health below 10", below: 10, falling: "#city_health_appalling_plague_imminent", rising: "" }
        { index: 1, hint: "health below 20", below: 20, falling: "#city_health_terrible_plague_likely", rising: "#plague_likely_health_improving" }
        { index: 2, hint: "health below 30", below: 30, falling: "#city_health_worsening_serious_risk", rising: "#risk_of_plague_but_improving" }
        { index: 3, hint: "health below 40", below: 40, falling: "#city_health_getting_worse_plague_could_strike", rising: "#health_improving_plague_still_possible" }
    ]
}
