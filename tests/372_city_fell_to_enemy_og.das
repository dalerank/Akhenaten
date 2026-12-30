require tests/events

// OG scenario_events.c:371-470: an Egyptian city that falls to the enemy becomes foreign and keeps its trade and its open
// route, with a message. A city of another type stays as it is, without a message. A route that opens or closes has a
// message too. The cities are those of Abu, mission 9.

let ABU = 9
let FELL = EventSubtype.city_fell_to_enemy

let MESSAGE = EventMessage(
    page = "message_template_city_fell_to_enemy",
    title = PhraseMessage.eg_city_falls_title,
    text = PhraseMessage.eg_city_falls_initial_announcement,
    reason = PhraseMessage.eg_city_falls_no_reason_a
)

let ROUTE_OPENED = EventMessage(
    title = PhraseMessage.route_opened_title,
    text = PhraseMessage.route_opened_initial_announcement,
    reason = PhraseMessage.route_opened_no_reason_a
)

let ROUTE_CLOSED = EventMessage(
    title = PhraseMessage.route_closed_title,
    text = PhraseMessage.route_closed_initial_announcement,
    reason = PhraseMessage.route_closed_no_reason_a
)

function check_trading_city() {
    let id = empire_city("Abedju")
    open_trade_route(id)
    check(trade_city(id).is_open, "the route to Abedju is open")
    check_city_change(CityChange(change = FELL, city = "Abedju", before = EmpireCity.egyptian_trading,
        after = EmpireCity.foreign_trading), MESSAGE)
    check(trade_city(id).is_open, "the route to Abedju is open after its fall")
}

[export]
function run_test() {
    game_load_mission(ABU, 1)
    check_trading_city()
    check_city_change(CityChange(change = FELL, city = "Nubt", before = EmpireCity.egyptian, after = EmpireCity.foreign),
        MESSAGE)
    check_no_city_change(FELL, "Byblos", EmpireCity.foreign)
    check_no_city_change(FELL, "Nubt", EmpireCity.foreign)

    check_city_change(CityChange(change = EventSubtype.new_trade_route, city = "Kyrene", before = EmpireCity.foreign,
        after = EmpireCity.foreign_trading), ROUTE_OPENED)
    check_city_change(CityChange(change = EventSubtype.lost_trade_route, city = "Kyrene",
        before = EmpireCity.foreign_trading, after = EmpireCity.foreign_trading), ROUTE_CLOSED)
}
