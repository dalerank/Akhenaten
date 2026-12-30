require tests/ships

// An enemy transport saved on its way loads as it was and lands its soldiers.

let SAVE = "test_enemy_transport.svx"

struct Voyage {
    tile : int2
    action : int
    soldiers : int
    has_troops : int
    landing : int2
    invasion : int
}

function voyage_of(ship : int) : Voyage {
    return Voyage(tile = figure_get_tile(ship), action = test_figure_get_action(ship),
        soldiers = test_enemy_transport_soldiers(ship), has_troops = test_enemy_transport_has_troops(ship),
        landing = landing_of(ship), invasion = test_enemy_transport_invasion_seq(ship))
}

[export]
function run_test() {
    set_feature("gameplay_enhanced_auto_resolve_invasions", false)
    let ship = start_sea_invasion(12)[0]
    for (_ in range(80)) {
        test_figure_action_perform(ship)
    }
    let before = voyage_of(ship)
    check_equal(before.action, int(ActionEnemyTransport.going_to_landing), "the action before saving")
    save_and_load(SAVE)
    let after = voyage_of(ship)
    check_equal(after.tile, before.tile, "the tile after loading")
    check_equal(after.action, before.action, "the action after loading")
    check_equal(after.soldiers, before.soldiers, "soldiers after loading")
    check_equal(after.has_troops, before.has_troops, "soldiers on board after loading")
    check_equal(after.landing, before.landing, "the landing point after loading")
    check_equal(after.invasion, before.invasion, "the invasion after loading")

    let landed = act_until(ship, 4000, $() => test_enemy_transport_has_troops(ship) == 0)
    check(landed, "the transport lands")
    check_equal(test_count_enemy_figures(), 12, "soldiers on the shore")
}
