require tests/requests

struct FavourInvasion {
    tag_id : int
    invader : EventInvader
    amount : int
    months_initial : int
    route : int
    empire_route : int
    trigger : EventTriggerType
}

struct Step {
    month : int
    anim : int
    offset : int2
}

let INVASION_ROUTE = 18
let TROOPS_ROUTE = 19
let LAND = 1
let SEA = 2
let LEG = 1200
let TROOPS_TAG = 53011

let INVASION = fixed_array(
    Step(month = 6, offset = int2(2400, 0)),
    Step(month = 8, offset = int2(1585, 0)),
    Step(month = 9, offset = int2(1200, 0)),
    Step(month = 9, anim = 90, offset = int2(1150, 0)),
    Step(month = 12, offset = int2(0, 0))
)
let AWAY = fixed_array(
    Step(month = 0, offset = int2(0, 0)),
    Step(month = 1, offset = int2(405, 0)),
    Step(month = 3, offset = int2(1200, 0)),
    Step(month = 5, offset = int2(1200, 815))
)
let BACK = fixed_array(
    Step(month = 12, offset = int2(1200, 1200)),
    Step(month = 13, offset = int2(1200, 795))
)

function set_month(month : int) {
    test_simtime_set(1 + month / 12, month % 12)
}

function markers_of(event : int; anim : int = 0) : array<int> {
    test_empire_markers_rebuild(anim)
    var found : array<int>
    for (i in range(empire_markers_count())) {
        if (empire_marker(i).event_id == event) {
            found.push(i)
        }
    }
    return <- found
}

function check_no_marker(event : int; when : string) {
    check_equal(length(markers_of(event)), 0, "the markers of the event {when}")
}

struct Walk {
    event : int
    kind : EmpireMarkerKind
    by_sea : bool
    ours : int2

    function const check_step(step : Step) {
        let found <- markers_of(self.event, step.anim)
        if (check_equal(length(found), 1, "the markers of {self.kind} in the month {step.month}")) {
            check_equal(empire_marker(found[0]).kind, self.kind, "the marker in the month {step.month}")
            check_equal(empire_marker(found[0]).by_sea, self.by_sea, "{self.kind} by sea")
            check_equal(empire_marker(found[0]).pos, self.ours + step.offset, "{self.kind} in the month {step.month}")
        }
    }

    function const check_pick() {
        let found <- markers_of(self.event)
        empire_map_select_object(empire_marker(found[0]).pos - empire_map_get_scroll() + int2(3, 0))
        check_equal(empire_markers_selected_kind(), int(self.kind), "the marker that is picked")
        empire_map_clear_selected_object()
        check_equal(empire_markers_selected_kind(), -1, "the marker without a pick")
    }
}

function make_route(route, kind : int; far, middle, ours : int2) {
    test_empire_route_set(route, kind, far, middle, ours)
    check_equal(test_empire_route_path_length(route), 482, "the points of the route {route}")
    check_equal(test_empire_route_travel_months(route), 6, "the months of the route {route}")
}

function send_favour_invasion() : int {
    set_month(0)
    let master = call_record_native("city_create_invasion", FavourInvasion(tag_id = 53001, invader = EventInvader.enemy,
        amount = 10, months_initial = 12, route = 1, empire_route = INVASION_ROUTE, trigger = EventTriggerType.by_favour))
    let army = test_events_count()
    test_kingdom_set_rating(0)
    test_kingdom_favour_update()
    check_equal(test_event_parent(army), master, "the event that sends the army")
    check_no_marker(master, "that only sends the army")
    return army
}

function check_invasion(ours : int2) {
    let middle = ours + int2(LEG, 0)
    make_route(INVASION_ROUTE, LAND, ours + int2(2 * LEG, 0), middle, ours)
    check_equal(test_empire_route_path_point(INVASION_ROUTE, 241), middle, "the point in the middle of the route")

    let army = send_favour_invasion()
    set_month(5)
    check_no_marker(army, "7 months before the attack")
    let walk = Walk(event = army, kind = EmpireMarkerKind.invasion, by_sea = false, ours = ours)
    for (step in INVASION) {
        set_month(step.month)
        walk.check_step(step)
    }
    set_month(13)
    check_no_marker(army, "after the attack")
}

function run_months(first, last : int) {
    for (month in range(first, last + 1)) {
        set_month(month)
        test_process_scenario_events()
    }
}

function find_city() : int {
    for (id in range(1, 80)) {
        if (test_empire_city_trade_only(id, Resource.pottery, 1500) >= 0 && test_empire_city_set_route(id, TROOPS_ROUTE)) {
            return id
        }
    }
    panic("no city for the troops")
    return 0
}

function send_troops(city : int) : int {
    set_month(0)
    test_kingdom_set_rating(50)
    test_set_seth_protect_troops(0)
    test_land_company_create(16)
    send_request(CityRequest(tag_id = TROOPS_TAG, resource = Resource.troops, amount = 10, months_initial = 12,
        subtype = int(EventSubtype.distant_battle), city_id = city))
    let event = test_event_id_by_tag(TROOPS_TAG)
    check_no_marker(event, "before the troops are sent")
    test_request_dispatch_by_tag(TROOPS_TAG)
    check_equal(test_request_months_left(TROOPS_TAG), 6, "the months of the way there")
    return event
}

function check_troops(ours : int2; city : int) {
    make_route(TROOPS_ROUTE, SEA, ours + int2(LEG), ours + int2(LEG, 0), ours)
    let event = send_troops(city)
    let away = Walk(event = event, kind = EmpireMarkerKind.troops_away, by_sea = true, ours = ours)
    var month = 0
    for (step in AWAY) {
        run_months(month + 1, step.month)
        month = step.month
        away.check_step(step)
    }
    away.check_pick()

    let back = Walk(event = event, kind = EmpireMarkerKind.troops_return, by_sea = true, ours = ours)
    for (step in BACK) {
        run_months(month + 1, step.month)
        month = step.month
        check_state(TROOPS_TAG, RequestState.troops_return, "in the month {month}")
        back.check_step(step)
    }
    run_months(month + 1, 18)
    check_no_marker(event, "when the troops are back")
    check_equal(test_request_is_active(TROOPS_TAG), 0, "the request when the troops are back")
}

[export]
function run_test() {
    test_reload_city_session()
    let city = find_city()
    let ours = empire_get_ourcity_property_point("pos")
    check_invasion(ours)
    check_troops(ours, city)
}
