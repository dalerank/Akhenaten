log_info("akhenaten: population started")

city_population_rules {
    births_per_age_decennium [0, 3, 16, 9, 2, 0, 0, 0, 0, 0]

    milestones [
        { pop:100,   message: "message_population_milestone_100"  }
        { pop:500,   message: "message_population_milestone_500"  }
        { pop:1000,  message: "message_population_milestone_1000" }
        { pop:2000,  message: "message_population_milestone_2000" }
        { pop:3000,  message: "message_population_milestone_3000" }
        { pop:5000,  message: "message_population_milestone_5000" }
        { pop:10000, message: "message_population_milestone_10000"}
        { pop:15000, message: "message_population_milestone_15000"}
        { pop:20000, message: "message_population_milestone_20000"}
        { pop:25000, message: "message_population_milestone_25000"}
    ]

    deaths_per_health [
        { health_min: 0, hint: "health 0-9", per_age_decennium: [20, 10, 5, 10, 20, 30, 50, 85, 100, 100] }
        { health_min: 10, hint: "health 10-19", per_age_decennium: [15, 8, 4, 8, 16, 25, 45, 70, 90, 100] }
        { health_min: 20, hint: "health 20-29", per_age_decennium: [10, 6, 2, 6, 12, 20, 30, 55, 80, 90] }
        { health_min: 30, hint: "health 30-39", per_age_decennium: [5, 4, 0, 4, 8, 15, 25, 40, 65, 80] }
        { health_min: 40, hint: "health 40-49", per_age_decennium: [3, 2, 0, 2, 6, 12, 20, 30, 50, 70] }
        { health_min: 50, hint: "health 50-59", per_age_decennium: [2, 0, 0, 0, 4, 8, 15, 25, 40, 60] }
        { health_min: 60, hint: "health 60-69", per_age_decennium: [1, 0, 0, 0, 2, 6, 12, 20, 30, 50] }
        { health_min: 70, hint: "health 70-79", per_age_decennium: [0, 0, 0, 0, 0, 4, 8, 15, 20, 40] }
        { health_min: 80, hint: "health 80-89", per_age_decennium: [0, 0, 0, 0, 0, 2, 6, 10, 15, 30] }
        { health_min: 90, hint: "health 90-99", per_age_decennium: [0, 0, 0, 0, 0, 0, 4, 5, 10, 20] }
        { health_min: 100, hint: "health 100", per_age_decennium: [0, 0, 0, 0, 0, 0, 0, 2, 5, 10] }
    ]
}

[es=event_population_changed]
function on_population_changed(ev) {
    log_info("Population changed! New value: " + ev.value)
}
