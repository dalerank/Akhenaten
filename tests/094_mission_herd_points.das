require tests/integral_test

let MISSIONS = 53
let PREY = fixed_array(FigureType.ostrich, FigureType.antelope, FigureType.birds)

function count_prey() : int {
    var prey = 0
    for (kind in PREY) {
        prey += test_count_figures(kind)
    }
    return prey
}

[export]
function run_test() {
    var with_prey = 0
    for (mission in range(MISSIONS)) {
        game_load_mission(mission, 1)
        let points = test_count_scenario_map_points("prey")
        if (points != 0) {
            with_prey++
            check(count_prey() >= 1, "prey in the mission {mission} with {points} points")
        }
    }
    check(with_prey >= 20, "{with_prey} missions with prey")
}
