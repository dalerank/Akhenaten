module trade_routes

require engine_natives
require game/script_events

[on_event]
function on_open_trade_route(ev : event_player_open_trade_route) {
    open_trade_route(ev.city)
    emit(event_finance_request(kind = FinanceRequestType.construction, deben = trade_city(ev.city).cost_to_open))
}
