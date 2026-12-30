require tests/markets

[export]
function run_test() {
    test_ensure_city_session()
    set_feature(MULTI_BUYERS, false)
    let market = open_market()
    for (store in fixed_array(market.bazaar, market.yard)) {
        map_terrain_add(building_tile(store) - int2(0, 1), TERRAIN_ROAD)
    }
    test_update_road_network()
    for (id in fixed_array(market.bazaar, market.yard, market.granary)) {
        building_at(id).has_road_access = true
        building_at(id).road_network_id = uint16(market.network)
        building_at(id).distance_from_entry = 10
    }
    test_building_set_workers(market.bazaar, 5)
    market.link_store(market.yard)
    market.stock_food(0, 400)
    market.stock_food(1, 400)
    market.stock_pottery()
    for (shelf in fixed_array(0, 1, POTTERY_SHELF)) {
        market.set_shelf(shelf, 0)
    }
    check(bazaar_shopper_store(market.bazaar, true) != 0, "a store with food")
    check(bazaar_shopper_store(market.bazaar, false) != 0, "a store with goods")

    check(test_bazaar_force_spawn(market.bazaar) != 0, "the bazaar sends its walkers")
    let food_buyer = test_bazaar_slot_figure(market.bazaar, BUYER_SLOT)
    let goods_buyer = test_bazaar_slot_figure(market.bazaar, BUYER_2_SLOT)
    check(food_buyer != 0 && goods_buyer != 0, "two buyers, {food_buyer} and {goods_buyer}")
    check_equal(test_market_buyer_og_is_food_trip(food_buyer), 1, "the first buyer buys food")
    check_equal(test_market_buyer_og_is_food_trip(goods_buyer), 0, "the second buyer buys food")
    check(test_market_buyer_og_resources(food_buyer, 0) >= 0, "the list of the first buyer")

    set_feature(MULTI_BUYERS, true)
    test_bazaar_reclaim_slot(market.bazaar, BUYER_SLOT)
    test_bazaar_reclaim_slot(market.bazaar, BUYER_2_SLOT)
    market.set_shelf(0, 0)
    market.set_shelf(POTTERY_SHELF, 0)
    test_bazaar_set_good_demands(market.bazaar, 10, 0, 0, 0)
    check(test_bazaar_force_spawn(market.bazaar) != 0, "the bazaar sends its walkers again")
    let buyer = test_bazaar_slot_figure(market.bazaar, BUYER_SLOT)
    check(buyer != 0, "the buyer for everything")
    check_equal(test_market_buyer_og_storages_visited(buyer), 0, "the stores the buyer has seen")
}
