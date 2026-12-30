require tests/mission_start

[export]
function run_test() {
    check(mission_playable(48), "the mission can be played")
    check_equal(next_mission_id(48), 49, "the mission after 48")
    start_mission(MissionStart(id = 48, events = 40, cities = 19, routes = 13, message = "message_mission_alexandria_2"))

    check_city("Alexandria", EmpireCity.ours)
    check(trade_city(empire_city("Byblos")).is_open, "the route to Byblos is open")
    check_sells("Byblos", Resource.oil)
    check_sea_route("Byblos", 1)
    check_city("Knossos", EmpireCity.foreign)
    check_no_route(fixed_array("Knossos", "Bubastis", "Tyre", "Migdol", "Waset"))
    check_city("On", EmpireCity.egyptian)
    check_route("On", 14)
    check_route("Bahariya Oasis", 6)
    check(empire_trade_route_num_points(14) > 0, "the route 14 is on the map")
    check_equal(empire_trade_route_num_points(15), 0, "the points of the route 15")

    check_allowed(fixed_array(BuildingType.mausoleum), true)
    check_allowed(fixed_array(BuildingType.alexandria_library, BuildingType.pharos_lighthouse), false)

    check_equal(win_criteria_population_goal(), 4000, "the goal of the population")
    check_equal(win_criteria_monuments_enabled(), 1, "the monuments are a goal")
    check_equal(win_criteria_monuments_goal(), 14, "the goal of the monuments")
    check_equal(scenario_start_year(), -331, "the first year")
    check_monuments(int2(25, 0))
    let weight = monument_weight(BuildingType.mausoleum)
    check_equal(weight, 5, "the weight of the mausoleum")
    check(monument_rating_of(weight, false) >= 14, "the mausoleum meets the goal of the monuments")
}
