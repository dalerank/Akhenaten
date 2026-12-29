require tests/integral_test

// OG house_evolve_checks.c: a house whose (size-scaled) jewelry need is 2 or more also needs two luxury kinds.
// OG empire.c counts the kinds by the culture (luxury in empire_city_names) of the open cities that sell
// luxury goods while the city imports them, plus one kind when the city has a luxury workshop.

let ROUTE_A = 19
let ROUTE_B = 18
let SLOT_A = 79
let SLOT_B = 78
let ABU_JEWELRY = 0
let ABEDJU_JEWELRY = 1
let BAHARIYA_WINE = 2

function import_luxury(on : bool) {
    test_city_set_trade(Resource.luxury_goods, int(on ? TradeStatus.import : TradeStatus.none), 0)
}

function check_luxury(house, kinds : int; satisfied : bool; what : string) {
    check_equal(test_city_update_luxury_goods_kinds(), kinds, "{what}: luxury kinds")
    check_equal(test_house_has_requirements(house, 0), satisfied ? 1 : 0, "{what}: requirements")
}

[export]
function run_test() {
    test_reload_city_session()
    let house = create_house(BuildingType.house_modest_estate, map_center() - int2(0, 14), 10)
    set_building_property(house, "size", 4)
    check_equal(building_at(house).house_model().jewelry.get(), 2, "the jewelry need of a modest estate")

    set_building_properties(house, {
        "has_water_access" => 1, "water_supply" => 1, "entertainment" => 100, "education" => 3, "num_gods" => 3,
        "dentist" => 100, "magistrate" => 100, "health" => 100, "fancy_bazaar_access" => 1 })
    building_at(house).set_house_food(0, 100)
    building_at(house).set_house_food(1, 100)
    for (slot in range(4)) {
        test_house_set_good(house, slot, 20)
    }

    test_empire_close_cities()
    import_luxury(true)
    check_luxury(house, 0, false, "no source")
    check_equal(city_get_house_demands_missing_property_int("second_luxury"), 1, "houses missing a second luxury")

    test_empire_city_luxury_source(SLOT_A, ABU_JEWELRY, ROUTE_A)
    test_empire_city_luxury_source(SLOT_B, ABEDJU_JEWELRY, ROUTE_B)
    check_luxury(house, 1, false, "two cities, one culture")

    test_empire_city_luxury_source(SLOT_B, BAHARIYA_WINE, ROUTE_B)
    check_luxury(house, 2, true, "two cultures")

    import_luxury(false)
    check_luxury(house, 0, false, "not importing")

    set_building_property(house, "size", 1)
    check_equal(test_house_has_requirements(house, 0), 1, "a 1x1 house needs (2 + 2) / 4 = 1 jewelry and no second kind")
}
