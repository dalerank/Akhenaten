require tests/integral_test

let NOBLES = FigureType.nobles

function create_manor(tile : int2) : int {
    let manor = create_building(BuildingType.house_common_manor, tile)
    test_building_force_road_access(manor)
    test_house_set_population(manor, 5)
    building_at(manor).figure_spawn_delay = 40
    return manor
}

function nobles_after_tick() : int {
    test_buildings_generate_figures()
    return test_count_figures(NOBLES)
}

[export]
function run_test() {
    check_equal(test_figure_type_max_roam(NOBLES), 128, "the walk of nobles")
    check_equal(test_figure_type_category(NOBLES), int(FigureCategory.citizen), "the category of nobles")
    test_reload_city_session()
    city_remove_figures(int(NOBLES))
    let first = create_manor(map_center())
    let second = create_manor(map_center() + int2(10, 0))
    let nobles = test_count_figures(NOBLES)
    check_equal(nobles_after_tick(), nobles + 1, "nobles after the first tick")
    check(building_at(first).figure_spawn_delay == 0 || building_at(second).figure_spawn_delay == 0,
        "one manor starts to count again")
    check_equal(nobles_after_tick(), nobles + 2, "nobles after the second tick")
}
