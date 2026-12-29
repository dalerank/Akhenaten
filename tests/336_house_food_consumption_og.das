require tests/integral_test

// OG city/resources.c city_resource_consume_food: once a month a house eats 25% of its people (20% with a Bast
// complex or an Osiris complex with its altar), split over the food kinds its level needs, taken from the first
// city foods it has in stock; a kind with less than the share is emptied and still counts as eaten.
// The remake model (house.das, twice a month) runs only with gameplay_change_food_consumption_remake.

let FEATURE = "gameplay_change_food_consumption_remake"

function house_with_foods(kind : BuildingType; tile, foods : int2) : int {
    let house = create_house(kind, tile, 40)
    for (slot, amount in count(), fixed_array(foods.x, foods.y, 0, 0)) {
        building_at(house).set_house_food(slot, amount)
    }
    return house
}

function foods_of(house : int) : int2 {
    return int2(building_at(house).house_food(0), building_at(house).house_food(1))
}

[export]
function run_test() {
    test_reload_city_session()
    for (slot, food in count(), fixed_array(Resource.grain, Resource.figs, Resource.none, Resource.none)) {
        test_set_allowed_food(slot, food)
    }

    set_feature(FEATURE, false)
    check_equal(test_city_food_consumption_percentage(), 25, "the food consumption percentage")

    let tile = map_center() - int2(0, 14)
    let one_kind = house_with_foods(BuildingType.house_common_shanty, tile, int2(100, 100))
    let two_kinds = house_with_foods(BuildingType.house_spacious_residence, tile + int2(3, 0), int2(100, 3))
    let first_empty = house_with_foods(BuildingType.house_common_shanty, tile + int2(6, 0), int2(0, 100))

    test_city_consume_food_weekly()
    check_equal(foods_of(one_kind), int2(100, 100), "foods after a week in OG")

    test_city_consume_food_monthly()
    check_equal(foods_of(one_kind), int2(90, 100), "one kind, 40 people")
    check_equal(foods_of(two_kinds), int2(95, 0), "two kinds, 40 people")
    check_equal(foods_of(first_empty), int2(0, 90), "the first kind out of stock")
    check_equal(building_at(one_kind).house_num_foods, 1, "food kinds of a common shanty")
    check_equal(building_at(two_kinds).house_num_foods, 2, "food kinds of a spacious residence")

    set_feature(FEATURE, true)
    test_city_consume_food_monthly()
    check_equal(foods_of(one_kind), int2(90, 100), "foods after a month in the remake")
    test_city_consume_food_weekly()
    check(foods_of(one_kind).x < 90, "the remake eats every week")
}
