require tests/integral_test

// OG: a shrine gives a house no religion. With gameplay_change_shrine_house_access a shrine within 3 tiles
// counts as one god.

let FEATURE = "gameplay_change_shrine_house_access"

function check_house(house : int; feature : bool; shrine_access, gods : int) {
    set_feature(FEATURE, feature)
    test_update_religion_supply_houses()
    test_house_calculate_culture_aggregates()
    check_equal(test_building_property_int(house, "shrine_access"), shrine_access, "shrine access, feature {feature}")
    check_equal(test_building_property_int(house, "num_gods"), gods, "gods of the house, feature {feature}")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(10000)
    allow_building(BuildingType.shrine_osiris)

    let house = create_building(BuildingType.house_crude_hut, map_center())
    test_house_set_population(house, 5)
    create_building(BuildingType.shrine_osiris, map_center() + int2(1, 0))

    check_house(house, false, 0, 0)
    check_house(house, true, 1, 1)
}
