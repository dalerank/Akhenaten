require tests/integral_test

let PALACES = fixed_array(BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace)
let TREASURY = 5200

function treasury_share(id : int) : int {
    test_government_distribute_treasury()
    return int(building_at(id).tax_income_or_storage)
}

[export]
function run_test() {
    set_feature("gameplay_change_new_tax_collection_system", false)
    test_ensure_city_session()
    test_set_treasury(TREASURY)
    check_equal(test_city_has_palace(), 0, "a palace on the map")

    let palace = create_building(BuildingType.village_palace, map_center())
    test_city_buildings_update_tick()
    check_equal(test_city_has_palace(), 1, "the palace of the city")
    for (kind in PALACES) {
        check(unique_building_built(kind), "no second palace, {kind}")
    }

    test_building_set_workers(palace, 0)
    check_equal(treasury_share(palace), TREASURY, "the share of the palace alone")
    let office = create_building(BuildingType.tax_collector, map_center() + int2(8, 0))
    check_equal(treasury_share(palace), 5000, "the share of the palace with a tax office")
    check_equal(treasury_share(office), 200, "the share of the tax office")

    test_destroy_buildings_of_type(BuildingType.village_palace)
    test_city_buildings_update_tick()
    check_equal(test_city_has_palace(), 0, "the palace after it is destroyed")
}
