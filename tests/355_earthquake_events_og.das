require tests/events

// OG disaster_events.c:157-229, scenario_earthquake_process: in the month of the event all four fronts start on the
// earthquake point, one random front moves every `delay` ticks and the quake is over after amount * 25 steps. Quakes run one
// after another. Each step also draws the meadow, walls and canals anew.

let STALE_IMAGE = 77777
let BLOCKED = TERRAIN_ELEVATION | TERRAIN_ROCK | TERRAIN_WATER

enum QuakeState {
    waiting = 0
    running = 1
    over = 2
}

function find_free_tile() : int2 {
    for (radius in range(40)) {
        for (x in range(-radius, radius + 1)) {
            for (y in range(-radius, radius + 1)) {
                if (!map_terrain_is(map_center() + int2(x, y), BLOCKED)) {
                    return map_center() + int2(x, y)
                }
            }
        }
    }
    panic("no free tile")
    return int2(-1)
}

function create_stale_meadow(point : int2) : int2 {
    for (x in range(6, 30)) {
        let tile = point + int2(x, 0)
        if (!map_terrain_is(tile, BLOCKED)) {
            test_map_set_meadow(tile.x, tile.y, STALE_IMAGE)
            return tile
        }
    }
    panic("no tile for the meadow")
    return int2(-1)
}

function add_quake(tag, amount, delay : int) : int {
    create_chain_event(ChainEvent(tag_id = tag, kind = EventType.earthquake, amount = amount,
        trigger = EventTriggerType.once))
    city_request_set_param(tag, "delay", delay)
    return test_event_id_by_tag(tag)
}

function check_quake(quake : int; state : QuakeState; steps : int; when : string) {
    check_equal(test_event_state(quake), int(state), "the state of the quake {when}")
    check_equal(test_earthquake_duration(quake), steps, "the steps of the quake {when}")
}

[export]
function run_test() {
    test_reload_city_session()
    let point = find_free_tile()
    test_set_earthquake_point(point.x, point.y)
    let meadow = create_stale_meadow(point)
    let first = add_quake(47101, 1, 2)
    let second = add_quake(47102, 2, 0)

    test_earthquake_tick(1)
    check_quake(first, QuakeState.running, 0, "at the start")
    check_quake(second, QuakeState.waiting, 0, "that waits")
    for (front in range(4)) {
        check_equal(test_earthquake_front(first, front), point.x * 1000 + point.y, "the start of the front {front}")
    }
    check_not_equal(map_image_at(meadow), STALE_IMAGE, "the image of the meadow")

    test_earthquake_tick(49)
    check_quake(first, QuakeState.running, 24, "in the tick 49")
    test_earthquake_tick(1)
    check_quake(first, QuakeState.over, 25, "in the tick 50")
    test_earthquake_tick(1)
    check_equal(test_event_state(second), int(QuakeState.running), "the state of the second quake after the first")
    test_earthquake_tick(50)
    check_quake(second, QuakeState.over, 50, "that ran after the first")
    test_set_earthquake_point(-1, -1)
}
