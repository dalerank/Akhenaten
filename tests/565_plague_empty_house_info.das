require tests/integral_test

// A house that plague has emptied is not a vacant lot, and its info window says something.

[export]
function run_test() {
    test_reload_city_session()
    let house = create_building(BuildingType.house_sturdy_hut, int2(25, 25))
    test_house_set_population(house, 0)
    set_building_property(house, "has_plague", true)
    set_building_property(house, "disease_days", 3)
    check(!building_at(house).is_vacant_lot, "a plague house is not a vacant lot")

    with_info_window(house) {
        let people = test_info_ui_text("people_text")
        let additional = test_info_ui_text("additional_info")
        check(people != "" || additional != "", "the window of a plague house has a text")
    }
}
