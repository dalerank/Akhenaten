require tests/markets

function traders_at(bazaar, desirability : int) : int2 {
    let tile = building_tile(bazaar)
    test_set_desirability(tile.x, tile.y, desirability)
    for (_ in range(12)) {
        test_bazaar_force_spawn(bazaar)
    }
    return int2(test_bazaar_count_traders(bazaar), test_bazaar_second_trader_id(bazaar))
}

[export]
function run_test() {
    test_ensure_city_session()
    let bazaar = create_building(BuildingType.bazaar)
    let road = building_tile(bazaar) - int2(0, 1)
    map_terrain_add(road, TERRAIN_ROAD)
    test_update_road_network()
    test_building_set_road_access(bazaar, road.x, road.y)
    test_building_set_workers(bazaar, 5)
    var b = building_at(bazaar)
    b.has_road_access = true
    b.road_network_id = uint16(1)
    b.distance_from_entry = 10
    test_bazaar_set_inventory(bazaar, 0, 200)
    test_bazaar_set_inventory(bazaar, POTTERY_SHELF, 50)

    let fancy = test_bazaar_fancy_threshold(bazaar)
    check(fancy >= 0, "the fancy desirability, {fancy}")
    let plain = traders_at(bazaar, fancy)
    check(plain.x <= 1, "{plain.x} traders of a plain bazaar")
    check_equal(plain.y, 0, "the second trader of a plain bazaar")
    let traders = traders_at(bazaar, fancy + 1)
    check(traders.x >= 2, "{traders.x} traders of a fancy bazaar")
    check(traders.y > 0, "the second trader of a fancy bazaar")
}
