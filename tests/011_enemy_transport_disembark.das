require tests/ships

// An enemy transport lands its soldiers. A sea invasion brings transports and warships, and Seth sinks every enemy ship.

let ENEMY = EnemyType.hittite

[export]
function run_test() {
    test_reload_city_session()
    let ship = test_enemy_transport_spawn_loaded(ENEMY, 4)
    check(test_enemy_transport_has_troops(ship) != 0, "soldiers on board")
    let landed = act_until(ship, 400, $() => test_enemy_transport_has_troops(ship) == 0)
    check(landed, "the transport lands its soldiers")
    check(test_count_visible_enemy_soldiers() >= 1, "soldiers on the shore")

    test_reload_city_session()
    check(test_start_sea_invasion(ENEMY, 8, 1) != 0, "a sea invasion starts")
    check(test_count_enemy_transports() >= 1, "transports of the invasion")
    check(test_count_enemy_warships() >= 1, "warships of the invasion")

    test_reload_city_session()
    check(test_spawn_enemy_warship_on_water(ENEMY) != 0, "an enemy warship on the water")
    check(test_count_enemy_warships() >= 1, "enemy warships before Seth")
    test_seth_sink_all_ships()
    check_equal(test_count_enemy_warships(), 0, "enemy warships after Seth")
}
