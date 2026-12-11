log_info("akhenaten: reference m003 nekhen started")

reference_mission3 {
    seed: 1
    month_cap: 36
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_GRAIN, RESOURCE_BARLEY]
    yards_stored: [RESOURCE_BEER, RESOURCE_POTTERY]
    plan: [
        { month: 0, name: 'road_farm_entry', action: 'road', x: 57, y: 48, x2: 57, y2: 42 },
        { month: 0, name: 'road_farm_row', action: 'road', x: 56, y: 42, x2: 42, y2: 42 },
        { month: 0, name: 'road_street', action: 'road', x: 32, y: 53, x2: 50, y2: 53 },
        { month: 0, name: 'road_east_link', action: 'road', x: 51, y: 50, x2: 51, y2: 68 },
        { month: 0, name: 'road_west_link', action: 'road', x: 33, y: 54, x2: 33, y2: 68 },
        { month: 0, name: 'farm_grain_1', action: 'build', type: BUILDING_GRAIN_FARM, x: 40, y: 39 },
        { month: 0, name: 'farm_grain_2', action: 'build', type: BUILDING_GRAIN_FARM, x: 43, y: 39 },
        { month: 0, name: 'farm_barley_1', action: 'build', type: BUILDING_BARLEY_FARM, x: 46, y: 39 },
        { month: 0, name: 'farm_barley_2', action: 'build', type: BUILDING_BARLEY_FARM, x: 49, y: 39 },
        { month: 0, name: 'farm_barley_3', action: 'build', type: BUILDING_BARLEY_FARM, x: 52, y: 39 },
        { month: 0, name: 'farm_grain_3', action: 'build', type: BUILDING_GRAIN_FARM, x: 48, y: 43 },
        { month: 0, name: 'farm_grain_4', action: 'build', type: BUILDING_GRAIN_FARM, x: 51, y: 43 },
        { month: 0, name: 'firehouse_farms', action: 'build', type: BUILDING_FIREHOUSE, x: 56, y: 45 },
        { month: 0, name: 'architect_farms', action: 'build', type: BUILDING_ARCHITECT_POST, x: 56, y: 46 },
        { month: 0, name: 'work_camp_2', action: 'build', type: BUILDING_WORK_CAMP, x: 55, y: 47 },
        { month: 0, name: 'work_camp_1', action: 'build', type: BUILDING_WORK_CAMP, x: 72, y: 47 },
        { month: 0, name: 'granary', action: 'build', type: BUILDING_GRANARY, x: 60, y: 45 },
        { month: 0, name: 'architect_industry', action: 'build', type: BUILDING_ARCHITECT_POST, x: 58, y: 48 },
        { month: 0, name: 'firehouse_industry', action: 'build', type: BUILDING_FIREHOUSE, x: 59, y: 48 },
        { month: 0, name: 'water_supply_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 36, y: 51 },
        { month: 0, name: 'lots_north_west', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 37, y: 47, w: 5, h: 2 },
        { month: 0, name: 'lots_north_east', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 43, y: 48, w: 12, h: 1 },
        { month: 0, name: 'lots_target', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 54, w: 17, h: 2 },

        { month: 1, pop: 120, name: 'water_supply_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 46, y: 51 },
        { month: 1, pop: 120, name: 'road_back_street', action: 'road', x: 34, y: 59, x2: 52, y2: 59 },
        { month: 1, pop: 120, name: 'shrine_osiris_1', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 42, y: 60 },
        { month: 1, pop: 120, name: 'shrine_bast_1', action: 'build', type: BUILDING_SHRINE_BAST, x: 43, y: 60 },
        { month: 1, pop: 120, name: 'booth', action: 'build', type: BUILDING_BOOTH, x: 32, y: 53 },
        { month: 1, pop: 120, name: 'juggler_school', action: 'build', type: BUILDING_JUGGLER_SCHOOL, x: 40, y: 60 },

        { month: 2, pop: 250, name: 'storage_yard_1', action: 'build', type: BUILDING_STORAGE_YARD, x: 66, y: 46 },
        { month: 2, pop: 250, name: 'brewery_1', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 58, y: 46 },
        { month: 2, pop: 250, name: 'road_south_street', action: 'road', x: 34, y: 65, x2: 50, y2: 65 },
        { month: 2, pop: 250, name: 'lots_south_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 63, w: 17, h: 2 },
        { month: 2, pop: 250, name: 'police', action: 'build', type: BUILDING_POLICE_STATION, x: 44, y: 60 },
        { month: 2, pop: 250, name: 'firehouse', action: 'build', type: BUILDING_FIREHOUSE, x: 45, y: 60 },
        { month: 2, pop: 250, name: 'architect', action: 'build', type: BUILDING_ARCHITECT_POST, x: 46, y: 60 },

        { month: 4, pop: 400, name: 'brewery_2', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 74, y: 47 },
        { month: 4, pop: 400, name: 'storage_yard_2', action: 'build', type: BUILDING_STORAGE_YARD, x: 69, y: 46 },
        { month: 4, pop: 400, name: 'clay_pit', action: 'build', type: BUILDING_CLAY_PIT, x: 58, y: 44 },
        { month: 4, pop: 400, name: 'pottery', action: 'build', type: BUILDING_POTTERY_WORKSHOP, x: 64, y: 47 },
        { month: 4, pop: 400, name: 'bazaar_1', action: 'build', type: BUILDING_BAZAAR, x: 34, y: 51 },

        { month: 6, pop: 500, name: 'temple_ra', action: 'build', type: BUILDING_TEMPLE_RA, x: 34, y: 60 },
        { month: 6, pop: 500, name: 'shrine_osiris_2', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 47, y: 60 },
        { month: 6, pop: 500, name: 'shrine_bast_2', action: 'build', type: BUILDING_SHRINE_BAST, x: 48, y: 60 },
        { month: 6, pop: 500, name: 'bazaar_2', action: 'build', type: BUILDING_BAZAAR, x: 48, y: 51 },

        { month: 8, pop: 500, name: 'conservatory', action: 'build', type: BUILDING_CONSERVATORY, x: 37, y: 60 },
        { month: 8, pop: 500, name: 'bandstand', action: 'build', type: BUILDING_BANDSTAND, x: 50, y: 57 },
        { month: 10, pop: 500, name: 'village_palace', action: 'build', type: BUILDING_VILLAGE_PALACE, x: 33, y: 45 },

        { month: 10, unemployment: 20, name: 'brewery_3', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 64, y: 50 },
        { month: 10, unemployment: 20, name: 'brewery_4', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 66, y: 50 },
        { month: 10, unemployment: 20, name: 'granary_2', action: 'build', type: BUILDING_GRANARY, x: 68, y: 50 },
        { month: 10, unemployment: 20, name: 'storage_yard_3', action: 'build', type: BUILDING_STORAGE_YARD, x: 72, y: 50 },
        { month: 14, unemployment: 20, name: 'tax_collector_2', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 30, y: 47 },
        { month: 14, unemployment: 20, name: 'work_camp_3', action: 'build', type: BUILDING_WORK_CAMP, x: 73, y: 53 },
        { month: 14, unemployment: 20, name: 'brewery_5', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 73, y: 55 },
        { month: 14, unemployment: 20, name: 'bazaar_3', action: 'build', type: BUILDING_BAZAAR, x: 52, y: 61 },
        { month: 14, unemployment: 20, name: 'apothecary', action: 'build', type: BUILDING_APOTHECARY, x: 52, y: 63 },

        { month: 0, name: 'tax_collector', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 49, y: 60 },
        { month: 0, name: 'physician', action: 'build', type: BUILDING_PHYSICIAN, x: 41, y: 51, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'road_far_south_street', action: 'road', x: 34, y: 68, x2: 50, y2: 68, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'lots_south_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 66, w: 17, h: 2, after: BUILDING_TAX_COLLECTOR },
        { month: 0, pop: 750, name: 'lots_south_3', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 69, w: 17, h: 2, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'statue_1', action: 'build', type: BUILDING_LARGE_STATUE, x: 34, y: 56, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'statue_2', action: 'build', type: BUILDING_LARGE_STATUE, x: 37, y: 56, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'statue_3', action: 'build', type: BUILDING_LARGE_STATUE, x: 40, y: 56, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'statue_4', action: 'build', type: BUILDING_LARGE_STATUE, x: 43, y: 56, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'statue_5', action: 'build', type: BUILDING_LARGE_STATUE, x: 46, y: 56, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'statue_north_1', action: 'build', type: BUILDING_LARGE_STATUE, x: 38, y: 50, after: BUILDING_TAX_COLLECTOR },
        { month: 0, name: 'statue_north_2', action: 'build', type: BUILDING_LARGE_STATUE, x: 43, y: 50, after: BUILDING_TAX_COLLECTOR },
    ]
}
