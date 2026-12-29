log_info("akhenaten: city.js started")

city {
    @health_rating { get: __city_health_rating }
    @rating_kingdom { get: __city_rating_kingdom }
    @num_forts { get: __formation_get_num_forts }
    @max_forts { get: __formation_get_max_forts }
    @num_enemy_formations { get: __enemy_army_total_enemy_formations }
    @current_overlay { get: __city_get_current_overlay, set: __city_set_current_overlay }

    figures {
        remove_figures: __city_remove_figures
    }

    coverage {
        __property_getter: __city_get_coverage_property
        @apothecary {}
    }

    resources {
        set_produce : __city_resource_set_produce
    }

    remove_animals : __city_remove_animals
    count_total_buildings : __city_count_total_buildings
    set_advisor_available : __city_set_advisor_available
    start_foreign_army_invasion : function(obj) { return __city_start_foreign_army_invasion(obj) }
    invasion_history_count : __city_invasion_history_count
    invasion_history_at : function(index) {
        return {
            seq: __city_invasion_history_seq(index)
            year: __city_invasion_history_year(index)
            month: __city_invasion_history_month(index)
            invasion_id: __city_invasion_history_invasion_id(index)
            size: __city_invasion_history_size(index)
            outcome: __city_invasion_history_outcome(index)
        }
    }
}

function city_resource_view(resource_id) {
    return {
        type: resource_id
        name: __city_resource_name(resource_id)
        @can_produce { get: function() { return __city_resource_can_produce(resource_id) } }
        @can_import { get: function() { return __city_resource_can_import(resource_id, true) } }
        @can_export { get: function() { return __city_resource_can_export(resource_id, true) } }
        @could_import { get: function() { return __city_resource_can_import(resource_id, false) } }
        @could_export { get: function() { return __city_resource_can_export(resource_id, false) } }
        @trading_amount { get: function() { return __city_resource_trading_amount(resource_id) } }
        @trade_status { get: function() { return __city_resource_trade_status(resource_id) } }
        @yards_stored { get: function() { return __city_yards_stored(resource_id) } }
        @city_stored { get: function() { return __city_resource_stored(resource_id) } }
        @count_active_industry { get: function() { return __city_count_industry_active(resource_id) } }
        @count_total_industry { get: function() { return __city_count_industry_total(resource_id) } }
        @mothballed { get: function() { return __city_resource_is_mothballed(resource_id) } }
        @is_stockpiled { get: function() { return __city_resource_is_stockpiled(resource_id) } }
        @ready_for_using { get: function() { return __city_resource_ready_for_using(resource_id) } }
        @price_buy { get: function() { return __trade_price_buy(resource_id) } }
        @price_sell { get: function() { return __trade_price_sell(resource_id) } }
        stack_proper_quantity: function(value) { return __city_resource_stack_proper_quantity(resource_id, value) }
    }
}

city.resources.grain = city_resource_view(RESOURCE_GRAIN)
city.resources.clay = city_resource_view(RESOURCE_CLAY)
city.resources.pottery = city_resource_view(RESOURCE_POTTERY)
city.resources.oil = city_resource_view(RESOURCE_OIL)
city.resources.henna = city_resource_view(RESOURCE_HENNA)

city.get_formation = function(formation_id) {
    if (!formation_id) {
        return null
    }
    return {
        id: formation_id
        __property_getter: function(property) { return __formation_get_property(this.id, property) }
        @in_use { }
        @batalion_id { }
        @figure_type { }
        @num_figures { }
        @morale { }
        @experience { }
        @total_damage { }
        @max_total_damage { }
        @cursed_by_seth { }
        @is_at_fort { }
        @in_distant_battle { }
        @empire_service { }
        @ship_figure_id { }
    }
}

city.get_house_model = function(level) {
    return {
        __property_getter: function(property) { return __house_model_property(this.level, property) }

        level: level
        @devolve_desirability { }
        @evolve_desirability { }
        @entertainment { }
        @water { }
        @food_types { }
        @food_consumption_percentage { }
        @pottery { }
        @linen { }
        @jewelry { }
        @beer { }
        @religion { }
        @education { }
        @health { }
        @dentist { }
        @courthouse { }
        @fancy_bazaar { }
    }
}

city.get_house = function(building_id) {
    return new House(building_id)
}

city.get_entertainment_building = function(building_id) {
    if (!__building_is_entertainment(building_id)) {
        return null
    }
    return new EntertainmentBuilding(building_id)
}

city.get_storage_yard = function(building_id) {
    return new StorageYard(building_id)
}

city.get_temple_complex = function(type) {
    var id = __city_temple_complex_id(type != null ? type : 0)
    return id > 0 ? new TempleComplex(id) : null
}

city.create_good_request = function(obj) {
    __city_create_good_request(obj)
    return {
        tag_id: obj.tag_id
        set_completed_action_tag: function(slave_tag) { __city_request_set_completed_action(this.tag_id, slave_tag) }
        set_refusal_action_tag: function(slave_tag) { __city_request_set_refusal_action(this.tag_id, slave_tag) }
        set_too_late_action_tag: function(slave_tag) { __city_request_set_too_late_action(this.tag_id, slave_tag) }
        set_defeat_action_tag: function(slave_tag) { __city_request_set_defeat_action(this.tag_id, slave_tag) }
        set_sender_faction: function(sender_faction) { __city_request_set_sender_faction(this.tag_id, sender_faction) }
        set_param: function(param, value) { __city_request_set_param(this.tag_id, param, value) }
        execute: function() { __city_request_execute(this.tag_id) }
    }
}

city.has_active_request = function(resource) {
    return __city_has_active_request(resource)
}

city.create_chain_event = function(obj) {
    __city_create_chain_event(obj)
    return {
        tag_id: obj.tag_id
        set_completed_action_tag: function(slave_tag) { __city_request_set_completed_action(this.tag_id, slave_tag) }
        set_refusal_action_tag: function(slave_tag) { __city_request_set_refusal_action(this.tag_id, slave_tag) }
        set_too_late_action_tag: function(slave_tag) { __city_request_set_too_late_action(this.tag_id, slave_tag) }
        set_defeat_action_tag: function(slave_tag) { __city_request_set_defeat_action(this.tag_id, slave_tag) }
        set_sender_faction: function(sender_faction) { __city_request_set_sender_faction(this.tag_id, sender_faction) }
        set_param: function(param, value) { __city_request_set_param(this.tag_id, param, value) }
        execute: function() { __city_request_execute(this.tag_id) }
    }
}

// OG invasion event: { tag_id, invader, amount, months_initial, route, empire_route, attack_target,
// year+month | delay, trigger }. Only a favour invasion (trigger EVENT_TRIGGER_BY_FAVOUR, sent at Kingdom rating 0)
// and the events chained from it run the OG warnings, attack and chains; any other one stays inert.
city.create_invasion = function(obj) {
    var event_id = __city_create_invasion(obj)
    return {
        tag_id: obj.tag_id
        event_id: event_id
        set_completed_action_tag: function(slave_tag) { __city_request_set_completed_action(this.tag_id, slave_tag) }
    }
}

city.create_pharaoh_gift = function(obj) {
    __city_create_pharaoh_gift(obj)
    return {
        tag_id: obj.tag_id
        set_sender_faction: function(sender_faction) { __city_request_set_sender_faction(this.tag_id, sender_faction) }
        set_param: function(param, value) { __city_request_set_param(this.tag_id, param, value) }
        execute: function() { __city_request_execute(this.tag_id) }
    }
}

city.get_figure = function(figure_id) {
    return new Figure(figure_id)
}

city.get_figure_trade = function(figure_id) {
    return new FigureTrade(figure_id)
}

city.get_transport_ship = function(figure_id) {
    return new FigureTransportShip(figure_id)
}

city.get_warship = function(figure_id) {
    return new FigureWarship(figure_id)
}

city.get_building_at = function(x, y) {
    return city.get_building(__building_at(x, y))
}

city.get_monument = function(building_id) {
    return new Monument(building_id)
}

city.get_figure_params_by_type = function(type) {
    return FigureParams.for_type(type)
}

city.get_building = function(building_id) {
    return new Building(building_id)
}

city.get_firehouse = function(building_id) {
    var b = city.get_building(building_id)
    if (!b.valid || b.type != BUILDING_FIREHOUSE) {
        return null
    }
    return b
}

crime {

}
