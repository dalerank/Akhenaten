log_info("akhenaten: city ai governor started")

ai_governor_defaults {
  clear_ruins : true
  cover_fire : true
  cover_collapse : true
  build_housing : true
  target_population : 0
  min_funds : 300
  fire_risk : 300
  collapse_risk : 300
  cover_radius : 8
  place_radius : 6
  housing_room : 16
  lots_per_day : 4
  ruins_per_day : 8
  sites_per_day : 2
}

city_ai_governor {
    __property_getter: function(property) { return __ai_governor_get(property) }
    __property_setter: function(property, value) { __ai_governor_set(property, value) }

    @active {}
    @clear_ruins {}
    @cover_fire {}
    @cover_collapse {}
    @build_housing {}
    @target_population {}
    @min_funds {}
}
