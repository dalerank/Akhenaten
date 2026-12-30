require tests/land

function fertility_after_harvest(farm : int) : int {
    city_remove_figures(int(FigureType.cart_pusher))
    test_building_set_figure_slot(farm, int(BuildingSlot.cartpusher), 0)
    set_farm_fertility(farm, 80)
    building_farm_set_progress(farm, 1000)
    test_farm_harvest_and_clear_osiris(farm)
    return tile_at(building_tile(farm) + int2(1)).fertility()
}

[export]
function run_test() {
    set_feature("gameplay_change_soil_depletion", false)
    start_city()
    let farm = place_farm(BuildingType.figs_farm, map_center(), TERRAIN_FLOODPLAIN)
    check_equal(fertility_after_harvest(farm), 16, "the fertility after the harvest of a dry farm")
    map_terrain_add(building_tile(farm), TERRAIN_IRRIGATION_RANGE)
    check_equal(fertility_after_harvest(farm), 40, "the fertility after the harvest of an irrigated farm")
}
