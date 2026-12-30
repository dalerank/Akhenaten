require tests/services

let LIBRARY = BuildingType.library
let ORACLE_UPGRADE = 2
let PAPYRUS = fixed_array(5, 10, 20, 40, 60)
let ORACLE_PAPYRUS = fixed_array(0, 6, 12, 28, 54)

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let librarians = Service(kind = LIBRARY, walker = FigureType.librarian, staff = 30)
    let library = place_service(librarians)
    city_remove_figures(int(FigureType.librarian))
    let cost = PAPYRUS[difficulty_level()]
    librarians.check_paid_on_spawn(library, Resource.papyrus, cost)

    let second = place_service(librarians)
    add_goods(second, Resource.papyrus, cost)
    librarians.check_spawn_delay(second, 5)
    check_goods_discount(second, Resource.papyrus, BuildingType.temple_complex_ptah, ORACLE_UPGRADE, PAPYRUS, ORACLE_PAPYRUS)

    check_by_difficulty(LIBRARY, "cost", fixed_array(90, 360, 450, 540, 675))
    check_by_difficulty(LIBRARY, "fire_risk", fixed_array(6, 25, 30, 36, 45))
    check_by_difficulty(LIBRARY, "damage_risk", fixed_array(1, 3, 5, 6, 7))
}
