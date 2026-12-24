log_info("akhenaten: dock_prototype.js loaded")

/* Constructor, prototype chain, trade-order methods, toString: native (js_register_dock). */

Dock.property.num_ships = { }
Dock.property.trade_ship = { }

Dock.prototype.has_trade_ship = function() { return this.trade_ship > 0 }
Dock.prototype.trade_ship_moored = function() {
    if (!this.trade_ship) {
        return false
    }
    var ship = city.get_figure(this.trade_ship)
    return ship.valid && ship.action_state == ACTION_112_TRADE_SHIP_MOORED
}

city.get_dock = function(building_id) {
    if (!__building_is_dock(building_id)) {
        return null
    }
    return new Dock(building_id)
}

[es=event_player_dock_accept_all]
function building_dock_on_player_accept_all(ev) {
    var dock = city.get_dock(ev.bid)
    if (dock) {
        dock.accept_all_goods()
    }
}

[es=event_player_dock_accept_none]
function building_dock_on_player_accept_none(ev) {
    var dock = city.get_dock(ev.bid)
    if (dock) {
        dock.unaccept_all_goods()
    }
}

[es=event_player_dock_toggle_good]
function building_dock_on_player_toggle_good(ev) {
    var dock = city.get_dock(ev.bid)
    if (dock) {
        dock.toggle_good_accepted(ev.resource)
    }
}
