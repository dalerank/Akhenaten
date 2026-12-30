require tests/integral_test

let OFF_THE_MAP = int2(240, 10)

[export]
function run_test() {
    test_ensure_city_session()
    let stray = create_figure(FigureType.explosion, map_center())
    let other = create_figure(FigureType.explosion, map_center() + int2(2, 0))
    test_figure_set_tile_raw(stray, OFF_THE_MAP.x, OFF_THE_MAP.y)

    test_map_figure_sort_by_y()
    check(is_alive(stray), "the figure off the map after the sort")
    check_equal(test_figure_tile_x(stray), OFF_THE_MAP.x, "the tile of the figure after the sort")

    test_figures_update()
    check(is_alive(other), "the figure on the map after the tick")
    check(!is_alive(stray), "the tick removes the figure off the map")
}
