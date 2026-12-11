log_info("akhenaten: reference m000 nubt started")

reference_mission0 {
    seed: 1
    month_cap: 60
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_GAMEMEAT]
    yards_stored: []
    plan: [
        { month: 0, name: 'lots_west', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 40, y: 41, w: 2, h: 10 },
        { month: 0, name: 'lots_east_north', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 43, y: 41, w: 2, h: 3 },
        { month: 0, name: 'lots_east_mid', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 43, y: 46, w: 2, h: 3 },
        { month: 0, name: 'lots_north_row', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 27, y: 39, w: 7, h: 1 },
        { month: 0, name: 'firehouse', action: 'build', type: BUILDING_FIREHOUSE, x: 43, y: 53 },
        { month: 0, name: 'architect_north', action: 'build', type: BUILDING_ARCHITECT_POST, x: 39, y: 41 },
        { month: 0, name: 'architect_south', action: 'build', type: BUILDING_ARCHITECT_POST, x: 41, y: 59 },
        { month: 0, name: 'granary', action: 'build', type: BUILDING_GRANARY, x: 38, y: 55 },
        { month: 0, name: 'hunting_lodge_1', action: 'build', type: BUILDING_HUNTING_LODGE, x: 43, y: 55 },
        { month: 0, name: 'hunting_lodge_2', action: 'build', type: BUILDING_HUNTING_LODGE, x: 43, y: 57 },
        { month: 0, name: 'bazaar', action: 'build', type: BUILDING_BAZAAR, x: 43, y: 51 },
        { month: 0, name: 'water_supply_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 43, y: 44 },
        { month: 0, name: 'water_supply_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 43, y: 49 },
    ]
}
