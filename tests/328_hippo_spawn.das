require tests/animals

// OG animal_in_deep_water: a hippo swims when its tile and all 8 neighbours are water, otherwise it walks.

function check_hippo(tile : int2; animation : string) {
    let hippo = create_figure(FigureType.hippo, tile)
    check_equal(figure_get_type(hippo), int(FigureType.hippo), "the type of the figure")
    check_animation(hippo, AnimalAction.move, animation)
    city_remove_figures(int(FigureType.hippo))
}

[export]
function run_test() {
    test_reload_city_session()
    let tile = map_center()
    check(!map_terrain_is(tile, TERRAIN_WATER), "land in the middle of the map")
    check_hippo(tile, "walk")
    test_prepare_terrain_patch(tile, 3, TERRAIN_WATER)
    check(map_terrain_is(tile, TERRAIN_WATER), "water in the middle of the map")
    check_hippo(tile, "swim")
}
