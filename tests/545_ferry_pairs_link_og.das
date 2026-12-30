require tests/ferries

function place_in(from, to : int2) : int {
    var tiles : array<int2>
    for (y in range(from.y, to.y + 1)) {
        for (x in range(from.x, to.x + 1)) {
            tiles.push(int2(x, y))
        }
    }
    let landing = try_landing(tiles)
    check(landing != 0, "a landing between {from} and {to}")
    test_process_events()
    return landing
}

function check_pair(pair : FerryPair; what : string) {
    check_equal(ferry_partner_id(pair.north), pair.south, "the other landing of {pair.north} {what}")
    check_equal(ferry_partner_id(pair.south), pair.north, "the other landing of {pair.south} {what}")
    let from = building_tile(pair.north)
    let to = building_tile(pair.south)
    check(test_citizen_road_by_ferry(from.x, from.y, to.x, to.y), "the way over the river from {pair.north} {what}")
}

[export]
function run_test() {
    set_feature("gameplay_change_ferry_remake", false)
    test_reload_city_session()
    test_set_treasury(10000)
    let center = map_center()
    dig_river(center + int2(-2, -14), center + int2(1, 3))
    dig_river(center + int2(-2, -2), center + int2(14, 3))
    fill_river()
    test_set_scenario_river_points(center.x, center.y, center.x, center.y)

    check(test_planner_enter_build_mode(BuildingType.ferry), "the ferry mode")
    let treasury = city_finance_treasury()
    let west = place_in(center + int2(-5, -6), center + int2(-1, -6))
    let paid = city_finance_treasury()
    check(paid < treasury, "the first landing is paid, {treasury - paid}")
    let first = FerryPair(north = west, south = place_in(center + int2(0, -7), center + int2(3, -5)))
    check_equal(city_finance_treasury(), paid, "the treasury after the second landing")
    let second = FerryPair(north = place_in(center + int2(3, -4), center + int2(6, -2)),
        south = place_in(center + int2(3, 2), center + int2(7, 4)))
    test_planner_exit_build_mode()
    check_pair(first, "")
    check_pair(second, "")

    save_and_load("test_ferry_pairs.svx")
    check_pair(first, "after loading")
    check_pair(second, "after loading")
    check_equal(test_save_roundtrip("test_ferry_pairs.svx"), "", "what changes in a save")

    test_building_release_slot(first.south, 1)
    check_equal(ferry_partner_id(first.north), 0, "the other landing after it is deleted")
    check_equal(ferry_partner_id(second.north), second.south, "the second ferry after a landing of the first is deleted")

    check(test_planner_enter_build_mode(BuildingType.ferry), "the ferry mode again")
    let lonely = place_in(center + int2(0, -13), center + int2(3, -10))
    test_planner_exit_build_mode()
    test_run_ticks(2)
    check(building_at(lonely) == null, "the first landing of a pair is gone")
}
