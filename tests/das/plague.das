module plague shared public

require tests/frogs public

let CARRIER = FigureType.plagued_citizen

enum CarrierAction {
    created = 8
    going_to_road = 9
    roaming = 10
}

function start_plague_city() {
    set_feature("gameplay_change_plagued_citizen_remake", false)
    test_reload_city_session()
    test_set_treasury(500000)
    city_remove_figures(int(CARRIER))
}

function build_lived_hut(tile : int2; people : int) : int {
    let hut = build_hut(tile)
    check(hut != 0, "a hut at {tile}")
    check_equal(test_house_set_population(hut, people), people, "people in the hut at {tile}")
    return hut
}

function is_corpse(id : int) : bool {
    return test_figure_is_dying(id) == 1
}

function is_gone(id : int) : bool {
    return !is_alive(id) && !is_corpse(id)
}
