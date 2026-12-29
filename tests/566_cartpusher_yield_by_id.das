require tests/integral_test

// Two carts of one farm leave together in OG. With gameplay_change_cartpushers_yield_by_id the cart with the lower
// id lets the other one walk first, and a cart that only waits never stops it.

let DELIVERING_TO_WAREHOUSE = 9
let FARM_PROGRESS = 1000
let WATCHED_TICKS = 60
let DELIVERY_TICKS = 1500

struct Harvest {
    yard : int
    grain : int
    straw : int
}

function send(cart, yard : int) {
    figure_at(cart).destination_building_id = uint16(yard)
    test_figure_set_action(cart, DELIVERING_TO_WAREHOUSE)
}

function place_road(from, to : int2) {
    check(test_planner_enter_build_mode(BuildingType.road), "the road mode")
    city_planner_update(to.x, to.y)
    construct(from, to)
    test_planner_exit_build_mode()
    test_update_road_network()
    for (tile in fixed_array(from, to)) {
        check(test_tile_road_network(test_grid_offset_xy(tile.x, tile.y)) > 0, "a road network at {tile}")
    }
}

function harvest(yield_by_id : bool; straw_state : StorageState) : Harvest {
    test_reload_city_session()
    test_set_treasury(100000)
    set_feature("gameplay_change_cartpushers_yield_by_id", yield_by_id)

    let center = map_center()
    test_prepare_terrain_patch(center, 3, TERRAIN_FLOODPLAIN)
    let farm = test_building_place(BuildingType.grain_farm, center - int2(1))
    check_building_placed(farm, BuildingType.grain_farm)
    place_road(center + int2(-1, 2), center + int2(10, 2))
    let yard = test_building_place(BuildingType.storage_yard, center + int2(4, -1))
    check_building_placed(yard, BuildingType.storage_yard)
    test_check_kingdome_access()
    test_building_set_workers(yard, 6)
    test_storage_yard_set_state(yard, Resource.grain, int(StorageState.accept))
    test_storage_yard_set_state(yard, Resource.straw, int(straw_state))

    building_farm_set_progress(farm, FARM_PROGRESS)
    test_farm_harvest_and_clear_osiris(farm)
    let grain = building_get_figure_id(farm, int(BuildingSlot.cartpusher))
    let straw = building_get_figure_id(farm, int(BuildingSlot.cartpusher_2))
    check(figure_is_valid(grain) && figure_is_valid(straw), "the harvest leaves in two carts")
    check(grain < straw, "the grain cart {grain} has a lower id than the straw cart {straw}")
    return Harvest(yard = yard, grain = grain, straw = straw)
}

function check_waiting_straw(yield_by_id : bool) {
    let carts = harvest(yield_by_id, StorageState.refuse)
    send(carts.grain, carts.yard)
    test_run_ticks(DELIVERY_TICKS)
    check(test_yards_stored(Resource.grain) > 0, "grain passes the waiting straw cart, yield by id {yield_by_id}")
}

function check_walking_pair(yield_by_id : bool) {
    let carts = harvest(yield_by_id, StorageState.accept)
    let ids = fixed_array(carts.grain, carts.straw)
    var left = fixed_array(-1, -1)
    let start = figure_get_tile(carts.grain)
    for (id in ids) {
        send(id, carts.yard)
    }
    for (tick in range(1, WATCHED_TICKS + 1)) {
        test_run_ticks(1)
        for (id, tick_left in ids, left) {
            if (tick_left < 0 && figure_is_valid(id) && figure_get_tile(id) != start) {
                tick_left = tick
            }
        }
    }
    test_run_ticks(DELIVERY_TICKS)

    check(test_yards_stored(Resource.grain) > 0, "the grain is delivered, yield by id {yield_by_id}")
    check(test_yards_stored(Resource.straw) > 0, "the straw is delivered, yield by id {yield_by_id}")
    check(left[0] > 0 && left[1] > 0, "both carts leave the farm tile, yield by id {yield_by_id}")
    if (yield_by_id) {
        check(left[0] > left[1], "the grain cart leaves at {left[0]}, after the straw cart at {left[1]}")
    } else {
        check_equal(left[0], left[1], "the tick the carts leave")
    }
}

[export]
function run_test() {
    for (yield_by_id in fixed_array(false, true)) {
        check_waiting_straw(yield_by_id)
    }
    for (yield_by_id in fixed_array(false, true)) {
        check_walking_pair(yield_by_id)
    }
}
