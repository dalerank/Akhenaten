log_info("akhenaten: city ai governor started")

city_ai_governor {
    __property_getter: function(property) { return __ai_governor_get(property) }
    __property_setter: function(property, value) { __ai_governor_set(property, value) }

    @active {}
    @clear_ruins {}
    @cover_fire {}
    @cover_collapse {}
    @build_housing {}
    @serve_water {}
    @serve_food {}
    @serve_religion {}
    @serve_health {}
    @serve_entertainment {}
    @collect_taxes {}
    @defend_city {}
    @hold_funds {}
    @manage_trade {}
    @open_routes {}
    @target_population {}
    @min_funds {}
    @target_funds {}
}
