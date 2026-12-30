require tests/events

// OG disaster_events.c:98-114, city_disasters.c: a hailstorm kills each figure on a roll and takes 15 happiness from every
// house. A river of blood, too, takes 15 happiness. It caps the water of the houses by their distance to water and stops the
// water coverage for amount * 816 ticks, with an amount from 3 to 9.

let HAPPINESS = 50
let HAPPINESS_AFTER = 35
let ANIMALS = 24
let SWEEP_TICKS = 3 * 816

function start_happy_house() : int {
    test_reload_city_session()
    let house = create_building(BuildingType.house_crude_hut)
    test_house_set_population(house, 10)
    test_house_set_happiness(house, HAPPINESS)
    return house
}

function check_hailstorm() {
    let house = start_happy_house()
    for (_ in range(ANIMALS)) {
        create_figure(FigureType.hyena, map_center())
    }
    let animals = length(figures_of(FigureType.hyena))
    check(animals >= 20, "animals before the hailstorm, {animals}")
    fire_event(ChainEvent(kind = EventType.hailstorm, amount = 1))
    let alive = length(figures_of(FigureType.hyena))
    check(alive > 0 && alive < animals, "{alive} of {animals} animals survive the hailstorm")
    check_equal(test_house_happiness(house), HAPPINESS_AFTER, "the happiness after the hailstorm")
}

function check_blood_river() {
    set_feature("gameplay_change_remake_disease", false)
    let house = start_happy_house()
    test_house_set_water_supply(house, 255)
    let event = fire_event(ChainEvent(kind = EventType.blood_river, amount = 1))
    check_equal(test_event_sweep_countdown(event), SWEEP_TICKS, "the ticks of the blood")
    check_equal(test_blood_river_sweep_active(), 1, "the blood in the river")
    check(test_house_water_supply(house) < 255, "the water of the house, {test_house_water_supply(house)}")
    check_equal(test_house_happiness(house), HAPPINESS_AFTER, "the happiness with blood in the river")

    test_scenario_events_tick(SWEEP_TICKS - 1)
    check_equal(test_blood_river_sweep_active(), 1, "the blood in the river one tick before the end")
    test_scenario_events_tick(1)
    check_equal(test_blood_river_sweep_active(), 0, "the blood in the river at the end")
    check_equal(test_event_sweep_countdown(event), 0, "the ticks of the blood at the end")
}

[export]
function run_test() {
    check_hailstorm()
    check_blood_river()
}
