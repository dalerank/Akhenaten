log_info("akhenaten: reference m000 nubt started")

reference_mission0 {
    seed: 1
    month_cap: 60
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
        site: {
            housing_room: 30
            housing_radius: 8
            food_gap: 8
            food_reach: 12
            food_months: 2
            food_days: 32
            food_people: 150
            retry_days: 16
            food_sources: [BUILDING_HUNTING_LODGE]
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
