require tests/mission_start

[export]
function run_test() {
    check(mission_playable(50) && mission_playable(51) && mission_playable(52), "the missions can be played")
    check_equal(next_mission_id(50), 51, "the mission after 50")
    check_equal(next_mission_id(51), 52, "the mission after 51")
    check_equal(next_mission_id(52), -1, "the mission after 52")
    start_mission(MissionStart(id = 51, events = 43, cities = 19, routes = 13,
        message = "message_mission_cleopatra_alexandria"))

    check_city("Alexandria", EmpireCity.ours)
    check_sells("Rome", Resource.weapons)
    check(trade_city(empire_city("Rome")).is_sea_trade, "Rome trades by sea")
    check_sells("Enkomi", Resource.marble)
    check_no_route(fixed_array("Migdol", "Buhen", "Kyrene"))
    check_city("Byblos", EmpireCity.foreign)

    check_allowed(fixed_array(BuildingType.caesareum, BuildingType.mausoleum, BuildingType.zoo,
        BuildingType.gold_mine), true)
    check_allowed(fixed_array(BuildingType.alexandria_library, BuildingType.pharos_lighthouse, BuildingType.water_lift,
        BuildingType.military_academy, BuildingType.warship_wharf), false)

    check_equal(scenario_burial_provisions_count(), 5, "the burial provisions")
    check_equal(win_criteria_population_goal(), 10000, "the goal of the population")
    check_equal(win_criteria_monuments_goal(), 24, "the goal of the monuments")
    check_equal(scenario_start_year(), -40, "the first year")
    check_monuments(int2(30, 27))
}
