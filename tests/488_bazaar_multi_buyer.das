require tests/markets

let LABOR_SLOT = int(BuildingSlot.labor_seeker)
let FINISHED = -1

function check_buyers(market : Market; want : int; what : string) {
    check_equal(bazaar_buyers(market.bazaar), want, "buyers {what}")
}

function send_buyer(market : Market; slot, item : int) : int {
    let buyer = test_bazaar_attach_buyer(market.bazaar, slot, item)
    check(buyer != 0, "a buyer in place {slot} for item {item}")
    return buyer
}

function end_errand(market : Market; buyer, slot : int) {
    test_figure_set_action(buyer, FINISHED)
    clear_bazaar_slot(market.bazaar, slot)
    check_equal(test_bazaar_slot_figure(market.bazaar, slot), 0, "the place {slot} after the errand")
}

function set_pottery_demand(market : Market; demand : int) {
    test_bazaar_set_good_demands(market.bazaar, demand, 0, 0, 0)
}

function check_pottery_demand(market : Market; want : int; what : string) {
    check_equal(test_bazaar_pottery_demand(market.bazaar), want, "the demand for pottery {what}")
}

function check_places(market : Market) {
    check_equal(BUYER_SLOT, 1, "the place of the first buyer")
    check_equal(LABOR_SLOT, 2, "the place of the labor seeker")
    check_equal(BUYER_2_SLOT, 3, "the place of the second buyer")
    check_equal(bazaar_max_buyers(), 2, "the most buyers of a bazaar")
    let buyer = market.send_buyer(BUYER_2_SLOT, 0)
    check_equal(test_bazaar_attach_buyer(market.bazaar, LABOR_SLOT, POTTERY_SHELF), 0, "a buyer in the place 2")
    market.check_buyers(1, "in the city")
    test_figure_set_action(buyer, FINISHED)
    market.check_buyers(0, "after the errand")
    market.end_errand(buyer, BUYER_2_SLOT)
}

function check_two_buyers(market : Market) : int {
    let first = market.send_buyer(BUYER_SLOT, 0)
    let second = market.send_buyer(BUYER_2_SLOT, POTTERY_SHELF)
    test_figure_set_action(first, FINISHED)
    buyer_comes_home(second)
    check_equal(building_at(market.bazaar).figure_spawn_delay, -3, "the days after the last buyer has come home")
    test_figure_set_action(first, GOING_TO_STORE)
    for (item in fixed_array(0, POTTERY_SHELF)) {
        check(bazaar_item_is_fetched(market.bazaar, item), "the item {item} is on its way")
    }
    market.end_errand(second, BUYER_2_SLOT)
    test_figure_set_action(first, GOING_TO_STORE)
    market.check_buyers(1, "for food")
    return first
}

function check_second_errand(market : Market) {
    market.stock_food(1, 400)
    market.stock_pottery()
    market.check_next_item(POTTERY_SHELF, "with a buyer out for food")
    market.set_pottery_demand(0)
    market.check_next_item(1, "without a demand for pottery")
    check(test_storage_yard_remove_resource(market.yard, Resource.pottery, 9999), "the yard has no pottery")
    market.set_pottery_demand(5)
    market.check_next_item(1, "without pottery in the yard")
    market.check_pottery_demand(5, "that nobody can meet")
}

function check_demand(market : Market; buyer : int) {
    check(test_storage_yard_add_resource(market.yard, Resource.pottery, 400), "pottery in the yard")
    market.set_pottery_demand(5)
    bazaar_next_item(market.bazaar)
    market.check_pottery_demand(5, "with a buyer out")
    market.end_errand(buyer, BUYER_SLOT)
    market.check_buyers(0, "after the last errand")
    market.set_pottery_demand(5)
    bazaar_next_item(market.bazaar)
    market.check_pottery_demand(4, "with no buyer out")
}

function check_og_buyers(market : Market) {
    set_feature(MULTI_BUYERS, false)
    market.set_shelf(0, 0)
    market.set_shelf(POTTERY_SHELF, 0)
    market.set_pottery_demand(10)
    check(test_bazaar_force_spawn(market.bazaar) != 0, "the bazaar sends its walkers")
    let food_buyer = test_bazaar_slot_figure(market.bazaar, BUYER_SLOT)
    let goods_buyer = test_bazaar_slot_figure(market.bazaar, BUYER_2_SLOT)
    check(food_buyer != 0 && goods_buyer != 0, "OG: two buyers, {food_buyer} and {goods_buyer}")
    check_equal(test_market_buyer_og_is_food_trip(food_buyer), 1, "OG: the first buyer buys food")
    check_equal(test_market_buyer_og_is_food_trip(goods_buyer), 0, "OG: the second buyer buys food")
    market.end_errand(goods_buyer, BUYER_2_SLOT)
    market.set_pottery_demand(10)
    test_bazaar_force_spawn(market.bazaar)
    check(test_bazaar_slot_figure(market.bazaar, BUYER_2_SLOT) != 0, "OG: the next buyer of goods")
}

[export]
function run_test() {
    set_feature(FOOD_MILL, false)
    test_ensure_city_session()
    check(!game_feature_default_bool(MULTI_BUYERS), "the second buyer is off by default")
    set_feature(MULTI_BUYERS, false)
    let market = open_market()
    market.link_store(market.yard)
    market.link_store(market.granary)
    market.check_places()
    set_feature(MULTI_BUYERS, true)
    let buyer = market.check_two_buyers()
    market.check_second_errand()
    market.check_demand(buyer)
    market.check_og_buyers()
}
