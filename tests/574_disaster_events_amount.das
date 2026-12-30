require tests/events

// OG closes one gold mine whatever the amount of the event is. The Enhanced feature closes as many as the amount.

let MINES = 3

function count_collapsed(use_amount : bool) : int {
    test_reload_city_session()
    set_feature("gameplay_change_disaster_events_use_amount", use_amount)
    var mines : array<int>
    for (i in range(MINES)) {
        mines.push(create_building(BuildingType.gold_mine, map_center() + int2(4 * i, 0)))
    }
    fire_event(ChainEvent(kind = EventType.gold_mine_collapse, amount = MINES))
    var collapsed = 0
    for (mine in mines) {
        collapsed += test_building_is_rubble(mine)
    }
    return collapsed
}

[export]
function run_test() {
    check_equal(count_collapsed(false), 1, "mines that collapse in OG")
    check_equal(count_collapsed(true), MINES, "mines that collapse by the amount")
}
