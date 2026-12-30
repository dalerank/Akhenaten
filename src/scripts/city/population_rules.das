module population_rules

[config_table]
function city_population_rules(var rules : city_population_rules_t) {
    with (rules) {
        births_per_age_decennium.set([0, 3, 16, 9, 2, 0, 0, 0, 0, 0])

        milestones.add(pop = 100, message = "message_population_milestone_100")
        milestones.add(pop = 500, message = "message_population_milestone_500")
        milestones.add(pop = 1000, message = "message_population_milestone_1000")
        milestones.add(pop = 2000, message = "message_population_milestone_2000")
        milestones.add(pop = 3000, message = "message_population_milestone_3000")
        milestones.add(pop = 5000, message = "message_population_milestone_5000")
        milestones.add(pop = 10000, message = "message_population_milestone_10000")
        milestones.add(pop = 15000, message = "message_population_milestone_15000")
        milestones.add(pop = 20000, message = "message_population_milestone_20000")
        milestones.add(pop = 25000, message = "message_population_milestone_25000")

        deaths_per_health.add(health_min = 0, per_age_decennium = [20, 10, 5, 10, 20, 30, 50, 85, 100, 100])
        deaths_per_health.add(health_min = 10, per_age_decennium = [15, 8, 4, 8, 16, 25, 45, 70, 90, 100])
        deaths_per_health.add(health_min = 20, per_age_decennium = [10, 6, 2, 6, 12, 20, 30, 55, 80, 90])
        deaths_per_health.add(health_min = 30, per_age_decennium = [5, 4, 0, 4, 8, 15, 25, 40, 65, 80])
        deaths_per_health.add(health_min = 40, per_age_decennium = [3, 2, 0, 2, 6, 12, 20, 30, 50, 70])
        deaths_per_health.add(health_min = 50, per_age_decennium = [2, 0, 0, 0, 4, 8, 15, 25, 40, 60])
        deaths_per_health.add(health_min = 60, per_age_decennium = [1, 0, 0, 0, 2, 6, 12, 20, 30, 50])
        deaths_per_health.add(health_min = 70, per_age_decennium = [0, 0, 0, 0, 0, 4, 8, 15, 20, 40])
        deaths_per_health.add(health_min = 80, per_age_decennium = [0, 0, 0, 0, 0, 2, 6, 10, 15, 30])
        deaths_per_health.add(health_min = 90, per_age_decennium = [0, 0, 0, 0, 0, 0, 4, 5, 10, 20])
        deaths_per_health.add(health_min = 100, per_age_decennium = [0, 0, 0, 0, 0, 0, 0, 2, 5, 10])
    }
}
