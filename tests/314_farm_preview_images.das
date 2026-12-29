require tests/integral_test

// The ghost of a farm: a meadow farm shows the farm house, a floodplain farm the farmland of the fertility under it, both
// with crops that the planner can draw from below.

let MEADOW_FARM = BuildingType.grain_meadow_farm
let FLOODPLAIN_FARM = BuildingType.grain_farm
let PATCH = 5
let FARM_SIZE = 3
let FERTILITY = fixed_array(3, 40, 99)
let FARMLAND_LOOK = fixed_array(0, 3, 7)

[export]
function run_test() {
    test_reload_city_session()
    let tile = map_center()
    let crops = building_params(FLOODPLAIN_FARM).first_image("crops")
    check(building_params(MEADOW_FARM).first_image("crops") != 0, "the crops of a meadow farm")
    check(crops != 0, "the crops of a floodplain farm")

    test_prepare_terrain_patch(tile, PATCH, TERRAIN_MEADOW)
    check(!map_terrain_is(tile, TERRAIN_FLOODPLAIN), "the meadow is no floodplain")
    let house = building_params(MEADOW_FARM).first_image("farm_house")
    check_equal(test_farm_image(MEADOW_FARM, tile), house, "the image of a meadow farm")

    test_prepare_terrain_patch(tile, PATCH, TERRAIN_FLOODPLAIN)
    check(map_terrain_is(tile, TERRAIN_FLOODPLAIN), "the floodplain")
    let farmland = building_params(FLOODPLAIN_FARM).first_image("farmland")
    for (fertility, look in FERTILITY, FARMLAND_LOOK) {
        for (y in range(tile.y, tile.y + FARM_SIZE)) {
            for (x in range(tile.x, tile.x + FARM_SIZE)) {
                map_set_fertility_at(int2(x, y), fertility)
            }
        }
        check_equal(test_farm_image(FLOODPLAIN_FARM, tile) - farmland, look, "the farmland on the fertility {fertility}")
    }

    city_planner_draw_from_below(lookup_tile_to_pixel(tile), crops)
}
