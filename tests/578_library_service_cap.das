require tests/integral_test

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let center = map_center()
    let library = test_building_create(BuildingType.library, center.x + 10, center.y + 10)
    let house = test_building_create(BuildingType.house_crude_hut, center.x, center.y)
    if (!check(library != 0 && house != 0 && test_house_set_population(house, 10) >= 1, "a library and a house")) {
        return
    }
    let librarian = test_figure_create(FigureType.librarian, center.x, center.y + 1)
    test_figure_set_home(librarian, library)

    set_feature("gameplay_change_library_service_cap", false)
    set_building_property(house, "library", 0)
    check_equal(test_figure_provide_service(librarian), 1, "OG: houses without road that are served")
    check(test_building_property_int(house, "library") > 0, "OG: the house without road has the library")

    set_feature("gameplay_change_library_service_cap", true)
    set_building_property(house, "library", 0)
    check_equal(test_figure_provide_service(librarian), 0, "Enhanced: houses without road that are served")
    check_equal(test_building_property_int(house, "library"), 0, "Enhanced: the library of the house without road")
}
