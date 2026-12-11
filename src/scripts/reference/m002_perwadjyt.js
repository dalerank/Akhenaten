log_info("akhenaten: reference m002 perwadjyt started")

reference_mission2 {
    seed: 1
    month_cap: 30
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_FIGS]
    yards_stored: [RESOURCE_POTTERY]
    plan: [
        { month: 0, name: 'road_workers', action: 'road', x: 40, y: 59, x2: 55, y2: 59 },
        { month: 0, name: 'road_farm_link', action: 'road', x: 69, y: 66, x2: 78, y2: 66 },
        { month: 0, name: 'road_farm_entry', action: 'road', x: 74, y: 65, x2: 74, y2: 60 },
        { month: 0, name: 'road_farm_row', action: 'road', x: 63, y: 60, x2: 77, y2: 60 },
        { month: 0, name: 'road_street', action: 'road', x: 42, y: 70, x2: 67, y2: 70 },
        { month: 0, name: 'road_street_east', action: 'road', x: 67, y: 70, x2: 68, y2: 70 },
        { month: 0, name: 'road_west_link', action: 'road', x: 43, y: 70, x2: 43, y2: 73 },
        { month: 0, name: 'road_back_street', action: 'road', x: 44, y: 73, x2: 58, y2: 73 },
        { month: 0, name: 'road_east_link', action: 'road', x: 58, y: 71, x2: 58, y2: 72 },
        { month: 0, name: 'road_industry', action: 'road', x: 31, y: 56, x2: 38, y2: 56 },
        { month: 0, name: 'farm_1', action: 'build', type: BUILDING_FIGS_FARM, x: 62, y: 57 },
        { month: 0, name: 'farm_2', action: 'build', type: BUILDING_FIGS_FARM, x: 65, y: 57 },
        { month: 0, name: 'farm_3', action: 'build', type: BUILDING_FIGS_FARM, x: 68, y: 57 },
        { month: 0, name: 'farm_4', action: 'build', type: BUILDING_FIGS_FARM, x: 71, y: 57 },
        { month: 0, name: 'farm_5', action: 'build', type: BUILDING_FIGS_FARM, x: 75, y: 57 },
        { month: 0, name: 'farm_6', action: 'build', type: BUILDING_FIGS_FARM, x: 71, y: 61 },
        { month: 0, name: 'farm_7', action: 'build', type: BUILDING_FIGS_FARM, x: 75, y: 61 },
        { month: 0, name: 'work_camp_1', action: 'build', type: BUILDING_WORK_CAMP, x: 75, y: 67 },
        { month: 0, name: 'work_camp_2', action: 'build', type: BUILDING_WORK_CAMP, x: 77, y: 67 },
        { month: 0, name: 'granary', action: 'build', type: BUILDING_GRANARY, x: 69, y: 67 },
        { month: 0, name: 'lots_farm_north', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 41, y: 57, w: 14, h: 2 },
        { month: 4, name: 'lots_farm_south', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 41, y: 60, w: 10, h: 2 },
        { month: 0, name: 'lots_farmhands', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 69, y: 71, w: 1, h: 14 },
        { month: 0, name: 'lots_target', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 44, y: 71, w: 14, h: 1 },
        { month: 0, name: 'lots_back', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 44, y: 74, w: 15, h: 1 },
        { month: 4, name: 'lots_back_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 44, y: 75, w: 15, h: 1 },
        { month: 4, name: 'lots_farmhands_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 70, y: 71, w: 1, h: 14 },
        { month: 0, name: 'temple_osiris', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 44, y: 67 },
        { month: 0, name: 'water_supply_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 47, y: 68 },
        { month: 0, name: 'village_palace', action: 'build', type: BUILDING_VILLAGE_PALACE, x: 49, y: 66 },
        { month: 0, name: 'bazaar', action: 'build', type: BUILDING_BAZAAR, x: 53, y: 68 },
        { month: 0, name: 'water_supply_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 55, y: 68 },
        { month: 0, name: 'juggler_school', action: 'build', type: BUILDING_JUGGLER_SCHOOL, x: 57, y: 68 },
        { month: 0, name: 'booth', action: 'build', type: BUILDING_BOOTH, x: 42, y: 70 },
        { month: 0, name: 'firehouse', action: 'build', type: BUILDING_FIREHOUSE, x: 59, y: 69 },
        { month: 0, name: 'architect', action: 'build', type: BUILDING_ARCHITECT_POST, x: 60, y: 69 },
        { month: 0, name: 'firehouse_farms', action: 'build', type: BUILDING_FIREHOUSE, x: 73, y: 67 },
        { month: 0, name: 'architect_farms', action: 'build', type: BUILDING_ARCHITECT_POST, x: 74, y: 67 },
        { month: 0, name: 'shrine_1', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 44, y: 72 },
        { month: 0, name: 'shrine_2', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 46, y: 72 },
        { month: 0, name: 'shrine_3', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 48, y: 72 },
        { month: 0, name: 'shrine_4', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 50, y: 72 },
        { month: 0, name: 'shrine_5', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 52, y: 72 },
        { month: 0, name: 'shrine_6', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 54, y: 72 },
        { month: 0, name: 'shrine_7', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 56, y: 72 },
        { month: 0, name: 'clay_pit_1', action: 'build', type: BUILDING_CLAY_PIT, x: 31, y: 57 },
        { month: 0, name: 'clay_pit_2', action: 'build', type: BUILDING_CLAY_PIT, x: 33, y: 54 },
        { month: 0, name: 'pottery_1', action: 'build', type: BUILDING_POTTERY_WORKSHOP, x: 35, y: 54 },
        { month: 0, name: 'pottery_2', action: 'build', type: BUILDING_POTTERY_WORKSHOP, x: 37, y: 54 },
        { month: 0, name: 'storage_yard_1', action: 'build', type: BUILDING_STORAGE_YARD, x: 33, y: 57 },
        { month: 0, name: 'storage_yard_2', action: 'build', type: BUILDING_STORAGE_YARD, x: 36, y: 57 },
    ]
}
