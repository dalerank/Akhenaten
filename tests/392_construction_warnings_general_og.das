require tests/warnings

let NEEDS_ROAD = "#needs_road_access"
let JUGGLER_SCHOOL = "#build_jugglers_school"
let NO_BAZAAR = "#build_bazaars_to_distribute_food"
let NO_WEAPONS = "#soldiers_need_supplies_of_weapons"
let EATING_MORE = "#people_eating_more_than_produced"
let LOW_FOOD = "#low_food_levels"

function all_warnings() : array<string> {
    return <- [NEEDS_ROAD, "#city_needs_more_workers", "#no_troops_for_defense", "#build_juggling_school",
        "#build_conservatory", "#build_dance_school", JUGGLER_SCHOOL, "#venue_build_conservatory",
        "#venue_build_dance_school", NO_BAZAAR, NO_WEAPONS, EATING_MORE, "#people_eat_more_than_produce",
        "#too_few_jobs_for_population", LOW_FOOD]
}

function place_venue(kind : BuildingType; corner : int2; roads) {
    paint_roads(corner, roads)
    test_update_road_network()
    warnings_after_placing(kind, corner)
}

function drag_plots(corner : int2; population : int) {
    test_set_city_population(population)
    test_construction_warnings_reset()
    drag_build(BuildingType.house_crude_hut, corner, corner + int2(1))
    test_process_events()
}

[export]
function run_test() {
    start_city(10000000)
    camera_rotate_north()
    let center = map_center()
    for (tile in tile_box(center - int2(14), center + int2(14))) {
        map_terrain_remove(tile, TERRAIN_ROAD)
    }
    test_update_road_network()
    warnings_after_placing(BuildingType.firehouse, center)
    check_warnings(all_warnings(), [NEEDS_ROAD], "a firehouse without a road")
    warnings_after_placing(BuildingType.small_statue, center + int2(6, 0))
    check_warnings(all_warnings(), array<string>(), "a statue without a road")

    place_venue(BuildingType.booth, center + int2(-30, -20), fixed_array(" # ", "###", " # "))
    check_warnings(all_warnings(), [JUGGLER_SCHOOL], "a booth")
    place_venue(BuildingType.pavillion, center + int2(-10, -20), fixed_array("  # ", "  # ", "  # ", "####"))
    check_warnings(all_warnings(), [JUGGLER_SCHOOL, "#venue_build_conservatory", "#venue_build_dance_school"], "a pavilion")

    check(city_labor_workers_needed() < 10, "the city needs no workers yet")
    warnings_after_placing(BuildingType.granary)
    check_warnings([NO_BAZAAR], [NO_BAZAAR], "a granary without bazaars")
    warnings_after_placing(BuildingType.recruiter)
    check_warnings([NO_WEAPONS], [NO_WEAPONS], "a recruiter without weapons")

    drag_plots(center + int2(20, 20), 0)
    check_warnings(all_warnings(), array<string>(), "plots of an empty city")
    drag_plots(center + int2(24, 20), 400)
    check_warnings([LOW_FOOD, "#people_eat_more_than_produce", "#too_few_jobs_for_population"], [LOW_FOOD],
        "plots of a city with 400 people")
    check(test_construction_warning_count(EATING_MORE) <= 1, "the warning {EATING_MORE} once")
}
