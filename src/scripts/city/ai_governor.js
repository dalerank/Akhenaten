log_info("akhenaten: city ai governor started")

ai_governor_defaults {
  clear_ruins : true
  cover_fire : true
  cover_collapse : true
  build_housing : true
  serve_water : true
  serve_food : true
  serve_religion : true
  serve_health : true
  serve_entertainment : true
  collect_taxes : true
  defend_city : true
  hold_funds : true
  manage_trade : true
  open_routes : true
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
  needs_per_day : 2
  tax_radius : 10
  food_months : 2
  farm_radius : 12
  farm_days : 90
  max_unemployment : 15
  labor_shortage : 10
  retry_days : 30
  retarget_distance : 4
  target_funds : 1000
  funds_margin : 1000
  max_tax_rate : 12
  wage_cut : 2
  finance_days : 30
  trade_days : 7
  trade_changes : 2
  export_keep : 400
  route_margin : 500
  route_days : 180

  care {
    mood_low : 55
    mood_high : 65
    tax_floor : 5
    tax_step : 3
    wages_over : 4
    square_radius : 20
    square_funds : 900
    festival_funds : 400
    god_low : 40
    god_festival_months : 6
    god_coverage : 60
    temple_funds : 1000
    health_risk : 400
    health_radius : 8
    health_days : 4
    malaria_months : 12
    malaria_months_near : 4
    malaria_people : 60
    malaria_reach : 5
    malaria_grace_days : 64
    malaria_healers : 2
    request_funds : 500
    request_margin : 2
    request_radius : 16
    request_shortage : 10
    retry_days : 60
  }

  needs [
    { need: "well",               job: "serve_water",         urgent: true,  any_serves: true,  radius: 2, supplier: BUILDING_NONE,           buildings: [BUILDING_WELL, BUILDING_WATER_SUPPLY] }
    { need: "fountain",           job: "serve_water",         urgent: true,  any_serves: true,  radius: 6, supplier: BUILDING_NONE,           buildings: [BUILDING_WATER_SUPPLY] }
    { need: "food",               job: "serve_food",          urgent: true,  any_serves: true,  radius: 8, supplier: BUILDING_GRANARY,        buildings: [BUILDING_BAZAAR] }
    { need: "entertainment",      job: "serve_entertainment", urgent: false, any_serves: true,  radius: 8, supplier: BUILDING_JUGGLER_SCHOOL, buildings: [BUILDING_BOOTH] }
    { need: "more_entertainment", job: "serve_entertainment", urgent: false, any_serves: true,  radius: 8, supplier: BUILDING_JUGGLER_SCHOOL, buildings: [BUILDING_BOOTH] }
    { need: "religion",           job: "serve_religion",      urgent: false, any_serves: true,  radius: 8, supplier: BUILDING_NONE,           buildings: [BUILDING_TEMPLE_OSIRIS, BUILDING_TEMPLE_RA, BUILDING_TEMPLE_PTAH, BUILDING_TEMPLE_SETH, BUILDING_TEMPLE_BAST] }
    { need: "second_religion",    job: "serve_religion",      urgent: false, any_serves: false, radius: 8, supplier: BUILDING_NONE,           buildings: [BUILDING_TEMPLE_OSIRIS, BUILDING_TEMPLE_RA, BUILDING_TEMPLE_PTAH, BUILDING_TEMPLE_SETH, BUILDING_TEMPLE_BAST] }
    { need: "third_religion",     job: "serve_religion",      urgent: false, any_serves: false, radius: 8, supplier: BUILDING_NONE,           buildings: [BUILDING_TEMPLE_OSIRIS, BUILDING_TEMPLE_RA, BUILDING_TEMPLE_PTAH, BUILDING_TEMPLE_SETH, BUILDING_TEMPLE_BAST] }
    { need: "dentist",            job: "serve_health",        urgent: false, any_serves: true,  radius: 8, supplier: BUILDING_NONE,           buildings: [BUILDING_DENTIST] }
    { need: "health",             job: "serve_health",        urgent: false, any_serves: true,  radius: 8, supplier: BUILDING_NONE,           buildings: [BUILDING_PHYSICIAN, BUILDING_MORTUARY] }
    { need: "more_health",        job: "serve_health",        urgent: false, any_serves: false, radius: 8, supplier: BUILDING_NONE,           buildings: [BUILDING_PHYSICIAN, BUILDING_MORTUARY] }
  ]

  food_farms : [BUILDING_GRAIN_FARM, BUILDING_CHICKPEAS_FARM, BUILDING_LETTUCE_FARM, BUILDING_POMEGRANATES_FARM, BUILDING_FIGS_FARM]
}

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
