require tests/markets

let FOOD_KINDS = 2

function set_foods(market : Market; amounts : int4) {
    for (shelf in range(4)) {
        market.set_shelf(shelf, amounts[shelf])
    }
}

[export]
function run_test() {
    test_ensure_city_session()
    check(!game_feature_default_bool(FOOD_MILL), "the food mill is off by default")
    check_equal(test_bazaar_food_variety_target_param(), FOOD_KINDS, "the kinds of food a bazaar wants")
    let market = open_market()
    market.link_store(market.yard)
    market.link_store(market.granary)
    market.stock_pottery()
    market.stock_food(0, 400)
    market.stock_food(1, 400)

    set_feature(FOOD_MILL, false)
    set_feature(MULTI_BUYERS, true)
    let buyer = test_bazaar_attach_buyer(market.bazaar, BUYER_SLOT, 0)
    check(buyer != 0, "a buyer is out for the first food")
    test_figure_set_action(buyer, GOING_TO_STORE)
    market.check_next_item(POTTERY_SHELF, "with a food buyer out, OG")
    set_feature(FOOD_MILL, true)
    market.check_next_item(1, "with a food buyer out")

    test_figure_set_action(buyer, -1)
    test_bazaar_reclaim_slot(market.bazaar, BUYER_SLOT)
    set_feature(MULTI_BUYERS, false)
    check(test_granary_clear_allowed_food(market.granary, 1) != 0, "the second food is gone from the granary")
    market.set_foods(int4(100, 0, 0, 0))
    check_equal(test_bazaar_food_types(market.bazaar), 1, "kinds of food on the shelves")
    set_feature(FOOD_MILL, false)
    market.check_next_item(POTTERY_SHELF, "with one food, OG")
    set_feature(FOOD_MILL, true)
    market.check_next_item(0, "with one food")

    market.stock_food(1, 400)
    market.set_shelf(1, 50)
    check_equal(test_bazaar_food_types(market.bazaar), 2, "kinds of food on the shelves")
    market.check_next_item(POTTERY_SHELF, "with two foods")
    market.set_foods(int4(700))
    market.check_next_item(POTTERY_SHELF, "with full shelves of food")
}
