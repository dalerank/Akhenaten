require tests/events
require tests/frogs

// OG city_disasters.c:178-268, animals_wild.c figure_frog_action: the frogs come for amount * 816 ticks. A house gets a frog
// with a chance of 50%, the best houses first and up to 65% of the people. The frog leaves the nearest water, walks to the
// house and enters it: the people leave and the house is shut for the days that are left.

let SAVE = "test_frogs.svx"
let HOUSES = 20
let PLAGUE_TICKS = 2 * 816
let PLAGUE_DAYS = 32
let MOST_FROGS = 13
let ENTERING_HOUSE = 122

function build_street() : array<int> {
    var houses : array<int>
    for (x in range(HOUSES)) {
        let tile = map_center() + int2(x - 10, 0)
        map_terrain_remove(tile, TERRAIN_WATER)
        let house = create_building(BuildingType.house_crude_hut, tile)
        test_house_set_population(house, 10)
        check(house_population(house) > 0, "people in the house {x}")
        houses.push(house)
        test_make_road(tile.x, tile.y + 1)
        map_terrain_add(tile + int2(0, 3), TERRAIN_WATER)
        map_terrain_add(tile + int2(0, 4), TERRAIN_WATER)
    }
    test_map_routing_update_land()
    test_map_routing_update_water()
    return <- houses
}

function check_enters(frog : int) {
    let house = test_frog_house(frog)
    var enters = false
    for (_ in range(6000)) {
        if (figure_is_valid(frog)) {
            test_figure_action_perform(frog)
            enters = enters || figure_get_action_state(frog) == ENTERING_HOUSE
        }
    }
    check(enters, "the frog enters the house")
    check(!figure_is_valid(frog), "the frog is gone")
    check_equal(house_population(house), 0, "people in the house of the frog")
    check_equal(house_frog_days(house), PLAGUE_DAYS, "the days of the frog in the house")
}

[export]
function run_test() {
    start_frog_city()
    let houses <- build_street()
    fire_event(ChainEvent(kind = EventType.frogs, amount = 2))
    check_equal(test_plagues_frogs_countdown(), PLAGUE_TICKS, "the ticks of the plague")
    let frogs <- figures_of(FigureType.frog)
    if (!check(length(frogs) >= 1 && length(frogs) <= MOST_FROGS, "{length(frogs)} frogs")) {
        return
    }
    for (frog in frogs) {
        check(map_terrain_is(figure_get_tile(frog), TERRAIN_WATER), "the frog {frog} comes from the water")
        check(find_index(houses, test_frog_house(frog)) >= 0, "the house of the frog {frog}")
    }
    check_enters(frogs[0])

    save_and_load(SAVE)
    check_equal(test_plagues_frogs_countdown(), PLAGUE_TICKS, "the ticks of the plague after loading")
    city_remove_figures(int(FigureType.frog))
}
