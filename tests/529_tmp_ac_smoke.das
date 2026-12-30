require tests/mission_start

[export]
function run_test() {
    start_mission(MissionStart(id = 46, events = 6, cities = 22, routes = 3))
    check_equal(win_criteria_survival_time_years(), 7, "the years to survive")
    check_on_map(fixed_array("Enkomi", "Timna", "Migdol"))

    start_mission(MissionStart(id = 47, events = 20, cities = 25, routes = 3))
    check_equal(win_criteria_survival_time_years(), 10, "the years to survive")
    check_on_map(fixed_array("Enkomi", "Athens", "Tanis"))
    check_equal(next_mission_id(47), -1, "the mission after 47")
}
