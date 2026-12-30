require tests/ships

// OG invasion_start_sea (invasion.c:170): warships start before the transports, hidden, 25 ticks apart, also without
// soldiers. Those of Egypt start on the sea point itself.

let WAR_SHIP = FigureType.enemy_hittite_war_ship

[export]
function run_test() {
    start_fleet(EnemyType.hittite, 16, 3)
    let ships <- figures_of(WAR_SHIP)
    check_equal(length(ships), 3, "warships with 16 soldiers")
    for (ship, i in ships, count()) {
        check_equal(test_figure_get_wait_ticks(ship), 25 * i + 10, "the wait of the warship {i}")
        check_equal(test_figure_get_action(ship), int(ActionEnemyWarship.waiting), "the action of the warship {i}")
        check_equal(test_figure_is_visible(ship), 0, "the warship {i} is hidden")
    }

    start_fleet(EnemyType.hittite, 0, 2)
    check_equal(length(figures_of(WAR_SHIP)), 2, "warships without soldiers")
    check_equal(test_count_enemy_transports(), 0, "transports without soldiers")

    start_fleet(EnemyType.egyptian, 0, 2)
    let royal <- figures_of(FigureType.enemy_egyptian_warship)
    check_equal(length(royal), 2, "warships of Egypt")
    for (ship in royal) {
        check_equal(figure_get_tile(ship), map_center() + FLEET_POINT, "the tile of the warship {ship}")
    }
}
