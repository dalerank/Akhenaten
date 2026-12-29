require tests/integral_test

// OG spawn_industry ships 100 output for every 100 input cycle (building_figure.c), and raw sites
// add num_workers progress per day (building_industry.c). gameplay_change_industry_remake_rates
// restores the remake rates: pottery production_rate 40, quarries workers/2, gem mines workers/3.

let POTTERY_DAYS = 40
let FULL_PROGRESS = 400

function pottery_output(tile : int2) : int {
    let pottery = create_building(BuildingType.pottery_workshop, tile)
    test_building_force_road_access(pottery)
    test_building_set_houses_covered(pottery, 100)
    test_building_set_workers(pottery, 12)
    building_at(pottery).consume_resource(Resource.clay, -100)
    for (_ in range(POTTERY_DAYS)) {
        test_city_industry_update_production()
        test_building_update_day(pottery)
    }
    check_equal(building_industry_progress(pottery), FULL_PROGRESS, "the progress of the pottery")
    check_equal(building_at(pottery).stored_resource(Resource.clay), 100, "clay before the pots leave")

    test_building_spawn_figure(pottery)
    check_equal(building_at(pottery).stored_resource(Resource.clay), 0, "clay after the pots leave")
    let cart = building_get_figure_id(pottery, int(BuildingSlot.cartpusher))
    check(cart != 0, "a cart leaves the pottery")
    return test_figure_carrying_amount(cart)
}

function day_progress(kind : BuildingType; tile : int2) : int {
    map_terrain_add(tile + int2(2, 0), TERRAIN_ROCK)
    map_terrain_add(tile + int2(2, 1), TERRAIN_ROCK)
    test_map_quarry_deposits_init()
    test_map_gems_init()
    let site = create_building(kind, tile)
    test_building_set_workers(site, 8)
    test_building_set_houses_covered(site, 100)
    test_building_update_day(site)
    test_city_industry_update_production()
    return building_industry_progress(site)
}

function check_rates(remake : bool; pots, quarry, gems : int) {
    set_feature("gameplay_change_industry_remake_rates", remake)
    test_reload_city_session()
    test_set_treasury(10000)
    let center = map_center()
    check_equal(pottery_output(center), pots, "pots from 100 clay, remake {remake}")
    check_equal(day_progress(BuildingType.stone_quarry, center + int2(8, 0)), quarry, "the quarry a day, remake {remake}")
    check_equal(day_progress(BuildingType.gemstone_mine, center + int2(0, 8)), gems, "the gem mine a day, remake {remake}")
}

[export]
function run_test() {
    set_feature("gameplay_rebalance_workshop_output", false)
    check_rates(false, 100, 8, 8)
    check_rates(true, 40, 4, 2)
}
