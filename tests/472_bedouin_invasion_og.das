require tests/invasions

// OG Bedouin invasion: a mob of Bedouins only, with the stats of row 99 of Figure_model. On a sea route with no sea point
// they still come by land, without transports. Only an invasion hung under a favour event runs the cycle: months 1 warns
// in the event's own month and attacks in the next one.

let BEDOUIN = FigureType.bedouin

function attack_by_route(route : int) {
    start_invasion_session()
    let id = add_invasion_event(EventInvader.beduins, 8, 1, 1, route)
    add_favour_master(id, EventInvader.beduins)
    run_invasion_month(1, 0)
    run_invasion_month(1, 1)
    check_equal(test_invasion_event_fired(id), 1, "the invasion by route {route} is over")
}

function check_army(route : int) {
    let enemies = test_count_enemy_figures()
    check(enemies > 0, "an army by route {route}")
    check_equal(test_count_figures(BEDOUIN), enemies, "Bedouins in the army by route {route}")
    let formations <- enemy_formation_ids()
    check(length(formations) > 0, "enemy formations by route {route}")
    for (id in formations) {
        let m & = unsafe(get_formation(id))
        check_equal(m.layout, int(FormationLayout.enemy_mob), "the layout of the formation {id}")
        check_equal(m.enemy_type, EnemyType.bedouin, "the nation of the formation {id}")
        check_equal(m.figure_type, BEDOUIN, "the figures of the formation {id}")
    }
}

function check_stat(name : string; want : int) {
    check_equal(figure_get_static_params_property_int(int(BEDOUIN), name), want, "{name} of a Bedouin")
}

[export]
function run_test() {
    attack_by_route(1)
    check_army(1)
    check_equal(test_figure_type_category(BEDOUIN), int(FigureCategory.hostile), "the category of a Bedouin")
    check_stat("max_damage", 70)
    check_stat("attack_value", 12)
    check_stat("defense_value", 0)
    check_stat("missile_defense_value", 0)
    check_equal(test_figure_is_enemy(test_first_figure_of_type(BEDOUIN)), 1, "a Bedouin is an enemy")

    attack_by_route(9)
    check_equal(test_count_enemy_transports(), 0, "transports of the Bedouins")
    check_army(9)
}
