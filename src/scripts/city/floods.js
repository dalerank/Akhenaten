log_info("akhenaten: city floods started")

city.floods = __city_floods

function floods_ui_show_water_bar(state) {
    var s = (state !== undefined && state !== null) ? state : city.floods.state
    return s == FLOOD_STATE_FLOODING || s == FLOOD_STATE_INUNDATED || s == FLOOD_STATE_CONTRACTING
}
