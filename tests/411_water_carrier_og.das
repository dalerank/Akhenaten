require tests/integral_test

let STAFF = 5
let NEVER = 0

function first_carrier_day(tile : int2; workers, desirability : int) : int {
    for (y in range(2)) {
        for (x in range(2)) {
            map_terrain_add(tile + int2(x, y), TERRAIN_GROUNDWATER)
        }
        map_terrain_add(tile + int2(y, 2), TERRAIN_ROAD)
    }
    let supply = test_building_place(BuildingType.water_supply, tile)
    check_building_placed(supply, BuildingType.water_supply)
    test_building_force_road_access(supply)
    test_building_set_workers(supply, workers)
    test_set_desirability(tile.x, tile.y, desirability)
    building_at(supply).figure_spawn_delay = 0
    for (day in range(1, 41)) {
        test_building_call(supply, "spawn_figure")
        if (test_building_figure_id(supply, int(BuildingSlot.service)) > 0) {
            return day
        }
    }
    return NEVER
}

function check_days(row, desirability : int; days : int[6]) {
    for (day, missing in days, count()) {
        let workers = STAFF - missing
        let tile = map_center() + int2(-30 + missing * 4, -10 + row * 4)
        check_equal(first_carrier_day(tile, workers, desirability), day,
            "the day of the first carrier with {workers} workers at desirability {desirability}")
    }
}

function water_of(house : int) : int {
    return test_building_property_int(house, "water_supply")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(100000)
    check_days(0, 40, fixed_array(2, 4, 8, 16, 30, NEVER))
    check_days(1, 29, fixed_array(8, 16, 16, 30, 30, NEVER))

    let tile = map_center() + int2(6)
    let hut = create_building(BuildingType.house_crude_hut, tile)
    let lot = create_building(BuildingType.house_crude_hut, tile + int2(1, 0))
    check(test_building_place(BuildingType.small_statue, tile + int2(0, 1)) != 0, "the statue")
    test_house_set_population(hut, 5)
    test_house_set_population(lot, 0)
    let carrier = create_figure(FigureType.water_carrier, tile - int2(0, 1))
    check_equal(test_figure_provide_service(carrier), 1, "houses served")
    check_equal(water_of(hut), 96, "the water of the inhabited house")
    check_equal(water_of(lot), 0, "the water of the vacant lot")
}
