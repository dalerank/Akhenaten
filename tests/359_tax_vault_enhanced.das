require tests/integral_test

// Enhanced tax collection (gameplay_change_new_tax_collection_system): the monthly tax of a house goes only to the
// tax collector that visited it; a stale or foreign collector id credits nobody, and the collector's vault
// saturates instead of wrapping.

let FULL_VAULT = 65535

function collect_for(house, collector : int) {
    test_house_set_tax_visit(house, collector)
    city_finance_collect_monthly_taxes()
}

function vault(id : int) : int {
    return test_building_property_int(id, "deben_storage")
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature("gameplay_change_new_tax_collection_system", true)

    let house = create_building(BuildingType.house_crude_hut)
    check(test_house_set_population(house, 370) >= 1, "people live in the house")
    let collector = create_building(BuildingType.tax_collector)
    let well = create_building(BuildingType.well)
    set_city_taxes_tax_percentage(7)

    collect_for(house, well)
    check_equal(vault(well), 0, "the vault of a well")
    check_equal(vault(collector), 0, "the vault of a collector that did not come")

    collect_for(house, collector)
    check(vault(collector) > 0, "the collector that came is paid")
    check_equal(test_house_tax_collector_id(house), 0, "the collector the house remembers")

    set_building_property(collector, "deben_storage", FULL_VAULT - 1)
    collect_for(house, collector)
    check_equal(vault(collector), FULL_VAULT, "the vault after one more collection")
}
