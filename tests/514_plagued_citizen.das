require tests/plague

function create_sick_house() : int {
    let tile = map_center()
    let hut = create_building(BuildingType.house_crude_hut, tile)
    check_equal(test_house_set_population(hut, 40), 40, "people in the sick house")
    set_building_property(hut, "common_health", 5)
    for (x in range(2)) {
        map_terrain_add(tile + int2(x, 1), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_check_kingdome_access()
    return hut
}

function check_carriers_after(command : string) {
    start_plague_city()
    create_sick_house()
    test_run_console_command(command)
    let carriers = test_count_figures(CARRIER)
    check(carriers >= 1, "{carriers} carriers after {command}")
}

[export]
function run_test() {
    start_plague_city()
    let carrier = create_plagued_citizen(create_sick_house())
    check_equal(figure_get_type(carrier), int(CARRIER), "the type of a carrier")
    check_equal(test_count_figures(CARRIER), 1, "carriers from a house")
    check_carriers_after("plague_start 40")
    check_carriers_after("god_minor_curse {int(God.god_bast)}")

    city_remove_figures(int(CARRIER))
    let tile = test_find_buildable_tile(BuildingType.house_crude_hut)
    create_figure(CARRIER, tile)
    let herbalist = create_figure(FigureType.herbalist, tile)
    test_figure_combat_attack_at(herbalist, tile.x, tile.y)
    check_equal(test_count_figures(CARRIER), 0, "carriers after the herbalist has come")

    create_figure(CARRIER, tile)
    test_run_console_command("plague_no")
    check_equal(test_count_figures(CARRIER), 0, "carriers after plague_no")
}
