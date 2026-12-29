require tests/integral_test

// OG house_evolve_checks.c: the model's courthouse column is checked against magistrate access, not the
// physician, and counts houses_missing_any_courthouse / houses_missing_courthouse / houses_requiring_courthouse.
// The health advisor then picks its OG demand and advice text from those counters.

let NEEDS_COURTHOUSE = 4
let POTTERY = 0
let BEER = 3

[export]
function run_test() {
    test_reload_city_session()
    let house = create_house(BuildingType.house_spacious_apartment, map_center() - int2(0, 14), 10)
    check_equal(building_at(house).house_model().courthouse.get(), 1, "the courthouse need of a spacious apartment")

    set_building_properties(house, {
        "has_water_access" => 1, "water_supply" => 1, "entertainment" => 100, "education" => 3, "num_gods" => 3,
        "dentist" => 100, "health" => 100, "physician" => 100 })
    building_at(house).set_house_food(0, 100)
    test_house_set_good(house, POTTERY, 10)
    test_house_set_good(house, BEER, 10)

    set_building_property(house, "magistrate", 0)
    check_equal(test_house_has_requirements(house, 0), 0, "the requirements without a magistrate")
    check_equal(city_get_house_demands_missing_property_int("any_courthouse"), 1, "houses missing any courthouse")
    check_equal(city_get_house_demands_missing_property_int("courthouse"), 0, "houses missing a courthouse")
    check_equal(city_get_house_demands_property_int("health"), NEEDS_COURTHOUSE, "the health demand")

    set_building_property(house, "magistrate", 50)
    set_building_property(house, "physician", 0)
    check_equal(test_house_has_requirements(house, 0), 1, "the requirements with a magistrate and no physician")
    check_equal(city_get_house_demands_requiring_property_int("courthouse"), 1, "houses requiring a courthouse")
    check_equal(city_get_house_demands_missing_property_int("any_courthouse"), 0, "houses missing any courthouse after")
}
