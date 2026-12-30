require tests/services

let ONE_WALKER = "gameplay_juggler_school_one_walker"

function send_juggler(service : Service; school : int) : int {
    building_at(school).figure_spawn_delay = 3
    let jugglers = test_count_figures(service.walker)
    return service.walkers_after_day(school) - jugglers
}

[export]
function run_test() {
    set_feature(ONE_WALKER, false)
    test_reload_city_session()
    test_set_treasury(100000)
    let jugglers = Service(kind = BuildingType.juggler_school, walker = FigureType.juggler, staff = 5)
    let school = place_service(jugglers)
    check_equal(jugglers.send_juggler(school), 1, "OG: the first juggler")
    check_equal(jugglers.send_juggler(school), 1, "OG: a juggler while the first one is in the city")

    set_feature(ONE_WALKER, true)
    let second = place_service(jugglers)
    check_equal(jugglers.send_juggler(second), 1, "one walker: the first juggler")
    check_equal(jugglers.send_juggler(second), 0, "one walker: a juggler while the first one is in the city")
}
