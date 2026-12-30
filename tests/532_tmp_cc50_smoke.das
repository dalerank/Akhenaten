require tests/mission_start

[export]
function run_test() {
    check(mission_playable(49) && mission_playable(50), "the missions can be played")
    check_equal(next_mission_id(49), 50, "the mission after 49")
    check_equal(next_mission_id(50), 51, "the mission after 50")
    start_mission(MissionStart(id = 50, events = 25, cities = 7, routes = 6, message = "message_mission_maritis"))

    check_city("Maritis", EmpireCity.ours)
    check_city("Alexandria", EmpireCity.pharaoh)
    check_city("Gaza", EmpireCity.foreign)
    check(trade_city(empire_city("Tyre")).is_sea_trade, "Tyre trades by sea")
    check_sells("Migdol", Resource.weapons)

    var fired = 0
    for (event in range(test_events_count())) {
        fired += test_event_trigger(event) == int(EventTriggerType.already_fired) ? 1 : 0
    }
    check_equal(fired, 4, "the events that have fired")
    for (event in fixed_array(3, 4, 13)) {
        check_equal(test_invasion_event_amount(event), 0, "the army of the event {event}")
    }

    check_allowed(fixed_array(BuildingType.fort_infantry, BuildingType.zoo), true)
    check_allowed(fixed_array(BuildingType.alexandria_library, BuildingType.pharos_lighthouse, BuildingType.caesareum,
        BuildingType.mausoleum, BuildingType.warship_wharf, BuildingType.recruiter), false)

    check_equal(win_criteria_population_goal(), 1000, "the goal of the population")
    check_equal(win_criteria_monuments_enabled(), 0, "the monuments are no goal")
    check_equal(win_criteria_survival_time_enabled(), 1, "the time to survive is a goal")
    check_equal(win_criteria_survival_time_years(), 7, "the years to survive")
    check_equal(scenario_start_year(), -50, "the first year")
    check_monuments(int2(0))
    check(scenario_alt_predator_type(), "the predators are those of Cleopatra")
}
