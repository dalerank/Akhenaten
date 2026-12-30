require tests/markets

function set_variety(market : Market; wanted, least : int) {
    check_equal(test_bazaar_set_desired_variety(market.bazaar, wanted), wanted, "the kinds of food the bazaar wants")
    check_equal(test_bazaar_set_min_variety(market.bazaar, least), least, "the kinds of food the bazaar waits for")
}

function check_next_store(market : Market; store : int; what : string) {
    check_equal(bazaar_next_store(market.bazaar), store, "the store {what}")
}

function send_buyer(market : Market; mill : int) : int {
    let buyer = test_bazaar_attach_buyer(market.bazaar, BUYER_SLOT, 0)
    check(buyer != 0, "a buyer goes to the mill")
    check(buyer_fetches_food(buyer, mill), "the buyer takes food from the mill")
    return buyer
}

function check_first_store(market : Market; mill : int) {
    market.check_next_store(mill, "with food in the mill and in the granary")
    set_feature(FOOD_MILL, false)
    market.check_next_store(market.granary, "without the feature")
    set_feature(FOOD_MILL, true)
}

function check_waits(market : Market; mill : int) {
    market.set_variety(2, 2)
    check_equal(test_food_mill_variety(mill), 1, "kinds of food in the mill")
    check(bazaar_waits_for_mill(market.bazaar), "the bazaar waits for a second kind of food")
    market.check_next_store(0, "while the bazaar waits")
}

function check_empty_mill(market : Market; mill : int) {
    market.set_variety(1, 1)
    test_figure_set_action(market.send_buyer(mill), -1)
    test_bazaar_reclaim_slot(market.bazaar, BUYER_SLOT)
    check_equal(test_food_mill_variety(mill), 0, "kinds of food in the mill after the buyer")
    market.set_variety(2, 2)
    check(!bazaar_waits_for_mill(market.bazaar), "the bazaar does not wait for an empty mill")
    market.check_next_store(market.granary, "with an empty mill")
}

function check_two_kinds(market : Market; mill : int; foods : Resource[2]) {
    for (food, shelf in foods, count()) {
        check(test_food_mill_add_resource(mill, food, 400) != 0, "{food} in the mill")
        market.set_shelf(shelf, 0)
    }
    market.set_variety(2, 1)
    let before = fixed_array(test_food_mill_amount(mill, foods[0]), test_food_mill_amount(mill, foods[1]))
    market.send_buyer(mill)
    for (food, amount in foods, before) {
        check(test_food_mill_amount(mill, food) < amount, "the buyer takes {food}, {amount} in the mill")
    }
}

function check_city_food(market : Market; mill : int; food : Resource) {
    for (x in range(3)) {
        map_terrain_add(building_tile(mill) + int2(x, 3), TERRAIN_ROAD)
    }
    test_building_set_workers(mill, 12)
    test_granary_clear_allowed_food(market.granary, 0)
    test_granary_clear_allowed_food(market.granary, 1)
    check(test_food_mill_add_resource(mill, food, 200) != 0, "{food} in the mill again")
    let stock = test_food_mill_amount(mill, food)
    check_equal(stock, 200, "{food} in the mill")
    let stored = test_city_recalc_granary_stored(food)
    check(stored >= stock, "{food} of the city {stored} with the mill, {stock} in the mill")
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature(FOOD_MILL, true)
    set_feature(MULTI_BUYERS, false)
    emit(event_building_menu_update(stage = "apply_enhanced"))
    test_process_events()

    let market = open_market()
    let mill = create_building(BuildingType.food_mill)
    check_equal(test_bazaar_desired_variety(market.bazaar), 2, "the kinds of food a new bazaar wants")
    check_equal(test_bazaar_min_variety(market.bazaar), 1, "the kinds of food a new bazaar waits for")
    for (store in fixed_array(mill, market.granary, market.yard)) {
        market.link_store(store)
    }
    test_building_set_workers(mill, 12)
    test_building_set_workers(market.granary, 20)
    let foods = fixed_array(Resource.grain, Resource.figs)
    check(test_food_mill_add_resource(mill, foods[0], 400) != 0, "food in the mill")
    market.stock_food(0, 400)
    market.stock_pottery()

    market.check_first_store(mill)
    market.check_waits(mill)
    market.check_empty_mill(mill)
    market.check_two_kinds(mill, foods)
    market.check_city_food(mill, foods[0])
}
