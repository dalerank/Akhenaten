require tests/events
require tests/military

// OG city_mummies_start: without a building to rise from the mummies do not come, but the message 496 does. A mummy is a
// target of soldiers.

let MUMMY = FigureType.mummy
let MUMMIES_ATTACK = 496
let TEMPLE = BuildingType.temple_ra

function place_temple(tile : int2) : int {
    allow_building(TEMPLE)
    test_set_treasury(500000)
    let id = test_building_place(TEMPLE, tile)
    return id != 0 ? id : create_building(TEMPLE, tile)
}

function kill_mummies() {
    for (mummy in figures_of(MUMMY)) {
        test_figure_kill(mummy)
    }
}

[export]
function run_test() {
    test_reload_city_session()
    let probe = create_figure(MUMMY)
    check_equal(figure_get_type(probe), int(MUMMY), "the type of a mummy")
    check(test_figure_is_enemy(probe) != 0, "a mummy is an enemy")
    test_figure_kill(probe)
    city_remove_figures(int(MUMMY))

    let messages = count_messages(MUMMIES_ATTACK)
    fire_event(ChainEvent(tag_id = 8501, kind = EventType.mummy, amount = 2))
    check_equal(test_count_figures(MUMMY), 0, "mummies without a temple")
    check_equal(count_messages(MUMMIES_ATTACK), messages + 1, "messages of the mummies")

    let temple = place_temple(map_center())
    let corner = building_tile(temple)
    for (y in range(-3, 7)) {
        test_make_road(corner.x - 1, corner.y + y)
    }
    test_building_set_road_access(temple, corner.x - 1, corner.y)
    test_map_routing_update_land()
    let mummy = test_mummy_start_plague(1)
    check(mummy != 0 && figure_is_valid(mummy), "a mummy rises from the temple")
    let tile = figure_get_tile(mummy)
    let target = test_soldier_combat_target(tile.x, tile.y, 12)
    check_equal(figure_get_type(target), int(MUMMY), "the target of a soldier")
    kill_mummies()
    check_equal(test_count_figures(MUMMY), 0, "mummies after the fight")
}
