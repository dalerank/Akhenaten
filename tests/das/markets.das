module markets shared public

require tests/integral_test public

let FOOD_MILL = "gameplay_enhanced_food_mill"
let MULTI_BUYERS = "gameplay_change_bazaar_multi_buyers"
let POTTERY_SHELF = 4
let GOING_TO_STORE = 145
let BUYER_SLOT = int(BuildingSlot.market_buyer)
let BUYER_2_SLOT = int(BuildingSlot.market_buyer_2)

struct Market {
    bazaar : int
    granary : int
    yard : int
    network : int
}

function open_market() : Market {
    test_set_allowed_food(0, Resource.grain)
    test_set_allowed_food(1, Resource.figs)
    var market = Market(bazaar = create_building(BuildingType.bazaar), granary = create_building(BuildingType.granary),
        yard = create_building(BuildingType.storage_yard))
    market.network = connect_store(market.granary)
    building_at(market.bazaar).road_network_id = uint16(market.network)
    return market
}

function link_store(market : Market; store : int) {
    check_equal(test_bazaar_link_storage(market.bazaar, store), 1, "the bazaar knows the store {store}")
}

function stock_food(market : Market; food, amount : int) {
    check(test_granary_add_allowed_food(market.granary, food, amount) != 0, "{amount} of the food {food} in the granary")
}

function stock_pottery(market : Market) {
    check(test_storage_yard_add_resource(market.yard, Resource.pottery, 400), "pottery in the yard")
    test_bazaar_set_good_demands(market.bazaar, 10, 0, 0, 0)
}

function set_shelf(market : Market; shelf, amount : int) {
    test_bazaar_set_inventory(market.bazaar, shelf, amount)
}

function check_next_item(market : Market; want : int; what : string) {
    check_equal(bazaar_next_item(market.bazaar), want, "the next errand {what}")
}
