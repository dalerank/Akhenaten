require tests/animals

// OG formation_herd_update: the oracle of an Osiris temple complex halves the respawn delay of the prey (4 -> 2).

function check_respawn_delay(herd, delay : int; what : string) {
    test_figure_kill(living_herd(herd, FigureType.ostrich)[0])
    let left = length(living_herd(herd, FigureType.ostrich))
    for (update in range(1, delay + 1)) {
        test_herd_update(herd)
        check_equal(length(living_herd(herd, FigureType.ostrich)), left, "the herd {what} after {update} updates")
    }
    test_herd_update(herd)
    check_equal(length(living_herd(herd, FigureType.ostrich)), left + 1, "the herd {what} after its delay of {delay}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    city_remove_animals()
    let home = find_herd_tile(FigureType.ostrich)
    let herd = test_create_herd(home.x, home.y, FigureType.ostrich, 4)
    check_respawn_delay(herd, 4, "without a temple complex")
    let complex = place_osiris_complex()
    check_respawn_delay(herd, 4, "with a complex without the oracle")
    set_building_property(complex, "temple_complex_upgrades", ORACLE_UPGRADE)
    check_respawn_delay(herd, 2, "with the oracle")
}
