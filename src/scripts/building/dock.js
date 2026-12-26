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
