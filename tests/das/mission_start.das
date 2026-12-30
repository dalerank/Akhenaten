module mission_start shared public

require tests/events public

struct MissionStart {
    id : int
    events : int
    cities : int
    routes : int
    message : string
}

function start_mission(want : MissionStart) {
    game_load_mission(want.id, 1)
    var cities = 0
    for (id in range(80)) {
        cities += trade_city(id).in_use ? 1 : 0
    }
    var routes = 0
    for (id in range(50)) {
        routes += empire_trade_route_num_points(id) > 0 ? 1 : 0
    }
    check_equal(test_events_count(), want.events, "the events of the mission {want.id}")
    check_equal(cities, want.cities, "the cities of the mission {want.id}")
    check_equal(routes, want.routes, "the routes of the mission {want.id}")
    if (want.message != "") {
        test_process_events()
        check(count_messages(lang_get_message_uid(want.message)) > 0, "the message {want.message}")
    }
}

function check_on_map(names) {
    for (name in names) {
        check(trade_city(empire_city(name)).in_use, "{name} is on the map")
    }
}

function check_city(name : string; kind : EmpireCity) {
    check_equal(trade_city(empire_city(name)).kind, kind, "the kind of {name}")
}

function check_route(name : string; route : int) {
    check_equal(int(trade_city(empire_city(name)).route_id), route, "the route of {name}")
}

function check_no_route(names) {
    for (name in names) {
        check_route(name, 0)
    }
}

function check_sea_route(name : string; route : int) {
    check(empire_trade_route_num_points(route) > 0, "the route {route} is on the map")
    check(trade_city(empire_city(name)).is_sea_trade, "{name} trades by sea")
}

function check_sells(name : string; resource : Resource) {
    test_city_set_trade(resource, int(TradeStatus.import), 10000)
    check(test_empire_can_import_from(empire_city(name), resource), "{name} sells {resource}")
}

function check_allowed(kinds; allowed : bool) {
    for (kind in kinds) {
        check_equal(scenario_building_allowed(int(kind)), allowed, "{kind} can be built")
    }
}

function check_monuments(want : int2) {
    check_equal(int2(scenario_monuments_first(), scenario_monuments_second()), want, "the monuments of the mission")
}
