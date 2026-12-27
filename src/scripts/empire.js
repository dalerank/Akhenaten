log_info("akhenaten: empire started")

empire {
    @luxury_goods_traded_sum { get: __empire_luxury_goods_traded_sum }
    @has_distant_battle { get: __empire_has_distant_battle }
    @id { get: __empire_get_id }
    @is_expanded { get: __empire_is_expanded }
    @marker_count { get: __empire_markers_count }
    @selected_marker_kind { get: __empire_markers_selected_kind }

    set_id : __empire_set_id
    set_expanded : __empire_set_expanded
    expand : __empire_expand
    update_markers : __empire_markers_update

    active_battle {
        __property_getter: function(property) { return __game_get_active_battle_property(property) }
        @egyptian_months_to_travel_back { }
        @egyptian_months_to_travel_forth { }
        @egyptian_months_traveled { }
        @enemy_months_traveled { }
        @kingdome_army_is_traveling_forth { }
        @months_until_battle { }
        @city { }

        @path_length { get: function() { return __distant_battle_army_path_length() } }
        path_point : __distant_battle_army_path_point
    }

    ourcity {
        __property_getter: function(property) { return __empire_get_ourcity_property(property) }
        @id {}
        @pos {}
        @type {}
    }

    dispatched_army {
        __property_getter: function(property) { return __empire_get_dispatched_army_property(property) }
        @state {}
        @pos {}
    }

    @route_debug_points { get: __empire_map_shows_route_points, set: __empire_map_show_route_points }

    object_slots : 200
    trader_slots : 100

    trade_route_num_points : __empire_trade_route_num_points
    trade_route_point : __empire_trade_route_point
}

empire.get_object = function(object_id) {
    return new EmpireObject(object_id)
}

empire.get_marker = function(index) {
    return {
        event_id: __empire_marker_get_property(index, "event_id")
        kind: __empire_marker_get_property(index, "kind")
        by_sea: __empire_marker_get_property(index, "by_sea")
        pos: __empire_marker_get_property(index, "pos")
    }
}

empire.get_trader = function(index) {
    return new EmpireTrader(index)
}

empire.get_city = function(city_id) {
    return new EmpireCity(city_id)
}
