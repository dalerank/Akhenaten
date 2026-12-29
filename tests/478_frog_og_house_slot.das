require tests/frogs

// OG city_frogs_create (city_disasters.c) and figure_frog_action (animals_wild.c): the frog only takes the immigrant slot
// of the house, a homeless who walks to that house goes on (carriers.c never checks the slot); a frog that enters an
// empty house still creates the (empty) homeless walker (house_population.c:403).

let HOMELESS_GOING_TO_HOUSE = 1

function count_homeless(tile : int2) : int {
    test_process_events()
    var count = 0
    for (id in range(1, 2000)) {
        if (test_figure_is_alive(id) == 1 && figure_get_type(id) == int(FigureType.homeless)
            && test_figure_tile_x(id) == tile.x && test_figure_tile_y(id) == tile.y) {
            count++
        }
    }
    return count
}

function check_homeless(homeless : int; what : string) {
    check_equal(test_figure_get_action(homeless), HOMELESS_GOING_TO_HOUSE, what)
}

[export]
function run_test() {
    start_frog_city()
    city_remove_figures(int(FigureType.homeless))
    let sites <- build_frog_sites(2)
    let lived = sites[0]
    let empty = sites[1]

    test_house_set_population(lived.house, 2)
    set_building_property(lived.house, "distance_from_entry", 5)
    set_building_property(empty.house, "distance_from_entry", 0)
    let homeless = create_figure(FigureType.homeless, lived.tile + int2(0, 1))
    for (_ in range(200)) {
        if (test_figure_get_action(homeless) != HOMELESS_GOING_TO_HOUSE) {
            test_figure_action_perform(homeless)
        }
    }
    check_homeless(homeless, "the homeless walks to the hut")
    check_equal(test_building_figure_id(lived.house, HOUSE_SLOT), homeless, "the slot of the hut before the frog")
    let first = create_frog(lived)
    check_equal(test_building_figure_id(lived.house, HOUSE_SLOT), first, "the slot of the hut after the frog")
    check_homeless(homeless, "the homeless walks on after the frog")

    city_remove_figures(int(FigureType.frog))
    city_remove_figures(int(FigureType.homeless))
    check_equal(house_population(empty.house), 0, "people in the empty hut")
    let homeless_before = count_homeless(empty.tile)
    let second = create_frog(empty)
    for (_ in range(6000)) {
        if (figure_is_valid(second)) {
            test_figure_action_perform(second)
        }
    }
    check(!figure_is_valid(second) || figure_get_type(second) != int(FigureType.frog), "the second frog is gone")
    check(house_frog_days(empty.house) >= 1, "the empty hut is shut")
    check_equal(count_homeless(empty.tile), homeless_before + 1, "the homeless at the empty hut")
}
