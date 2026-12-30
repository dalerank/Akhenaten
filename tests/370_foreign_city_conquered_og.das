require tests/events

// OG scenario_events.c:371-470: a foreign city that Egypt conquers becomes Egyptian and keeps its trade, with a message. A
// city of another type stays as it is, without a message. The cities are those of Abu, mission 9.

let ABU = 9
let CONQUERED = EventSubtype.foreign_city_conquered

let MESSAGE = EventMessage(
    page = "message_template_foreign_city_conquered",
    title = PhraseMessage.foreign_city_conquered_title,
    text = PhraseMessage.foreign_city_conquered_initial_announcement,
    reason = PhraseMessage.foreign_city_conquered_no_reason_a
)

let ROUTE_OPENED = EventMessage(
    title = PhraseMessage.route_opened_title,
    text = PhraseMessage.route_opened_initial_announcement,
    reason = PhraseMessage.route_opened_no_reason_a
)

[export]
function run_test() {
    game_load_mission(ABU, 1)
    check_city_change(CityChange(change = CONQUERED, city = "Selima Oasis", before = EmpireCity.foreign,
        after = EmpireCity.egyptian), MESSAGE)
    check_city_change(CityChange(change = EventSubtype.new_trade_route, city = "Kyrene", before = EmpireCity.foreign,
        after = EmpireCity.foreign_trading), ROUTE_OPENED)
    check_city_change(CityChange(change = CONQUERED, city = "Kyrene", before = EmpireCity.foreign_trading,
        after = EmpireCity.egyptian_trading), MESSAGE)
    check_no_city_change(CONQUERED, "Behdet", EmpireCity.egyptian_trading)
    check_no_city_change(CONQUERED, "Selima Oasis", EmpireCity.egyptian)
}
