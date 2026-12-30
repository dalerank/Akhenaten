log_info("akhenaten: empire started")

empire {
    set_id : __empire_set_id
    set_expanded : __empire_set_expanded

    ourcity {
        __property_getter: function(property) { return __empire_get_ourcity_property(property) }
        @pos {}
    }
}

empire.get_city = function(city_id) {
    return new EmpireCity(city_id)
}
