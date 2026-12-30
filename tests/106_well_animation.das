require tests/industry

let FANCY_AT = 30

function check_well(well : int; status : WellStatus; works : bool) {
    check_equal(map_water_supply_is_well_unnecessary(well, 2), status, "the need of the well")
    test_building_call(well, "update_animation")
    check_equal(building_at(well).play_animation, works, "the animation of the well, {status}")
}

function check_fancy(well, desirability : int) {
    let tile = building_tile(well)
    test_set_desirability(tile.x, tile.y, desirability)
    check_equal(desirability_at_tile(tile.x, tile.y), desirability, "the desirability of the tile")
    test_building_call(well, "update_month")
    check_equal(building_at(well).is_fancy, desirability >= FANCY_AT, "a fancy well at desirability {desirability}")
}

[export]
function run_test() {
    start_city()
    let center = map_center()
    map_terrain_add(center, TERRAIN_GROUNDWATER)
    let well = place_checked(BuildingType.well, center)
    check_well(well, WellStatus.unnecessary_no_houses, false)
    create_house(BuildingType.house_crude_hut, center + int2(1, 0), 5)
    check_well(well, WellStatus.necessary, true)
    check_fancy(well, FANCY_AT - 1)
    check_fancy(well, FANCY_AT)
}
