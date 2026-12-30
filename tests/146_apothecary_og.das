require tests/services

let REMAKE = "gameplay_change_apothecary_remake"
let APOTHECARY = BuildingType.apothecary

function set_care(house, apothecary, physician, mortuary : int) {
    set_building_properties(house, { "apothecary" => apothecary, "physician" => physician, "mortuary" => mortuary })
}

function check_house_health(house, want : int; what : string) {
    test_house_calculate_culture_aggregates()
    check_equal(test_building_property_int(house, "health"), want, "the health services of a house with {what}")
}

function city_coverage(house, apothecary : int) : int {
    set_building_property(house, "apothecary", apothecary)
    test_health_update_coverage()
    return service_coverage(APOTHECARY)
}

function common_health(house : int) : int {
    return test_building_property_int(house, "common_health")
}

[export]
function run_test() {
    check(!game_feature_default_bool(REMAKE), "the remake is off by default")
    set_feature(REMAKE, false)
    test_reload_city_session()
    test_set_treasury(100000)
    let herbalists = Service(kind = APOTHECARY, walker = FigureType.herbalist, staff = 5)
    let apothecary = place_service(herbalists)
    city_remove_figures(int(FigureType.herbalist))
    herbalists.check_spawn_delay(apothecary, 3)

    let served = herbalists.check_coverage(apothecary, "apothecary", 0)
    set_building_property(served.lived, "common_health", 5)
    test_figure_provide_service(served.walker)
    check_equal(common_health(served.lived), 5, "OG: the health of the served house")

    check(test_house_set_population(served.empty, 5) > 0, "people in the second house")
    set_care(served.lived, COVERED, 0, 0)
    set_care(served.empty, 0, COVERED, 0)
    check_house_health(served.lived, 0, "an apothecary")
    check_house_health(served.empty, 1, "a physician")
    set_care(served.empty, 0, COVERED, COVERED)
    check_house_health(served.empty, 2, "a physician and a mortuary")
    let without = city_coverage(served.lived, 0)
    let with_apothecary = city_coverage(served.lived, COVERED)
    check(with_apothecary > without, "the coverage of the city goes up from {without}, {with_apothecary}")

    check_by_difficulty(APOTHECARY, "fire_risk", fixed_array(4, 17, 20, 24, 30))
    check_equal(test_building_dcy(APOTHECARY, "damage_risk", 0), 0, "damage risk")

    let covered = create_hut_in_marsh(map_center() - int2(20, 0), "apothecary", COVERED)
    let plain = create_hut_in_marsh(map_center() + int2(20, 0), "apothecary", 0)
    test_update_malaria_risk()
    check(malaria_of(plain) > 0, "the malaria risk without an apothecary")
    check_equal(malaria_of(covered), malaria_of(plain), "OG: the malaria risk with an apothecary")

    set_feature(REMAKE, true)
    test_update_malaria_risk()
    check(malaria_of(covered) < malaria_of(plain), "remake: the malaria risk with an apothecary")
    set_building_property(served.lived, "common_health", 5)
    test_figure_provide_service(served.walker)
    check_equal(common_health(served.lived), 50, "remake: the health of the served house")
}
