require tests/land

function fertility(tile : int2) : int {
    return tile_at(tile).fertility()
}

function check_fertility_bonus(inside, outside : int2) {
    set_city_floods_quality_current(50)
    map_soil_set_depletion(inside, 0)
    map_soil_set_depletion(outside, 0)
    let before = int2(fertility(inside), fertility(outside))
    map_floodplain_apply_basin_fertility_bonus(inside)
    map_floodplain_apply_basin_fertility_bonus(outside)
    check_equal(fertility(outside), before.y, "the fertility outside of the basin")
    check(fertility(inside) > before.x, "the basin adds fertility")
    check(fertility(inside) > fertility(outside), "the basin is more fertile than the land outside")

    map_soil_set_depletion(inside, 0)
    let base = fertility(inside)
    set_feature(FLOOD_BASINS, false)
    map_floodplain_apply_basin_fertility_bonus(inside)
    check_equal(fertility(inside), base, "the fertility without basins")
    set_feature(FLOOD_BASINS, true)
    map_basin_rebuild()
}

function place_even_farm(center : int2) : int {
    let farm = place_farm(BuildingType.grain_farm, center, TERRAIN_FLOODPLAIN)
    set_farm_fertility(farm, 80)
    building_farm_set_progress(farm, 0)
    building_farm_set_labor_days(farm, 40)
    return farm
}

[export]
function run_test() {
    set_feature(FLOOD_BASINS, true)
    start_city()
    let low = build_flood_basin(24, 4)
    let outside = low - int2(3)
    check_equal(map_basin_id_at(outside), 0, "the basin outside of the dikes")
    check_fertility_bonus(map_center(), outside)

    let farm = place_even_farm(map_center())
    let open_farm = place_even_farm(low - int2(5))
    for (_ in range(20)) {
        test_update_farms()
    }
    let growth = building_farm_progress(farm)
    let open_growth = building_farm_progress(open_farm)
    check(open_growth > 0, "the farm outside of the basin grows")
    check(growth > open_growth, "the farm in the basin grows faster")
    check(growth * 100 >= open_growth * 108, "the growth in the basin {growth}, outside {open_growth}")
}
