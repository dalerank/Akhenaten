require tests/mission_start

[export]
function run_test() {
    check(mission_playable(48) && mission_playable(49), "the missions can be played")
    check_equal(next_mission_id(48), 49, "the mission after 48")
    check_equal(next_mission_id(49), 50, "the mission after 49")
    start_mission(MissionStart(id = 49, events = 45, cities = 18, routes = 14,
        message = "message_mission_ptolemy_alexandria"))

    check_city("Alexandria", EmpireCity.ours)
    check_sells("Enkomi", Resource.marble)
    check(trade_city(empire_city("Enkomi")).is_sea_trade, "Enkomi trades by sea")
    check_city("Knossos", EmpireCity.foreign)
    check_no_route(fixed_array("Knossos", "Migdol", "Waset"))
    check_city("On", EmpireCity.egyptian)
    check_route("On", 14)
    check_city("Bahariya Oasis", EmpireCity.foreign_trading)

    check_allowed(fixed_array(BuildingType.alexandria_library, BuildingType.pharos_lighthouse, BuildingType.zoo,
        BuildingType.gold_mine, BuildingType.chariots_workshop, BuildingType.senet_house), true)
    check_allowed(fixed_array(BuildingType.water_lift, BuildingType.military_academy, BuildingType.warship_wharf), false)

    check_equal(win_criteria_population_goal(), 7000, "the goal of the population")
    check_equal(win_criteria_monuments_goal(), 28, "the goal of the monuments")
    check_equal(scenario_start_year(), -305, "the first year")
    check_monuments(int2(29, 28))
}
