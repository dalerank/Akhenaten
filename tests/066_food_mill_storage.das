require tests/integral_test

function check_mill(mill, kinds, total : int; what : string) {
    check_equal(test_food_mill_variety(mill), kinds, "kinds of food {what}")
    check_equal(test_food_mill_total_stored(mill), total, "food {what}")
}

function store_food(mill : int; food : Resource; amount : int) {
    check(test_food_mill_add_resource(mill, food, amount) != 0, "the mill takes {amount} {food}")
}

[export]
function run_test() {
    set_feature("gameplay_enhanced_food_mill", true)
    test_ensure_city_session()
    let mill = create_building(BuildingType.food_mill)
    check_mill(mill, 0, 0, "in an empty mill")
    check(test_food_mill_freespace(mill) > 0, "an empty mill has room")

    store_food(mill, Resource.grain, 100)
    check_equal(test_food_mill_amount(mill, Resource.grain), 100, "grain")
    check_mill(mill, 1, 100, "with grain")
    store_food(mill, Resource.figs, 100)
    check_mill(mill, 2, 200, "with grain and figs")

    store_food(mill, Resource.grain, 700)
    check_equal(test_food_mill_amount(mill, Resource.grain), 800, "grain at the limit of one food")
    check_equal(test_food_mill_add_resource(mill, Resource.grain, 100), 0, "grain over the limit is taken")
    check_mill(mill, 2, 900, "after the refused grain")

    store_food(mill, Resource.meat, 50)
    store_food(mill, Resource.fish, 50)
    check_mill(mill, 4, 1000, "with four foods")
    store_food(mill, Resource.lettuce, 50)
    check_mill(mill, 4, 1050, "with five foods")
}
