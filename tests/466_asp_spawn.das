require tests/animals

// FIGURE_ASP walks with the walk animation (Expansion SprMain2 group 0).

[export]
function run_test() {
    test_reload_city_session()
    let land = map_center()
    check(!map_terrain_is(land, TERRAIN_WATER), "land in the middle of the map")
    let asp = create_figure(FigureType.asp, land)
    check_equal(figure_get_type(asp), int(FigureType.asp), "the type of the figure")
    check_animation(asp, AnimalAction.move, "walk")
}
