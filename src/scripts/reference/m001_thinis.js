log_info("akhenaten: reference m001 thinis started")

reference_mission1 {
    seed: 1
    month_cap: 15
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_GAMEMEAT]
    yards_stored: []
    plan: [
        { month: 0, name: 'road_street', action: 'road', x: 37, y: 56, x2: 54, y2: 56 },
        { month: 0, name: 'road_west_link', action: 'road', x: 38, y: 55, x2: 38, y2: 59 },
        { month: 0, name: 'road_east_link', action: 'road', x: 52, y: 57, x2: 52, y2: 59 },
        { month: 0, name: 'road_mines_south', action: 'road', x: 25, y: 61, x2: 25, y2: 70 },
        { month: 0, name: 'road_mines_east', action: 'road', x: 26, y: 70, x2: 31, y2: 72 },
        { month: 0, name: 'road_hunt', action: 'road', x: 64, y: 61, x2: 64, y2: 74 },
        { month: 0, name: 'lots_target', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 39, y: 57, w: 12, h: 1 },
        { month: 0, name: 'lots_workers', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 26, y: 61, w: 14, h: 2 },
        { month: 0, name: 'lots_hunters', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 65, y: 62, w: 2, h: 8 },
        { month: 0, name: 'granary', action: 'build', type: BUILDING_GRANARY, x: 56, y: 61 },
        { month: 0, name: 'bazaar', action: 'build', type: BUILDING_BAZAAR, x: 50, y: 54 },
        { month: 0, name: 'hunting_lodge_1', action: 'build', type: BUILDING_HUNTING_LODGE, x: 65, y: 73 },
        { month: 0, name: 'hunting_lodge_2', action: 'build', type: BUILDING_HUNTING_LODGE, x: 62, y: 73 },
        { month: 0, name: 'hunting_lodge_3', action: 'build', type: BUILDING_HUNTING_LODGE, x: 62, y: 71 },
        { month: 0, name: 'architect_hunt', action: 'build', type: BUILDING_ARCHITECT_POST, x: 63, y: 70 },
        { month: 0, name: 'firehouse_hunt', action: 'build', type: BUILDING_FIREHOUSE, x: 63, y: 69 },
        { month: 0, name: 'water_supply_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 47, y: 54 },
        { month: 0, name: 'water_supply_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 53, y: 54 },
        { month: 0, name: 'village_palace', action: 'build', type: BUILDING_VILLAGE_PALACE, x: 39, y: 52 },
        { month: 0, name: 'gold_mine_1', action: 'build', type: BUILDING_GOLD_MINE, x: 24, y: 71 },
        { month: 0, name: 'gold_mine_2', action: 'build', type: BUILDING_GOLD_MINE, x: 32, y: 73 },
        { month: 0, name: 'firehouse', action: 'build', type: BUILDING_FIREHOUSE, x: 36, y: 59 },
        { month: 0, name: 'architect', action: 'build', type: BUILDING_ARCHITECT_POST, x: 37, y: 59 },
        { month: 0, name: 'temple_bast', action: 'build', type: BUILDING_TEMPLE_BAST, x: 44, y: 53 },
        { month: 0, name: 'shrine_1', action: 'build', type: BUILDING_SHRINE_BAST, x: 40, y: 59 },
        { month: 0, name: 'shrine_2', action: 'build', type: BUILDING_SHRINE_BAST, x: 42, y: 59 },
        { month: 0, name: 'shrine_3', action: 'build', type: BUILDING_SHRINE_BAST, x: 44, y: 59 },
        { month: 0, name: 'shrine_4', action: 'build', type: BUILDING_SHRINE_BAST, x: 46, y: 59 },
        { month: 0, name: 'shrine_5', action: 'build', type: BUILDING_SHRINE_BAST, x: 48, y: 59 },
        { month: 0, name: 'shrine_6', action: 'build', type: BUILDING_SHRINE_BAST, x: 50, y: 59 },
        { month: 0, name: 'juggler_school', action: 'build', type: BUILDING_JUGGLER_SCHOOL, x: 53, y: 57 },
        { month: 0, name: 'booth', action: 'build', type: BUILDING_BOOTH, x: 37, y: 55 },
    ]
}
