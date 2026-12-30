require tests/events

// OG city_disasters.c:331-381, plagues.c:182-220: the event sends a message and raises a mummy on the road by a temple, a
// mortuary or a tomb. Every victim of a mummy rises as a mummy on its tile, up to the amount of the event.

let SAVE = "test_mummies.svx"
let MUMMY = FigureType.mummy
let TEMPLE = BuildingType.temple_osiris
let MUMMY_MESSAGE = 496
let MOST_MUMMIES = 2
let ROAD_RADIUS = 6

function build_temple() : int2 {
    allow_building(TEMPLE)
    var temple = test_building_place(TEMPLE, map_center())
    if (temple == 0) {
        temple = create_building(TEMPLE, map_center())
    }
    let road = building_tile(temple) - int2(1, 0)
    for (y in range(-3, 7)) {
        test_make_road(road.x, road.y + y)
    }
    test_building_set_road_access(temple, road.x, road.y)
    test_map_routing_update_land()
    return road
}

function kill_victim(mummy : int) : int2 {
    let tile = figure_get_tile(mummy)
    let victim = create_figure(FigureType.immigrant, tile)
    check(test_figure_combat_attack_at(mummy, tile.x, tile.y) != 0, "the mummy attacks a citizen on its tile")
    test_figure_kill(victim)
    test_figure_action_perform(mummy)
    return tile
}

function check_first_mummy(road : int2) : int {
    let mummies <- figures_of(MUMMY)
    if (!check_equal(length(mummies), 1, "mummies after the event")) {
        panic("no mummy")
    }
    let tile = figure_get_tile(mummies[0])
    let way = abs(tile - road)
    check(max(way.x, way.y) <= ROAD_RADIUS, "the mummy is by the temple, {way} from its road")
    check(map_terrain_is(tile, TERRAIN_ROAD), "the mummy is on the road")
    return mummies[0]
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(500000)
    city_remove_figures(int(MUMMY))
    let road = build_temple()
    let messages = count_messages(MUMMY_MESSAGE)
    fire_event(ChainEvent(kind = EventType.mummy, amount = MOST_MUMMIES))
    check_equal(test_plagues_mummies_max(), MOST_MUMMIES, "the most mummies")
    check_equal(count_messages(MUMMY_MESSAGE), messages + 1, "messages of the event")
    let first = check_first_mummy(road)

    let grave = kill_victim(first)
    let mummies <- figures_of(MUMMY)
    if (check_equal(length(mummies), 2, "mummies after a victim")) {
        let risen = mummies[0] == first ? mummies[1] : mummies[0]
        check_equal(figure_get_tile(risen), grave, "the tile of the risen mummy")
    }
    kill_victim(first)
    check_equal(length(figures_of(MUMMY)), MOST_MUMMIES, "mummies after one more victim")

    save_and_load(SAVE)
    check_equal(test_plagues_mummies_max(), MOST_MUMMIES, "the most mummies after loading")
    city_remove_figures(int(MUMMY))
}
