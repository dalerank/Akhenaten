require tests/services

let GOD_STATUS_KNOWN = 1
let GOD_STATUS_PATRON = 2
let TEMPLE = BuildingType.temple_osiris

function check_people(status, people : int) {
    test_set_god_status(God.god_osiris, status)
    check_equal(test_god_coverage_total(God.god_osiris), people, "people of a temple, the status of the god {status}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let priests = Service(kind = TEMPLE, walker = FigureType.priest, staff = 8)
    let temple = place_service(priests)
    city_remove_figures(int(FigureType.priest))
    priests.check_spawn_delay(temple, 3)

    test_reload_city_session()
    test_building_set_workers(create_building(TEMPLE), 8)
    check_people(GOD_STATUS_KNOWN, 750)
    check_people(GOD_STATUS_PATRON, 375)
}
