require tests/ships

// OG invasion_start_sea (invasion.c:139): one transport for 16 soldiers, 150 soldiers at most. The ships wait n * 40 + 10
// ticks, sail for one landing point, and there are no soldiers before a ship lands.

let SOLDIERS = fixed_array(16, 16, 8)

[export]
function run_test() {
    let ships <- start_sea_invasion(40)
    check_equal(length(ships), length(SOLDIERS), "transports for 40 soldiers")
    let landing = map_center() + LANDING_POINT
    for (ship, soldiers, i in ships, SOLDIERS, count()) {
        check_equal(test_enemy_transport_soldiers(ship), soldiers, "soldiers of the ship {i}")
        check_equal(test_figure_get_wait_ticks(ship), i * 40 + 10, "the wait of the ship {i}")
        check_equal(test_figure_get_action(ship), int(ActionEnemyTransport.waiting), "the action of the ship {i}")
        check(test_enemy_transport_has_troops(ship) != 0, "soldiers on board of the ship {i}")
        check_equal(landing_of(ship), landing, "the landing point of the ship {i}")
        check_equal(test_enemy_transport_invasion_seq(ship), test_enemy_transport_invasion_seq(ships[0]),
            "the invasion of the ship {i}")
    }
    check_equal(test_count_enemy_figures(), 0, "soldiers before the landing")

    let fleet <- start_sea_invasion(200)
    var soldiers = 0
    for (ship in fleet) {
        soldiers += test_enemy_transport_soldiers(ship)
    }
    check_equal(length(fleet), 10, "transports for 200 soldiers")
    check_equal(soldiers, 150, "soldiers of the fleet")
    check_equal(test_enemy_transport_soldiers(fleet[length(fleet) - 1]), 6, "soldiers of the last ship")
}
