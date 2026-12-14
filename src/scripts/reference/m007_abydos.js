log_info("akhenaten: reference m007 abydos started")

reference_mission7 {
    seed: 1
    month_cap: 200
    blocked_days: 64
    ticks_per_day: 50
    city_stored: [RESOURCE_FISH, RESOURCE_CHICKPEAS, RESOURCE_FIGS, RESOURCE_GAMEMEAT]
    yards_stored: [RESOURCE_FISH, RESOURCE_FLAX, RESOURCE_LINEN, RESOURCE_BARLEY, RESOURCE_BEER, RESOURCE_REEDS, RESOURCE_PAPYRUS, RESOURCE_BRICKS]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        reclear_ruins: 1
        shortage_unemployment: 0
        shortage_days: 0
        import_pause_below: 100
        import_resume_above: 600
        keep_food_imports: 1
        services_every: 8
        services_min_funds: 600
        services_cooldown: 48
        services_radius: 16
        tax_min_houses: 6
        tax_min: 7
        tax_max: 0
        tax_raise_below: 0
        tax_lower_above: 2000
        temple: BUILDING_TEMPLE_OSIRIS
        zones: [
            { kind: 'residential', x: 18, y: 72, w: 37, h: 9 }
            { kind: 'residential', x: 27, y: 84, w: 28, h: 4 }
            { kind: 'residential', x: 60, y: 76, w: 16, h: 5 }
            { kind: 'residential', x: 78, y: 76, w: 24, h: 12 }
            { kind: 'residential', x: 44, y: 44, w: 24, h: 10 }
            { kind: 'services', x: 27, y: 81, w: 28, h: 3 }
            { kind: 'services', x: 65, y: 81, w: 11, h: 3 }
            { kind: 'services', x: 76, y: 80, w: 20, h: 3 }
            { kind: 'services', x: 56, y: 47, w: 12, h: 3 }
        ]
        defend_city: 1
        retarget_distance: 3
    }
    plan: [
        { month: 0, name: 'road_s1_a', action: 'road', x: 23, y: 75, x2: 40, y2: 75 },
        { month: 0, name: 'road_s1_b', action: 'road', x: 41, y: 75, x2: 54, y2: 75 },
        { month: 0, name: 'lots_s1s_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 23, y: 76, w: 5, h: 2 },
        { month: 0, name: 'water_s1s_a', action: 'build', type: BUILDING_WATER_SUPPLY, x: 28, y: 76 },
        { month: 0, name: 'lots_s1s_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 30, y: 76, w: 4, h: 2 },
        { month: 0, name: 'shrine_s1s', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 34, y: 76 },
        { month: 0, name: 'firehouse_s1s', action: 'build', type: BUILDING_FIREHOUSE, x: 34, y: 77 },
        { month: 0, name: 'lots_s1s_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 35, y: 76, w: 4, h: 2 },
        { month: 0, name: 'bazaar_s1', action: 'build', type: BUILDING_BAZAAR, x: 39, y: 76 },
        { month: 0, name: 'lots_s1s_d', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 41, y: 76, w: 4, h: 2 },
        { month: 0, name: 'water_s1s_b', action: 'build', type: BUILDING_WATER_SUPPLY, x: 45, y: 76 },
        { month: 0, name: 'architect_s1', action: 'build', type: BUILDING_ARCHITECT_POST, x: 47, y: 76 },
        { month: 0, name: 'lots_s1n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 23, y: 73, w: 4, h: 2 },
        { month: 0, name: 'water_s1n_a', action: 'build', type: BUILDING_WATER_SUPPLY, x: 27, y: 73 },
        { month: 0, name: 'shrine_s1n', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 29, y: 73 },
        { month: 0, name: 'lots_s1n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 30, y: 73, w: 5, h: 2 },
        { month: 0, name: 'road_s1_c', action: 'road', x: 54, y: 76, x2: 59, y2: 76 },
        { month: 0, name: 'road_s1_d', action: 'road', x: 59, y: 75, x2: 74, y2: 75 },
        { month: 0, name: 'road_farm_a', action: 'road', x: 60, y: 74, x2: 60, y2: 70 },
        { month: 0, name: 'farm_flax_1', action: 'build', type: BUILDING_FLAX_FARM, x: 57, y: 70 },
        { month: 0, name: 'farm_flax_2', action: 'build', type: BUILDING_FLAX_FARM, x: 61, y: 70 },
        { month: 0, name: 'road_farm_b', action: 'road', x: 67, y: 74, x2: 67, y2: 70 },
        { month: 0, name: 'farm_flax_3', action: 'build', type: BUILDING_FLAX_FARM, x: 64, y: 70 },
        { month: 0, name: 'farm_flax_4', action: 'build', type: BUILDING_FLAX_FARM, x: 68, y: 71 },
        { month: 0, name: 'work_camp_farm', action: 'build', type: BUILDING_WORK_CAMP, x: 56, y: 77 },
        { month: 0, name: 'water_farm', action: 'build', type: BUILDING_WATER_SUPPLY, x: 61, y: 76 },

        { month: 1, name: 'salary', action: 'set_salary', value: 0 },
        { month: 1, name: 'temple_s1', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 38, y: 72 },
        { month: 1, name: 'weaver_1', action: 'build', type: BUILDING_WEAVER_WORKSHOP, x: 63, y: 76 },
        { month: 1, name: 'yard_mid', action: 'build', type: BUILDING_STORAGE_YARD, x: 65, y: 76 },
        { month: 1, name: 'architect_mid', action: 'build', type: BUILDING_ARCHITECT_POST, x: 60, y: 76 },
        { month: 1, name: 'firehouse_mid', action: 'build', type: BUILDING_FIREHOUSE, x: 60, y: 77 },
        { month: 1, name: 'dock_w', action: 'build', type: BUILDING_DOCK, x: 46, y: 72 },
        { month: 1, name: 'open_behdet', action: 'open_trade', city: 4 },
        { month: 1, name: 'export_linen', action: 'export', resource: RESOURCE_LINEN, amount: 0 },
        { month: 1, name: 'yard_food', action: 'build', type: BUILDING_STORAGE_YARD, x: 68, y: 76 },
        { month: 1, name: 'yard_food_orders', action: 'yard_only', yard: 'yard_food', resource: RESOURCE_FISH },
        { month: 1, name: 'import_fish', action: 'import', resource: RESOURCE_FISH, amount: 400 },
        { month: 1, name: 'granary', action: 'build', type: BUILDING_GRANARY, x: 50, y: 76 },
        { month: 1, name: 'road_shipwright', action: 'road', x: 35, y: 73, x2: 35, y2: 74 },
        { month: 1, name: 'shipwright', action: 'build', type: BUILDING_SHIPWRIGHT, x: 35, y: 70 },
        { month: 1, name: 'road_wharf_1', action: 'road', x: 50, y: 74, x2: 51, y2: 74 },
        { month: 1, name: 'wharf_1', action: 'build', type: BUILDING_FISHING_WHARF, x: 50, y: 72 },

        { month: 2, name: 'road_x75', action: 'road', x: 75, y: 75, x2: 75, y2: 79 },
        { month: 2, name: 'road_r79_a', action: 'road', x: 76, y: 79, x2: 100, y2: 79 },
        { month: 2, name: 'road_r79_b', action: 'road', x: 101, y: 79, x2: 105, y2: 79 },
        { month: 2, name: 'road_reeds', action: 'road', x: 105, y: 80, x2: 105, y2: 88 },
        { month: 5, pop: 450, min_funds: 300, name: 'reed_1', action: 'build', type: BUILDING_REED_GATHERER, x: 106, y: 82 },
        { month: 5, pop: 450, min_funds: 300, name: 'reed_2', action: 'build', type: BUILDING_REED_GATHERER, x: 106, y: 84 },
        { month: 5, pop: 450, min_funds: 300, name: 'papyrus_1', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 103, y: 80 },
        { month: 5, pop: 450, min_funds: 300, name: 'papyrus_2', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 100, y: 80 },
        { month: 5, pop: 450, min_funds: 300, name: 'yard_east', action: 'build', type: BUILDING_STORAGE_YARD, x: 102, y: 82 },
        { month: 5, pop: 450, min_funds: 300, name: 'architect_east', action: 'build', type: BUILDING_ARCHITECT_POST, x: 104, y: 85 },
        { month: 5, pop: 450, min_funds: 300, name: 'firehouse_east', action: 'build', type: BUILDING_FIREHOUSE, x: 104, y: 86 },
        { month: 6, pop: 450, min_funds: 1000, name: 'open_timna', action: 'open_trade', city: 48 },
        { month: 2, name: 'export_papyrus', action: 'export', resource: RESOURCE_PAPYRUS, amount: 0 },

        { month: 3, name: 'village_palace', action: 'build', type: BUILDING_VILLAGE_PALACE, x: 18, y: 76 },
        { month: 3, name: 'tax_collector_s1', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 48, y: 76 },
        { month: 3, name: 'tax', action: 'set_tax', value: 8 },
        { month: 3, name: 'temple_mid', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 76, y: 76 },
        { month: 3, pop: 250, name: 'lots_mid_e', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 71, y: 76, w: 4, h: 2 },
        { month: 3, name: 'road_x55_a', action: 'road', x: 55, y: 77, x2: 55, y2: 79 },
        { month: 3, name: 'road_s2_mid', action: 'road', x: 55, y: 80, x2: 75, y2: 80 },
        { month: 3, name: 'weaver_2', action: 'build', type: BUILDING_WEAVER_WORKSHOP, x: 56, y: 81 },
        { month: 3, name: 'weaver_3', action: 'build', type: BUILDING_WEAVER_WORKSHOP, x: 58, y: 81 },
        { month: 6, pop: 450, min_funds: 600, name: 'reed_3', action: 'build', type: BUILDING_REED_GATHERER, x: 106, y: 86 },
        { month: 6, pop: 450, min_funds: 600, name: 'papyrus_3', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 96, y: 80 },

        { month: 4, pop: 350, name: 'lots_mid_s', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 60, y: 78, w: 5, h: 2 },
        { month: 4, pop: 350, name: 'lots_mid_s_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 65, y: 79, w: 6, h: 1 },
        { month: 4, pop: 350, name: 'lots_mid_s_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 71, y: 78, w: 4, h: 2 },
        { month: 4, name: 'road_x55_b', action: 'road', x: 55, y: 81, x2: 55, y2: 84 },
        { month: 4, name: 'weaver_4', action: 'build', type: BUILDING_WEAVER_WORKSHOP, x: 56, y: 83 },
        { month: 4, name: 'weaver_5', action: 'build', type: BUILDING_WEAVER_WORKSHOP, x: 58, y: 83 },

        { month: 5, pop: 450, min_funds: 600, name: 'lots_east_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 90, y: 77, w: 6, h: 2 },
        { month: 5, pop: 450, min_funds: 500, name: 'water_east_a', action: 'build', type: BUILDING_WATER_SUPPLY, x: 96, y: 77 },
        { month: 5, pop: 450, min_funds: 600, name: 'lots_east_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 80, y: 77, w: 6, h: 2 },

        { month: 5, min_funds: 300, name: 'road_wharf_e', action: 'road', x: 92, y: 74, x2: 99, y2: 74 },
        { month: 5, min_funds: 300, name: 'road_wharf_e_x99', action: 'road', x: 99, y: 75, x2: 99, y2: 78 },
        { month: 5, min_funds: 300, name: 'wharf_e_1', action: 'build', type: BUILDING_FISHING_WHARF, x: 92, y: 72 },
        { month: 5, min_funds: 300, name: 'wharf_e_2', action: 'build', type: BUILDING_FISHING_WHARF, x: 94, y: 72 },
        { month: 5, min_funds: 300, name: 'wharf_e_3', action: 'build', type: BUILDING_FISHING_WHARF, x: 96, y: 72 },

        { month: 12, min_funds: 700, name: 'road_ferry_s', action: 'road', x: 42, y: 74, x2: 45, y2: 74 },
        { month: 12, min_funds: 700, name: 'ferry_1', action: 'build', type: BUILDING_FERRY, x: 43, y: 72, x2: 43, y2: 57 },
        { month: 12, min_funds: 500, name: 'road_n_x43', action: 'road', x: 43, y: 56, x2: 43, y2: 50 },
        { month: 12, min_funds: 500, name: 'road_n_y50_a', action: 'road', x: 44, y: 50, x2: 60, y2: 50 },
        { month: 12, min_funds: 500, name: 'road_n_y50_b', action: 'road', x: 61, y: 50, x2: 68, y2: 50 },
        { month: 12, min_funds: 500, name: 'road_n_y49', action: 'road', x: 68, y: 49, x2: 76, y2: 49 },
        { month: 12, min_funds: 500, name: 'lots_n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 45, y: 48, w: 5, h: 2 },
        { month: 12, min_funds: 400, name: 'water_n_a', action: 'build', type: BUILDING_WATER_SUPPLY, x: 50, y: 48 },
        { month: 12, min_funds: 500, name: 'lots_n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 52, y: 48, w: 4, h: 2 },
        { month: 12, min_funds: 400, name: 'bazaar_n', action: 'build', type: BUILDING_BAZAAR, x: 56, y: 48 },
        { month: 12, min_funds: 500, name: 'lots_n_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 45, y: 51, w: 5, h: 2 },
        { month: 12, min_funds: 400, name: 'firehouse_n', action: 'build', type: BUILDING_FIREHOUSE, x: 50, y: 51 },
        { month: 12, min_funds: 400, name: 'architect_n', action: 'build', type: BUILDING_ARCHITECT_POST, x: 51, y: 51 },
        { month: 12, min_funds: 500, name: 'lots_n_d', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 52, y: 51, w: 4, h: 2 },
        { month: 12, min_funds: 400, name: 'water_n_b', action: 'build', type: BUILDING_WATER_SUPPLY, x: 56, y: 51 },
        { month: 13, min_funds: 500, name: 'temple_n', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 58, y: 47 },
        { month: 13, min_funds: 300, name: 'work_camp_n_1', action: 'build', type: BUILDING_WORK_CAMP, x: 68, y: 47 },
        { month: 13, min_funds: 300, name: 'work_camp_n_2', action: 'build', type: BUILDING_WORK_CAMP, x: 70, y: 47 },
        { month: 13, min_funds: 300, name: 'road_n_y49_fp', action: 'road', x: 77, y: 49, x2: 95, y2: 49 },
        { month: 13, min_funds: 300, name: 'farm_n_flax_1', action: 'build', type: BUILDING_FLAX_FARM, x: 80, y: 46 },
        { month: 13, min_funds: 300, name: 'farm_n_flax_2', action: 'build', type: BUILDING_FLAX_FARM, x: 83, y: 46 },
        { month: 13, min_funds: 300, name: 'farm_n_flax_3', action: 'build', type: BUILDING_FLAX_FARM, x: 86, y: 46 },
        { month: 13, min_funds: 300, name: 'farm_n_barley_1', action: 'build', type: BUILDING_BARLEY_FARM, x: 77, y: 50 },
        { month: 13, min_funds: 300, name: 'farm_n_barley_2', action: 'build', type: BUILDING_BARLEY_FARM, x: 80, y: 50 },
        { month: 13, min_funds: 500, name: 'yard_n', action: 'build', type: BUILDING_STORAGE_YARD, x: 58, y: 51 },
        { month: 13, min_funds: 500, name: 'weaver_n_1', action: 'build', type: BUILDING_WEAVER_WORKSHOP, x: 61, y: 51 },
        { month: 13, min_funds: 500, name: 'brewery_n_1', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 63, y: 51 },
        { month: 14, min_funds: 500, name: 'road_n_dock', action: 'road', x: 44, y: 55, x2: 49, y2: 55 },
        { month: 14, min_funds: 600, name: 'dock_n', action: 'build', type: BUILDING_DOCK, x: 47, y: 56 },
        { month: 14, name: 'export_beer', action: 'export', resource: RESOURCE_BEER, amount: 900 },

        { month: 15, min_funds: 600, name: 'farm_n_flax_4', action: 'build', type: BUILDING_FLAX_FARM, x: 89, y: 46 },
        { month: 15, min_funds: 600, name: 'farm_n_flax_5', action: 'build', type: BUILDING_FLAX_FARM, x: 92, y: 46 },
        { month: 15, min_funds: 600, name: 'farm_n_barley_3', action: 'build', type: BUILDING_BARLEY_FARM, x: 83, y: 50 },
        { month: 15, min_funds: 600, name: 'farm_n_barley_4', action: 'build', type: BUILDING_BARLEY_FARM, x: 86, y: 50 },
        { month: 15, min_funds: 600, name: 'work_camp_n_3', action: 'build', type: BUILDING_WORK_CAMP, x: 72, y: 47 },
        { month: 15, min_funds: 600, name: 'weaver_n_2', action: 'build', type: BUILDING_WEAVER_WORKSHOP, x: 65, y: 51 },
        { month: 15, min_funds: 600, name: 'brewery_n_2', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 67, y: 51 },
        { month: 10, min_funds: 800, name: 'open_mennefer', action: 'open_trade', city: 29 },

        { month: 1, name: 'road_s2_a', action: 'road', x: 23, y: 80, x2: 54, y2: 80 },
        { month: 6, pop: 400, min_funds: 300, name: 'lots_s2n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 23, y: 78, w: 5, h: 2 },
        { month: 6, pop: 400, min_funds: 300, name: 'water_s2n_a', action: 'build', type: BUILDING_WATER_SUPPLY, x: 28, y: 78 },
        { month: 6, pop: 400, min_funds: 300, name: 'lots_s2n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 30, y: 78, w: 4, h: 2 },
        { month: 6, pop: 400, min_funds: 300, name: 'lots_s2n_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 78, w: 5, h: 2 },
        { month: 6, pop: 400, min_funds: 300, name: 'bazaar_s2', action: 'build', type: BUILDING_BAZAAR, x: 39, y: 78 },
        { month: 6, pop: 400, min_funds: 300, name: 'lots_s2n_d', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 41, y: 78, w: 4, h: 2 },
        { month: 6, pop: 400, min_funds: 300, name: 'water_s2n_b', action: 'build', type: BUILDING_WATER_SUPPLY, x: 45, y: 78 },
        { month: 6, pop: 400, min_funds: 300, name: 'lots_s2n_e', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 47, y: 78, w: 3, h: 2 },


        { month: 14, min_funds: 1000, name: 'open_nubt', action: 'open_trade', city: 33 },
        { month: 14, min_funds: 800, name: 'road_x62', action: 'road', x: 62, y: 81, x2: 62, y2: 90 },
        { month: 14, min_funds: 800, name: 'road_mon_a', action: 'road', x: 54, y: 91, x2: 68, y2: 91 },
        { month: 14, min_funds: 800, name: 'road_mon_b', action: 'road', x: 69, y: 91, x2: 86, y2: 91 },
        { month: 14, min_funds: 700, name: 'lots_x62_w', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 60, y: 81, w: 2, h: 7 },
        { month: 14, min_funds: 700, name: 'lots_x62_e', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 63, y: 81, w: 2, h: 7 },
        { month: 14, min_funds: 600, name: 'water_x62', action: 'build', type: BUILDING_WATER_SUPPLY, x: 63, y: 88 },
        { month: 15, min_funds: 800, name: 'yard_clay', action: 'build', type: BUILDING_STORAGE_YARD, x: 80, y: 92 },
        { month: 15, name: 'yard_clay_orders', action: 'yard_only', yard: 'yard_clay', resource: RESOURCE_CLAY },
        { month: 15, min_funds: 800, name: 'yard_straw', action: 'build', type: BUILDING_STORAGE_YARD, x: 83, y: 92 },
        { month: 15, name: 'yard_straw_orders', action: 'yard_only', yard: 'yard_straw', resource: RESOURCE_STRAW },
        { month: 15, name: 'import_straw', action: 'import', resource: RESOURCE_STRAW, amount: 800 },
        { month: 15, name: 'import_clay', action: 'import', resource: RESOURCE_CLAY, amount: 800 },
        { month: 15, min_funds: 800, name: 'bricks_1', action: 'build', type: BUILDING_BRICKS_WORKSHOP, x: 73, y: 89 },
        { month: 15, min_funds: 800, name: 'bricks_2', action: 'build', type: BUILDING_BRICKS_WORKSHOP, x: 75, y: 89 },
        { month: 15, min_funds: 800, name: 'yard_bricks', action: 'build', type: BUILDING_STORAGE_YARD, x: 70, y: 88 },
        { month: 15, name: 'yard_bricks_orders', action: 'yard_only', yard: 'yard_bricks', resource: RESOURCE_BRICKS },
        { month: 15, min_funds: 600, name: 'architect_mon', action: 'build', type: BUILDING_ARCHITECT_POST, x: 77, y: 90 },
        { month: 15, min_funds: 600, name: 'firehouse_mon', action: 'build', type: BUILDING_FIREHOUSE, x: 78, y: 90 },
        { month: 16, min_funds: 900, name: 'small_mastaba_a', action: 'build', type: BUILDING_SMALL_MASTABA, x: 55, y: 92 },
        { month: 16, min_funds: 800, name: 'bricklayers_guild', action: 'build', type: BUILDING_BRICKLAYERS_GUILD, x: 79, y: 89 },
        { month: 16, min_funds: 700, name: 'work_camp_mon_1', action: 'build', type: BUILDING_WORK_CAMP, x: 72, y: 92 },
        { month: 16, min_funds: 800, name: 'bricks_3', action: 'build', type: BUILDING_BRICKS_WORKSHOP, x: 81, y: 89 },
        { month: 16, min_funds: 800, name: 'bricks_4', action: 'build', type: BUILDING_BRICKS_WORKSHOP, x: 83, y: 89 },

        { month: 24, name: 'import_beer', action: 'import', resource: RESOURCE_BEER, amount: 900 },
        { month: 26, name: 'dispatch_beer', action: 'dispatch', resource: RESOURCE_BEER },
        { month: 30, min_funds: 1200, name: 'medium_mastaba', action: 'build', type: BUILDING_MEDIUM_MASTABA, x: 60, y: 92 },
        { month: 40, min_funds: 1200, name: 'small_mastaba_b', action: 'build', type: BUILDING_SMALL_MASTABA, x: 67, y: 92 },
    ]
}
