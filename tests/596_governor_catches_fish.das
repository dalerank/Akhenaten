require tests/governors

let FISH_MISSION = 7
let FISH_CITY = int2(9, 72)
let DRY_MISSION = 5
let DRY_CITY = int2(41, 80)

function stored_fish() : int {
    var fish = 0
    for (granary in buildings_of(BuildingType.granary)) {
        fish += test_granary_amount(granary, int(Resource.fish))
    }
    return fish
}

[export]
function run_test() {
    start_governor(FISH_MISSION, FISH_CITY)
    camera_rotate_left()
    check(govern_until(GOVERNOR_YEAR) $ { return !empty(buildings_of(BuildingType.fishing_wharf)); }, "the wharf stands")
    check(govern_until(GOVERNOR_YEAR) $ { return !empty(figures_of(FigureType.fishing_boat)); }, "the wharf gets a boat")
    check(govern_until(GOVERNOR_YEAR) $ { return stored_fish() > 0; }, "the granary gets fish")
    check(length(buildings_of(BuildingType.fishing_wharf)) < 3, "no more wharves than the city eats")

    test_destroy_buildings_of_type(BuildingType.shipwright)
    for (boat in figures_of(FigureType.fishing_boat)) {
        test_figure_kill(boat)
    }
    govern(2)
    check(empty(buildings_of(BuildingType.shipwright)), "the shipwright is lost")
    check(govern_until(GOVERNOR_YEAR) $ { return !empty(buildings_of(BuildingType.shipwright)); }, "a new shipwright")
    check(govern_until(GOVERNOR_YEAR) $ { return !empty(figures_of(FigureType.fishing_boat)); }, "a new boat for the wharf")

    set_governor_option("catch_fish", 0)
    save_and_load("596_governor")
    check_equal(governor_option("catch_fish"), 0, "the fishing job after the load")
    camera_rotate_north()

    start_governor(DRY_MISSION, DRY_CITY)
    govern(GOVERNOR_YEAR / 2)
    check(empty(buildings_of(BuildingType.fishing_wharf)), "no wharf without fishing points")
}
