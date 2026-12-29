require tests/integral_test

// The runtime properties of a house keep what is written to them (evolve_text is a string,
// worst_desirability_building_id an uint16), and the info window names what the house needs.

function check_evolve_text(house : int; text : string) {
    set_building_property(house, "evolve_text", text)
    check_equal(test_building_property_string(house, "evolve_text"), text, "evolve_text")
}

function check_worst_building(house, worst : int) {
    set_building_property(house, "worst_desirability_building_id", worst)
    check_equal(test_building_property_int(house, "worst_desirability_building_id"), worst, "the worst building")
}

[export]
function run_test() {
    test_ensure_city_session()
    let house = create_building(BuildingType.house_meager_shanty)

    check_evolve_text(house, "#cannot_evolve_cause_low_desirability")
    check_evolve_text(house, "")
    check_evolve_text(house, "#house_upgrade_inprogress")
    check_worst_building(house, 42)
    check_worst_building(house, 0)

    test_house_add_population(house, 7)
    with_info_window(house) {
        check_not_equal(test_info_ui_text("evolve_reason"), "", "the reason in the house window")
    }
}
