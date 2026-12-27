log_info("akhenaten: empire started")

empire {
    @marker_count { get: __empire_markers_count }
    @selected_marker_kind { get: __empire_markers_selected_kind }

    set_id : __empire_set_id
    set_expanded : __empire_set_expanded

    ourcity {
        __property_getter: function(property) { return __empire_get_ourcity_property(property) }
        @pos {}
    }
}

empire.get_marker = function(index) {
    return {
        event_id: __empire_marker_get_property(index, "event_id")
        kind: __empire_marker_get_property(index, "kind")
        by_sea: __empire_marker_get_property(index, "by_sea")
        pos: __empire_marker_get_property(index, "pos")
    }
}

empire.get_city = function(city_id) {
    return new EmpireCity(city_id)
}
