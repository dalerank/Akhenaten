require tests/services

let SERVICE_CAP = "gameplay_change_dentist_service_cap"

[export]
function run_test() {
    check(!game_feature_default_bool(SERVICE_CAP), "the service cap is off by default")
    check(!game_feature_default_bool("gameplay_change_dentist_toothache"), "the toothache is off by default")
    set_feature(SERVICE_CAP, false)
    test_reload_city_session()
    test_set_treasury(100000)
    let dentists = Service(kind = BuildingType.dentist, walker = FigureType.dentist, staff = 2)
    let office = place_service(dentists)
    city_remove_figures(int(FigureType.dentist))
    dentists.check_spawn_delay(office, 3)

    let served = dentists.check_coverage(office, "dentist", 60)
    set_feature(SERVICE_CAP, true)
    set_building_property(served.lived, "dentist", 60)
    test_figure_provide_service(served.walker)
    check_equal(coverage_of(served.lived, "dentist"), 60, "the coverage above half with the service cap")

    check_by_difficulty(BuildingType.dentist, "fire_risk", fixed_array(4, 15, 20, 24, 30))
    check_equal(test_building_dcy(BuildingType.dentist, "damage_risk", 0), 0, "damage risk")
}
