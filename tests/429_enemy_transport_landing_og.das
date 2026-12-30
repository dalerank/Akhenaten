require tests/ships

// OG figure_enemy_transport_action: a transport sails to the landing point, puts its soldiers on the shore, waits again and
// leaves for the river exit, where it is gone.

let NEAR_LANDING = int2(-4, 1)
let RIVER_EXIT = int2(-9, 6)

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    let ship = start_sea_invasion(16)[0]
    let center = map_center()
    set_river(center + int2(8, 1), center + RIVER_EXIT)
    let start = figure_get_tile(ship)
    var sails = false
    act_until(ship, 4000) {
        sails ||= test_figure_get_action(ship) == int(ActionEnemyTransport.going_to_landing)
        return test_enemy_transport_has_troops(ship) == 0
    }
    check(sails, "the transport sails to the landing point")
    check_equal(test_enemy_transport_has_troops(ship), 0, "soldiers on board after the landing")
    let way = figure_get_tile(ship) - start
    check(abs(way.x) + abs(way.y) >= 8, "the way of the transport, {way}")
    check_equal(figure_get_tile(ship), center + NEAR_LANDING, "the tile where it lands")
    check_equal(test_count_enemy_figures(), 16, "soldiers on the shore")
    check_equal(test_figure_get_action(ship), int(ActionEnemyTransport.waiting), "the action after the landing")
    check(test_figure_get_wait_ticks(ship) > 0, "the wait after the landing")

    var leaves = false
    act_until(ship, 6000) {
        leaves ||= test_figure_get_action(ship) == int(ActionEnemyTransport.leaving)
        return !is_afloat(ship)
    }
    check(leaves, "the transport leaves")
    check(!is_afloat(ship), "the transport is gone")
    check_equal(figure_get_tile(ship), center + RIVER_EXIT, "the tile where it is gone")
}
