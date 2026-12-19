log_info("akhenaten: reference m001 thinis started")

reference_mission1 {
    seed: 1
    month_cap: 30
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_GAMEMEAT]
    yards_stored: []
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        services_every: 2
        services_min_funds: 300
        services_cooldown: 16
        services_radius: 16
        services_patience: 48
        temple: BUILDING_TEMPLE_BAST
        site: {
            shrines: {
                coverage_next_to: 4
                coverage_falloff: -1
                coverage_range: 4
                covered_from: 3
            }
            housing_room: 80
            housing_radius: 8
            housing_population: 300
            food_gap: 8
            food_reach: 12
            food_months: 2
            food_days: 24
            food_people: 100
            retry_days: 16
            food_sources: [BUILDING_HUNTING_LODGE]
            road_reach: 40
            street_length: 6
        }
        income: {
            funds: 6000
            people: 100
            days: 16
            sources: [BUILDING_GOLD_MINE]
        }
        beauty: {
            radius: 14
            funds: 500
            houses: 4
            margin: 1
            types: [BUILDING_SHRINE_BAST]
        }
        storage: {
            days: 16
            room: 400
            granary_room: 400
            reach: 40
            funds: 100
        }
    }
    plan: []
}
