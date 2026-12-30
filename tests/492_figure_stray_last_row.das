require tests/integral_test

let GRID_LENGTH = 228

[export]
function run_test() {
    test_ensure_city_session()
    let stray = create_figure(FigureType.explosion, map_center())
    let other = create_figure(FigureType.explosion, map_center() + int2(2, 0))
    test_figure_set_tile_raw(stray, 10, GRID_LENGTH)
    test_figures_update()
    check(is_alive(other), "a figure on the map stays")
    check(!is_alive(stray), "a figure off the map is removed")
}
