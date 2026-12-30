require tests/services

let SERVICE_CAP = "gameplay_change_physician_service_cap"
let MALARIA_CUT = 25

[export]
function run_test() {
    check(!game_feature_default_bool(SERVICE_CAP), "the service cap is off by default")
    set_feature(SERVICE_CAP, false)
    test_reload_city_session()
    test_set_treasury(100000)
    let physicians = Service(kind = BuildingType.physician, walker = FigureType.physician, staff = 8)
    let office = place_service(physicians)
    city_remove_figures(int(FigureType.physician))
    physicians.check_spawn_delay(office, 3)
    let served = physicians.check_coverage(office, "physician", 60)

    let covered = create_hut_in_marsh(map_center() - int2(20, 0), "physician", COVERED)
    let plain = create_hut_in_marsh(map_center() + int2(20, 0), "physician", 0)
    test_update_malaria_risk()
    check(malaria_of(plain) > MALARIA_CUT, "the malaria risk without a physician, {malaria_of(plain)}")
    check_equal(malaria_of(covered), malaria_of(plain) - MALARIA_CUT, "the malaria risk with a physician")

    set_feature(SERVICE_CAP, true)
    test_update_malaria_risk()
    check_equal(malaria_of(covered), malaria_of(plain), "the malaria risk with a physician and the service cap")
    set_building_property(served.lived, "physician", 60)
    test_figure_provide_service(served.walker)
    check_equal(coverage_of(served.lived, "physician"), 60, "the coverage above half with the service cap")
}
