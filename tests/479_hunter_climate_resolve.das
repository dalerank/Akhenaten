require tests/animals

// The hunter of a lodge by climate, with prey points on the map and without them (old maps).

function check_hunter(lodge : int; climate : Climate; want : FigureType; what : string) {
    test_set_scenario_climate(int(climate))
    for (kind in HUNTERS) {
        city_remove_figures(int(kind))
    }
    test_building_set_figure_spawn_delay(lodge, 9)
    test_hunting_lodge_spawn_figure(lodge)
    for (kind in HUNTERS) {
        check_equal(test_count_figures(kind), kind == want ? 1 : 0, "{climate} {what}: {kind}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    let lodge = place_staffed_lodge()

    test_set_scenario_prey_point(0, 20, 20)
    check_hunter(lodge, Climate.central, FigureType.birds_hunter, "with prey points")
    check_hunter(lodge, Climate.desert, FigureType.ostrich_hunter, "with prey points")
    check_hunter(lodge, Climate.northern, FigureType.antelope_hunter, "with prey points")

    test_clear_scenario_prey_points()
    check_hunter(lodge, Climate.central, FigureType.antelope_hunter, "without prey points")
    check_hunter(lodge, Climate.northern, FigureType.ostrich_hunter, "without prey points")
}
