require tests/land

let RIPE = 1000

[export]
function run_test() {
    start_city()
    let farm = place_farm(BuildingType.barley_farm, map_center(), TERRAIN_FLOODPLAIN)
    let meadow_farm = place_farm(BuildingType.barley_meadow_farm, map_center() + int2(0, 8), TERRAIN_MEADOW)
    building_farm_set_progress(farm, RIPE)
    building_farm_set_progress(meadow_farm, RIPE)
    let harvest = building_farm_expected_produce(farm)
    let meadow_harvest = building_farm_expected_produce(meadow_farm)
    check(harvest > 0, "the harvest of the floodplain farm")
    check(meadow_harvest > 0, "the harvest of the meadow farm")

    test_set_osiris_double_farm_yield(1)
    check_equal(building_farm_expected_produce(farm), harvest * 2, "the blessed harvest of the floodplain farm")
    check_equal(building_farm_expected_produce(meadow_farm), meadow_harvest, "the blessed harvest of the meadow farm")

    test_farm_harvest_and_clear_osiris(farm)
    building_farm_set_progress(farm, RIPE)
    check_equal(building_farm_expected_produce(farm), harvest, "the harvest after the blessed one")
}
