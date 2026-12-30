require tests/mission_start

[export]
function run_test() {
    check(mission_playable(52), "the mission can be played")
    check_equal(next_mission_id(52), -1, "the mission after 52")
    start_mission(MissionStart(id = 52, events = 20, cities = 13, routes = 4, message = "message_mission_actium"))

    check_city("Actium", EmpireCity.ours)
    check(trade_city(empire_city("Athens")).is_sea_trade, "Athens trades by sea")
    check_city("Alexandria", EmpireCity.pharaoh_trading)
    check_no_route(fixed_array("Waset"))

    check_allowed(fixed_array(BuildingType.warship_wharf, BuildingType.transport_wharf), true)
    check_allowed(fixed_array(BuildingType.granary, BuildingType.water_supply), false)
    check_equal(test_invasion_event_amount(12), 19, "the first army")
    check_equal(test_invasion_event_amount(17), 40, "the second army")

    check_equal(win_criteria_population_goal(), 1000, "the goal of the population")
    check_equal(win_criteria_kingdom_goal(), 50, "the goal of the kingdom")
    check_equal(win_criteria_survival_time_enabled(), 1, "the time to survive is a goal")
    check_equal(win_criteria_survival_time_years(), 6, "the years to survive")
    check_equal(win_criteria_monuments_enabled(), 0, "the monuments are no goal")
    check_equal(scenario_start_year(), -35, "the first year")
    check_equal(scenario_monuments_first(), 0, "the first monument")
}
