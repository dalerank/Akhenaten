require tests/integral_test

let SERVICE = int(BuildingSlot.service)

function staff_palace(palace, workers : int) {
    test_building_set_workers(palace, workers)
    test_city_buildings_update_tick()
}

function taxman_leaves(office : int) : bool {
    building_at(office).figure_spawn_delay = 99
    test_building_call(office, "spawn_figure")
    return test_building_figure_id(office, SERVICE) != 0
}

function count_taxed(office : int; tile : int2) : int {
    let taxman = create_figure(FigureType.tax_collector, tile)
    test_figure_set_home(taxman, office)
    return test_figure_provide_service(taxman)
}

[export]
function run_test() {
    test_ensure_city_session()
    let center = map_center()
    check(!city_palace_allows_tax_collectors(), "tax collectors without a palace")
    let palace = create_building(BuildingType.village_palace, center - int2(12, 0))
    test_city_buildings_update_tick()
    let staff = int(building_at(palace).max_workers)
    check(staff > 0, "jobs in the palace")
    staff_palace(palace, staff)
    check_equal(city_get_palace_id(), palace, "the palace of the city")
    check(city_palace_allows_tax_collectors(), "tax collectors with a palace")

    let office = create_building(BuildingType.tax_collector, center)
    test_building_set_houses_covered(office, 100)
    building_at(office).has_road_access = true
    let clerks = int(building_at(office).max_workers)
    check(clerks > 0, "jobs in the tax office")
    test_building_set_workers(office, clerks)
    staff_palace(palace, 0)
    check(!city_palace_allows_tax_collectors(), "tax collectors with an empty palace")
    check(!taxman_leaves(office), "a tax collector leaves with an empty palace")
    staff_palace(palace, staff)
    check(taxman_leaves(office), "a tax collector leaves with a staffed palace")

    create_building(BuildingType.pottery_workshop, center + int2(8, 0))
    let hut = create_building(BuildingType.house_crude_hut, center + int2(8))
    check(test_house_set_population(hut, 20) > 0, "people in the hut")
    check_equal(count_taxed(office, center + int2(8, 0)), 0, "houses at the workshop")
    check(count_taxed(office, center + int2(8)) >= 1, "houses at the hut")
}
