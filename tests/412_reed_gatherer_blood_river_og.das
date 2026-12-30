require tests/events

function send_gatherer(home : int) : int {
    let gatherer = create_figure(FigureType.reed_gatherer, building_tile(home) + int2(2, 1))
    test_figure_set_home(gatherer, home)
    test_figure_set_action(gatherer, int(ReedGathererAction.recalculate))
    test_figure_set_wait_ticks(gatherer, 10)
    test_figure_action_perform(gatherer)
    return gatherer
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(10000)
    let home = test_building_place(BuildingType.reed_gatherer)
    check_building_placed(home, BuildingType.reed_gatherer)
    for (y in range(3)) {
        for (x in range(4, 7)) {
            let tile = building_tile(home) + int2(x, y)
            map_terrain_add(tile, TERRAIN_MARSHLAND)
            test_map_set_vegetation_growth(tile.x, tile.y, 255)
        }
    }
    test_map_routing_update_land()

    let calm = send_gatherer(home)
    check(is_alive(calm), "a gatherer on usual days")
    check_equal(test_figure_get_action(calm), int(ReedGathererAction.goto_resource), "the gatherer heads for the reeds")
    check_equal(test_blood_river_sweep_active(), 0, "the river of blood before the event")
    fire_event(ChainEvent(kind = EventType.blood_river, amount = 1))
    check_equal(test_blood_river_sweep_active(), 1, "the river of blood after the event")
    check(!is_alive(send_gatherer(home)), "a gatherer dies while the river of blood sweeps")
}
