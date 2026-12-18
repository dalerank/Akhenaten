log_info("akhenaten: reference m008 selima started")

reference_mission8 {
    seed: 1
    month_cap: 72
    blocked_days: 64
    ticks_per_day: 50
    city_stored: [RESOURCE_GAMEMEAT, RESOURCE_FISH, RESOURCE_CHICKPEAS]
    yards_stored: [RESOURCE_TIMBER, RESOURCE_REEDS, RESOURCE_PAPYRUS, RESOURCE_LUXURY_GOODS]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        reclear_ruins: 1
        import_pause_below: 200
        import_resume_above: 600
        keep_food_imports: 1
        defend_city: 1
        defend_min_morale: 30
        retarget_distance: 3
        army: {
            lead_months: 12
            strength: 150
            funds: 300
            radius: 12
            reach: 12
            days: 4
            retry_days: 16
            clearance: 3
            link: 30
            link_cost: 2
            weapons: 10
            forts: [BUILDING_FORT_ARCHERS, BUILDING_FORT_INFANTRY]
        }
        tax_min: 5
        tax_max: 8
        tax_raise_below: 600
        tax_lower_above: 2500
        care: {
            mood_low: 48
            mood_high: 55
            tax_floor: 5
            tax_step: 2
            wages_over: 4
            square_radius: 24
            square_funds: 1200
            festival_funds: 1000
            god_low: 35
            god_festival_months: 6
            god_coverage: 60
            temple_funds: 2500
            health_risk: 400
            health_radius: 8
            health_days: 4
            request_funds: 500
            request_margin: 2
            request_radius: 16
            request_shortage: 10
            retry_days: 32
        }
    }
    plan: [
        { month: 0, name: 'road_c_n', action: 'road', x: 34, y: 72, x2: 59, y2: 72 },
        { month: 0, name: 'road_c_w', action: 'road', x: 34, y: 73, x2: 34, y2: 79 },
        { month: 0, name: 'road_c_s', action: 'road', x: 35, y: 79, x2: 62, y2: 79 },
        { month: 0, name: 'road_c_e', action: 'road', x: 57, y: 73, x2: 57, y2: 78 },
        { month: 0, name: 'road_c_link', action: 'road', x: 62, y: 78, x2: 62, y2: 79 },
        { month: 0, name: 'lots_c_in_n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 35, y: 73, w: 9, h: 2 },
        { month: 0, name: 'lots_c_in_n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 46, y: 73, w: 10, h: 2 },
        { month: 0, name: 'water_c_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 44, y: 70 },
        { month: 0, name: 'water_c_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 54, y: 70 },
        { month: 0, name: 'lots_c_out_n', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 46, y: 70, w: 8, h: 2 },
        { month: 0, name: 'firehouse_c', action: 'build', type: BUILDING_FIREHOUSE, x: 45, y: 78 },
        { month: 0, name: 'architect_c', action: 'build', type: BUILDING_ARCHITECT_POST, x: 46, y: 78 },
        { month: 0, name: 'lots_c_in_s_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 35, y: 77, w: 10, h: 2 },
        { month: 0, name: 'salary', action: 'set_salary', value: 0 },
        { month: 0, name: 'wood_1', action: 'build', type: BUILDING_WOOD_CUTTERS, x: 61, y: 69 },
        { month: 0, name: 'wood_2', action: 'build', type: BUILDING_WOOD_CUTTERS, x: 61, y: 71 },
        { month: 0, name: 'wood_3', action: 'build', type: BUILDING_WOOD_CUTTERS, x: 63, y: 75 },
        { month: 0, name: 'yard_goods', action: 'build', type: BUILDING_STORAGE_YARD, x: 63, y: 78 },
        { month: 0, name: 'open_behdet', action: 'open_trade', city: 4 },
        { month: 0, name: 'export_timber', action: 'export', resource: RESOURCE_TIMBER, amount: 0 },

        { month: 1, name: 'bazaar_c_1', action: 'build', type: BUILDING_BAZAAR, x: 44, y: 73 },
        { month: 1, name: 'firehouse_e', action: 'build', type: BUILDING_FIREHOUSE, x: 61, y: 76 },
        { month: 1, name: 'architect_e', action: 'build', type: BUILDING_ARCHITECT_POST, x: 61, y: 75 },
        { month: 1, name: 'lots_c_in_s_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 47, y: 77, w: 10, h: 2 },
        { month: 1, name: 'road_hunt', action: 'road', x: 45, y: 80, x2: 45, y2: 91 },
        { month: 1, name: 'firehouse_hunt', action: 'build', type: BUILDING_FIREHOUSE, x: 44, y: 92 },
        { month: 1, name: 'hunt_1', action: 'build', type: BUILDING_HUNTING_LODGE, x: 46, y: 88 },
        { month: 1, name: 'granary_s', action: 'build', type: BUILDING_GRANARY, x: 41, y: 88 },
        { month: 1, name: 'wood_4', action: 'build', type: BUILDING_WOOD_CUTTERS, x: 65, y: 75 },
        { month: 1, name: 'village_palace', action: 'build', type: BUILDING_VILLAGE_PALACE, x: 46, y: 64 },
        { month: 1, name: 'tax', action: 'set_tax', value: 8 },

        { month: 2, min_funds: 400, name: 'hunt_2', action: 'build', type: BUILDING_HUNTING_LODGE, x: 46, y: 90 },
        { month: 2, min_funds: 600, name: 'open_abedju', action: 'open_trade', city: 1 },
        { month: 2, min_funds: 400, name: 'tax_collector_c', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 41, y: 70 },
        { month: 2, min_funds: 400, name: 'temple_seth_c', action: 'build', type: BUILDING_TEMPLE_SETH, x: 38, y: 69 },
        { month: 2, min_funds: 400, name: 'temple_ra_c', action: 'build', type: BUILDING_TEMPLE_RA, x: 35, y: 69 },
        { month: 2, min_funds: 300, name: 'shrine_seth_1', action: 'build', type: BUILDING_SHRINE_SETH, x: 33, y: 75 },
        { month: 2, min_funds: 300, name: 'wood_5', action: 'build', type: BUILDING_WOOD_CUTTERS, x: 67, y: 75 },
        { month: 2, min_funds: 300, name: 'police_c', action: 'build', type: BUILDING_POLICE_STATION, x: 58, y: 71 },
        { month: 2, min_funds: 300, name: 'firehouse_c_2', action: 'build', type: BUILDING_FIREHOUSE, x: 59, y: 71 },
        { month: 2, min_funds: 300, name: 'architect_c_2', action: 'build', type: BUILDING_ARCHITECT_POST, x: 58, y: 75 },

        { month: 3, min_funds: 600, name: 'lots_c_out_s_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 80, w: 11, h: 2 },
        { month: 3, min_funds: 400, name: 'juggler_school', action: 'build', type: BUILDING_JUGGLER_SCHOOL, x: 43, y: 86 },
        { month: 3, min_funds: 400, name: 'booth_c', action: 'build', type: BUILDING_BOOTH, x: 45, y: 79 },
        { month: 3, min_funds: 400, name: 'firehouse_s', action: 'build', type: BUILDING_FIREHOUSE, x: 44, y: 85 },
        { month: 3, min_funds: 400, name: 'architect_s', action: 'build', type: BUILDING_ARCHITECT_POST, x: 46, y: 87 },
        { month: 3, min_funds: 400, name: 'physician_c', action: 'build', type: BUILDING_PHYSICIAN, x: 32, y: 73 },
        { month: 3, min_funds: 300, name: 'bazaar_c_2', action: 'build', type: BUILDING_BAZAAR, x: 32, y: 76 },
        { month: 3, min_funds: 300, name: 'bazaar_c_3', action: 'build', type: BUILDING_BAZAAR, x: 58, y: 76 },
        { month: 3, min_funds: 300, name: 'gardens_c', action: 'decor', type: BUILDING_GARDENS, x: 35, y: 75, w: 21, h: 2 },

        { month: 5, min_funds: 800, name: 'papyrus_1', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 69, y: 75 },
        { month: 5, min_funds: 800, name: 'yard_reeds', action: 'build', type: BUILDING_STORAGE_YARD, x: 69, y: 78 },
        { month: 5, name: 'yard_reeds_orders', action: 'yard_only', yard: 'yard_reeds', resource: RESOURCE_REEDS },
        { month: 5, name: 'import_reeds', action: 'import', resource: RESOURCE_REEDS, amount: 600 },
        { month: 5, min_funds: 800, name: 'papyrus_2', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 71, y: 75 },
        { month: 5, name: 'export_papyrus', action: 'export', resource: RESOURCE_PAPYRUS, amount: 0 },
        { month: 5, min_funds: 800, name: 'yard_papyrus', action: 'build', type: BUILDING_STORAGE_YARD, x: 72, y: 78 },
        { month: 5, name: 'yard_papyrus_orders', action: 'yard_only', yard: 'yard_papyrus', resource: RESOURCE_PAPYRUS },
        { month: 5, name: 'yard_goods_orders', action: 'yard_only', yard: 'yard_goods', resource: RESOURCE_TIMBER },
        { month: 5, min_funds: 800, name: 'papyrus_3', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 73, y: 75 },
        { month: 5, min_funds: 800, name: 'papyrus_4', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 75, y: 75 },
        { month: 5, min_funds: 800, name: 'road_link', action: 'road', x: 34, y: 63, x2: 34, y2: 71 },
        { month: 5, min_funds: 800, name: 'yard_home', action: 'build', type: BUILDING_STORAGE_YARD, x: 31, y: 70 },
        { month: 5, name: 'yard_home_orders', action: 'yard_only', yard: 'yard_home', resource: RESOURCE_POTTERY },
        { month: 5, name: 'yard_home_luxury', action: 'yard_accept', yard: 'yard_home', resource: RESOURCE_LUXURY_GOODS },
        { month: 5, name: 'yard_home_beer', action: 'yard_accept', yard: 'yard_home', resource: RESOURCE_BEER },
        { month: 5, min_funds: 2200, name: 'open_timna', action: 'open_trade', city: 48 },

        { month: 7, min_funds: 1600, name: 'open_kerma', action: 'open_trade', city: 23 },
        { month: 7, name: 'import_luxury', action: 'import', resource: RESOURCE_LUXURY_GOODS, amount: 200 },
        { month: 8, min_funds: 1200, name: 'import_pottery', action: 'import', resource: RESOURCE_POTTERY, amount: 300 },
        { month: 8, min_funds: 900, name: 'dentist_c', action: 'build', type: BUILDING_DENTIST, x: 43, y: 71 },
        { month: 8, min_funds: 900, name: 'conservatory', action: 'build', type: BUILDING_CONSERVATORY, x: 42, y: 82 },
        { month: 8, min_funds: 900, name: 'road_band_c', action: 'road', x: 51, y: 80, x2: 51, y2: 81 },
        { month: 8, min_funds: 900, name: 'bandstand_c', action: 'build', type: BUILDING_BANDSTAND, x: 50, y: 79 },

        { month: 9, min_funds: 1500, name: 'road_b_s', action: 'road', x: 33, y: 62, x2: 15, y2: 62 },
        { month: 9, min_funds: 1500, name: 'road_b_s_e', action: 'road', x: 34, y: 62, x2: 37, y2: 62 },
        { month: 9, min_funds: 1500, name: 'road_b_n', action: 'road', x: 15, y: 55, x2: 34, y2: 55 },
        { month: 9, min_funds: 1500, name: 'road_b_w', action: 'road', x: 15, y: 56, x2: 15, y2: 61 },
        { month: 9, min_funds: 1200, name: 'water_b_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 36, y: 60 },
        { month: 9, min_funds: 1200, name: 'water_b_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 38, y: 63 },
        { month: 9, min_funds: 1200, name: 'granary_mid', action: 'build', type: BUILDING_GRANARY, x: 30, y: 66 },
        { month: 9, min_funds: 1200, name: 'bazaar_b_1', action: 'build', type: BUILDING_BAZAAR, x: 24, y: 60 },
        { month: 9, min_funds: 1200, name: 'lots_b_in_s_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 26, y: 60, w: 10, h: 2 },
        { month: 9, min_funds: 1200, name: 'firehouse_b_1', action: 'build', type: BUILDING_FIREHOUSE, x: 29, y: 59 },
        { month: 9, min_funds: 1200, name: 'lots_b_in_n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 26, y: 56, w: 10, h: 2 },
        { month: 9, min_funds: 1200, name: 'bazaar_b_2', action: 'build', type: BUILDING_BAZAAR, x: 24, y: 56 },
        { month: 9, min_funds: 1500, name: 'booth_b', action: 'build', type: BUILDING_BOOTH, x: 34, y: 62 },
        { month: 9, min_funds: 1500, name: 'gardens_b', action: 'decor', type: BUILDING_GARDENS, x: 30, y: 58, w: 6, h: 2 },
        { month: 10, min_funds: 1500, name: 'road_dance', action: 'road', x: 45, y: 80, x2: 45, y2: 81 },
        { month: 10, min_funds: 1800, name: 'dance_school', action: 'build', type: BUILDING_DANCE_SCHOOL, x: 46, y: 83 },
        { month: 10, min_funds: 1800, name: 'road_pav_c', action: 'road', x: 54, y: 80, x2: 54, y2: 82 },
        { month: 10, min_funds: 1800, name: 'pavilion_c', action: 'build', type: BUILDING_PAVILLION, x: 53, y: 79 },
        { month: 10, min_funds: 1500, name: 'lots_b_in_s_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 16, y: 60, w: 8, h: 2 },
        { month: 10, min_funds: 1500, name: 'lots_b_in_n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 16, y: 56, w: 8, h: 2 },
        { month: 10, min_funds: 1500, name: 'firehouse_b_3', action: 'build', type: BUILDING_FIREHOUSE, x: 14, y: 56 },
        { month: 10, min_funds: 1500, name: 'architect_b_2', action: 'build', type: BUILDING_ARCHITECT_POST, x: 14, y: 57 },
        { month: 10, min_funds: 1500, name: 'gardens_b_2', action: 'decor', type: BUILDING_GARDENS, x: 16, y: 58, w: 13, h: 2 },
        { month: 12, min_funds: 2000, name: 'road_band_b', action: 'road', x: 25, y: 63, x2: 25, y2: 64 },
        { month: 12, min_funds: 2000, name: 'bandstand_b', action: 'build', type: BUILDING_BANDSTAND, x: 24, y: 62 },
        { month: 12, min_funds: 2000, name: 'lots_b_out_s_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 27, y: 63, w: 7, h: 2 },
        { month: 12, min_funds: 2000, name: 'police_b', action: 'build', type: BUILDING_POLICE_STATION, x: 14, y: 59 },
        { month: 12, min_funds: 2000, name: 'lots_b_out_s_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 18, y: 63, w: 6, h: 2 },

        { month: 14, min_funds: 2500, name: 'yard_barley', action: 'build', type: BUILDING_STORAGE_YARD, x: 75, y: 78 },
        { month: 14, name: 'yard_barley_orders', action: 'yard_only', yard: 'yard_barley', resource: RESOURCE_BARLEY },
        { month: 14, name: 'import_barley', action: 'import', resource: RESOURCE_BARLEY, amount: 400 },
        { month: 14, min_funds: 2000, name: 'brewery_1', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 77, y: 75 },
        { month: 14, min_funds: 2000, name: 'yard_beer', action: 'build', type: BUILDING_STORAGE_YARD, x: 78, y: 78 },
        { month: 14, name: 'yard_beer_orders', action: 'yard_only', yard: 'yard_beer', resource: RESOURCE_BEER },
        { month: 14, name: 'export_beer', action: 'export', resource: RESOURCE_BEER, amount: 300 },
        { month: 14, min_funds: 2000, name: 'firehouse_ind', action: 'build', type: BUILDING_FIREHOUSE, x: 82, y: 78 },
        { month: 14, min_funds: 2000, name: 'architect_ind', action: 'build', type: BUILDING_ARCHITECT_POST, x: 83, y: 78 },

        { month: 9, min_funds: 900, name: 'road_hunt_s', action: 'road', x: 45, y: 92, x2: 45, y2: 93 },
        { month: 9, min_funds: 900, name: 'hunt_3', action: 'build', type: BUILDING_HUNTING_LODGE, x: 46, y: 92 },
        { month: 10, min_funds: 1200, name: 'water_b_3', action: 'build', type: BUILDING_WATER_SUPPLY, x: 36, y: 53 },
        { month: 10, min_funds: 800, name: 'block_b_n', action: 'build', type: BUILDING_ROADBLOCK, x: 35, y: 54 },
        { month: 10, min_funds: 800, name: 'block_b_nw', action: 'build', type: BUILDING_ROADBLOCK, x: 37, y: 55 },
        { month: 10, min_funds: 800, name: 'block_b_e', action: 'build', type: BUILDING_ROADBLOCK, x: 39, y: 62 },
        { month: 10, min_funds: 1200, name: 'temple_seth_b', action: 'build', type: BUILDING_TEMPLE_SETH, x: 32, y: 52 },
        { month: 10, min_funds: 1200, name: 'physician_b', action: 'build', type: BUILDING_PHYSICIAN, x: 30, y: 53 },
        { month: 10, min_funds: 1200, name: 'dentist_b', action: 'build', type: BUILDING_DENTIST, x: 29, y: 54 },
        { month: 10, min_funds: 1200, name: 'tax_collector_b', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 27, y: 53 },
        { month: 10, min_funds: 1200, name: 'firehouse_b_2', action: 'build', type: BUILDING_FIREHOUSE, x: 26, y: 54 },
        { month: 10, min_funds: 1200, name: 'architect_b_1', action: 'build', type: BUILDING_ARCHITECT_POST, x: 25, y: 54 },
        { month: 12, min_funds: 1200, name: 'lots_b_out_n', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 16, y: 53, w: 8, h: 2 },

        { month: 14, min_funds: 2500, name: 'courthouse_c', action: 'build', type: BUILDING_COURTHOUSE, x: 31, y: 78 },
        { month: 14, min_funds: 1800, name: 'statues_c_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 34, y: 82 },
        { month: 14, min_funds: 1800, name: 'statues_c_3', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 40, y: 82 },

        { month: 16, min_funds: 1800, name: 'road_d_n', action: 'road', x: 34, y: 48, x2: 15, y2: 48 },
        { month: 16, min_funds: 1800, name: 'road_d_w', action: 'road', x: 15, y: 49, x2: 15, y2: 54 },
        { month: 16, min_funds: 1500, name: 'water_d_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 36, y: 48 },
        { month: 16, min_funds: 1500, name: 'block_d_n', action: 'build', type: BUILDING_ROADBLOCK, x: 35, y: 47 },
        { month: 16, min_funds: 1500, name: 'bazaar_d_1', action: 'build', type: BUILDING_BAZAAR, x: 25, y: 49 },
        { month: 16, min_funds: 1500, name: 'lots_d_in_n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 27, y: 49, w: 8, h: 2 },
        { month: 16, min_funds: 1500, name: 'lots_d_in_n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 16, y: 49, w: 9, h: 2 },
        { month: 16, min_funds: 1500, name: 'gardens_d', action: 'decor', type: BUILDING_GARDENS, x: 16, y: 51, w: 15, h: 2 },
        { month: 16, min_funds: 1500, name: 'firehouse_d', action: 'build', type: BUILDING_FIREHOUSE, x: 14, y: 50 },
        { month: 16, min_funds: 1500, name: 'architect_d', action: 'build', type: BUILDING_ARCHITECT_POST, x: 14, y: 51 },
        { month: 16, min_funds: 2000, name: 'courthouse_b', action: 'build', type: BUILDING_COURTHOUSE, x: 21, y: 45 },
        { month: 16, min_funds: 2000, name: 'temple_ra_d', action: 'build', type: BUILDING_TEMPLE_RA, x: 24, y: 45 },
        { month: 16, min_funds: 1500, name: 'lots_d_out_n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 27, y: 46, w: 8, h: 2 },
        { month: 16, min_funds: 1500, name: 'lots_d_out_n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 13, y: 46, w: 8, h: 2 },

        { month: 26, min_funds: 2500, name: 'road_army', action: 'road', x: 34, y: 34, x2: 26, y2: 34 },
        { month: 26, min_funds: 2500, name: 'road_army_2', action: 'road', x: 26, y: 35, x2: 26, y2: 37 },
        { month: 26, min_funds: 2500, name: 'firehouse_army', action: 'build', type: BUILDING_FIREHOUSE, x: 34, y: 37 },
        { month: 26, min_funds: 2500, name: 'architect_army', action: 'build', type: BUILDING_ARCHITECT_POST, x: 34, y: 36 },
        { month: 26, min_funds: 2500, name: 'recruiter', action: 'build', type: BUILDING_RECRUITER, x: 32, y: 39 },
        { month: 26, min_funds: 2500, name: 'fort_archers_1', action: 'build', type: BUILDING_FORT_ARCHERS, x: 27, y: 31 },
        { month: 26, min_funds: 2500, name: 'fort_archers_2', action: 'build', type: BUILDING_FORT_ARCHERS, x: 27, y: 36 },

        { month: 10, min_funds: 900, name: 'yard_fish', action: 'build', type: BUILDING_STORAGE_YARD, x: 35, y: 64 },
        { month: 10, name: 'yard_fish_orders', action: 'yard_only', yard: 'yard_fish', resource: RESOURCE_FISH },
        { month: 10, name: 'import_fish', action: 'import', resource: RESOURCE_FISH, amount: 600 },
        { month: 11, min_funds: 900, name: 'temple_ra_w', action: 'build', type: BUILDING_TEMPLE_RA, x: 12, y: 60 },

        { month: 7, min_funds: 900, name: 'physician_c_2', action: 'build', type: BUILDING_PHYSICIAN, x: 58, y: 73 },
        { month: 11, min_funds: 1200, name: 'physician_b_2', action: 'build', type: BUILDING_PHYSICIAN, x: 16, y: 63 },
        { month: 11, min_funds: 1200, name: 'apothecary_b', action: 'build', type: BUILDING_APOTHECARY, x: 24, y: 54 },
        { month: 12, min_funds: 600, name: 'wages', action: 'set_wages', value: 34 },
    ]
}
