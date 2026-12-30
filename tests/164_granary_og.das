require tests/industry

let CART_SLOTS = fixed_array(0, 1)
let FULL_STAFF = 20

enum StoreJob {
    nothing
    getting
    emptying
    getting_more
}

function open_granary(tile : int2) : int {
    let id = create_building(BuildingType.granary, tile)
    connect_store(id)
    test_building_set_workers(id, FULL_STAFF)
    return id
}

function join_granaries(first, second : int) {
    let west = building_tile(first)
    let east = building_tile(second)
    for (x in range(west.x - 1, east.x + 4)) {
        map_terrain_add(int2(x, west.y - 1), TERRAIN_ROAD)
    }
    test_update_road_network()
    let network = test_tile_road_network(test_grid_offset_xy(west.x, west.y - 1))
    for (id, distance in fixed_array(first, second), range(1, 3)) {
        building_at(id).road_network_id = uint16(network)
        building_at(id).distance_from_entry = int16(distance)
    }
}

function check_job(granary : int; job : StoreJob; what : string) {
    check_equal(test_granary_worker_task(granary), int(job), "the task of the granary {what}")
}

function check_emptying(granary : int) {
    check(test_granary_set_resource(granary, Resource.grain, 800) != 0, "800 grain in the granary")
    check(test_granary_set_emptying(granary, Resource.grain) != 0, "the granary gives its grain away")
    check_job(granary, StoreJob.emptying, "that empties grain")
    check_equal(test_granary_worker_task_resource(granary), int(Resource.grain), "the food of the task")
    test_granary_spawn_figure(granary)
    let cart = test_building_figure_id(granary, CART_SLOTS[0])
    check(cart > 0, "a cart leaves with grain")
    check_equal(test_figure_carrying_amount(cart), 400, "the load of the cart")
    check_equal(test_figure_resource(cart), int(Resource.grain), "the food on the cart")
}

function check_getting(source, granary : int) {
    test_granary_set_resource(source, Resource.meat, 800)
    check(test_granary_set_getting(granary, Resource.meat) != 0, "the granary gets meat")
    test_building_set_workers(granary, FULL_STAFF / 2)
    test_granary_find_getting_source(granary)
    check_job(granary, StoreJob.nothing, "with half the staff")

    test_building_set_workers(granary, FULL_STAFF)
    test_granary_set_resource(granary, Resource.meat, 0)
    test_granary_find_getting_source(granary)
    check_job(granary, StoreJob.getting_more, "with the full staff and no meat")
    for (slot in CART_SLOTS) {
        test_granary_spawn_figure(granary)
        check(test_building_figure_id(granary, slot) > 0, "the cart {slot} leaves for meat")
    }
}

function check_food_kinds(granary : int) {
    for (food in fixed_array(Resource.grain, Resource.meat, Resource.lettuce, Resource.figs)) {
        check(test_granary_set_resource(granary, food, 100) != 0, "{food} in the granary")
    }
    check_equal(test_granary_add_resource_noforce(granary, Resource.fish, 100), 0, "a fifth food is taken")
}

function check_tiles_laid(granary : int) {
    let tiles <- tile_box(building_tile(granary), building_tile(granary) + int2(3))
    for (tile in tiles) {
        map_terrain_remove(tile, TERRAIN_BUILDING)
    }
    test_granary_update_graphic(granary)
    check_terrain(tiles, TERRAIN_BUILDING, "the granary is laid again")
}

[export]
function run_test() {
    test_ensure_city_session()
    let center = map_center()
    let first = open_granary(center - int2(8))
    let second = open_granary(center + int2(4, -8))
    let third = open_granary(center + int2(-8, 8))
    check_not_equal(first, second, "the second granary")
    join_granaries(first, second)
    check_emptying(first)
    check_getting(first, second)
    check_food_kinds(third)
    check_tiles_laid(third)
}
