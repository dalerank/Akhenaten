require tests/land

struct FarmTexts {
    flood_info : string
    labor_status : string
    workers_desc : string
}

function check_window(farm : int; want : FarmTexts) {
    with_info_window(farm) {
        check_equal(string(test_info_ui_text("flood_info")), want.flood_info, "the calendar of the farm {farm}")
        check_equal(string(test_info_ui_text("labor_status")), want.labor_status, "the labor of the farm {farm}")
        check_equal(string(test_info_ui_text("workers_desc")), want.workers_desc, "the work camp note of the farm {farm}")
        check_equal(string(test_info_ui_text("farm_state")), loc(177, 0), "the irrigation of the farm {farm}")
    }
}

function check_floodplain_farm(farm : int) {
    let group = building_at(farm).meta_text_id
    for (season, half_month, month in fixed_array(150, 225), fixed_array(0, 5), fixed_array(Month.june, Month.august)) {
        set_city_floods_season_initial(season)
        check_equal(city_floods_expected_month(), half_month, "the half month of the flood in the season {season}")
        check_window(farm, FarmTexts(flood_info = "{loc(177, 2)} {loc(160, int(month))}", labor_status = loc(group, 5),
            workers_desc = loc(177, 5)))
    }
    game_set_paused(true)
    set_city_floods_state(FloodState.inundated)
    check_window(farm, FarmTexts(labor_status = loc(group, 5), workers_desc = loc(177, 5)))
    check(city().floods_water_high, "the water is high in the inundation")
    game_set_paused(false)
}

function check_meadow_farm(farm : int) {
    let tile = building_tile(farm)
    check(!map_terrain_is(tile, TERRAIN_FLOODPLAIN), "the meadow farm is out of the floodplain")
    let group = building_at(farm).meta_text_id
    let harvest = building_farm_next_harvest_month(farm)
    check(harvest == int(Month.january) || harvest == int(Month.may), "the next harvest in the month {harvest}")
    check_window(farm, FarmTexts(flood_info = "{loc(group, 14)} {loc(160, harvest)}", labor_status = loc(group, 5)))
    check_not_equal(loc(group, 5), loc(177, 5), "the text of a meadow farm without workers")
    check_not_equal(loc(group, 5), "", "the text of a meadow farm without workers")
    check_not_equal(loc(group, 14), loc(177, 2), "the text of the next harvest")
    check_not_equal(loc(group, 14), "", "the text of the next harvest")
}

[export]
function run_test() {
    start_city()
    let center = map_center()
    test_prepare_terrain_patch(center, 8, TERRAIN_FLOODPLAIN)
    let farm = create_building(BuildingType.grain_farm, center)
    check_irrigation(farm)
    test_prepare_terrain_patch(center + int2(10, 0), 5, TERRAIN_MEADOW)
    let meadow_farm = create_building(BuildingType.grain_meadow_farm, center + int2(10, 0))
    check_irrigation(meadow_farm)
    check_floodplain_farm(farm)
    check_meadow_farm(meadow_farm)
    check_not_equal(loc(177, 3), loc(177, 4), "the texts of dry and of flooded land")
}
