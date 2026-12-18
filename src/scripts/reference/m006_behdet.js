log_info("akhenaten: reference m006 behdet started")

reference_mission6 {
    seed: 1
    month_cap: 170
    blocked_days: 64
    ticks_per_day: 50
    city_stored: [RESOURCE_CHICKPEAS, RESOURCE_FIGS, RESOURCE_FISH]
    yards_stored: [RESOURCE_BRICKS, RESOURCE_POTTERY, RESOURCE_BEER, RESOURCE_CLAY]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        reclear_ruins: 1
        shortage_unemployment: 0
        shortage_days: 32
        import_pause_below: 300
        import_resume_above: 800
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
        trade_priority: 1
        starving_houses: 60
        trade_hold_months: 3
        care: {
            mood_low: 48
            mood_high: 55
            tax_floor: 7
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
        { month: 0, name: 'road_s2', action: 'road', x: 55, y: 50, x2: 30, y2: 50 },
        { month: 0, name: 'lots_s2_n_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 48, w: 5, h: 2 },
        { month: 0, name: 'water_w1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 39, y: 48 },
        { month: 0, name: 'lots_s2_n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 41, y: 48, w: 4, h: 2 },
        { month: 0, name: 'lots_s2_s_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 36, y: 51, w: 4, h: 2 },
        { month: 0, name: 'lots_s2_s_b_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 42, y: 51, w: 2, h: 2 },
        { month: 0, name: 'lots_s2_s_b_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 46, y: 51, w: 2, h: 2 },
        { month: 0, name: 'lots_s2_s_b_statue_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 44, y: 51 },
        { month: 0, name: 'water_w2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 48, y: 51 },
        { month: 0, name: 'shrine_osiris_1', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 40, y: 52 },
        { month: 0, name: 'shrine_ra_1', action: 'build', type: BUILDING_SHRINE_RA, x: 41, y: 52 },
        { month: 0, name: 'road_farm_a', action: 'road', x: 36, y: 35, x2: 36, y2: 27 },
        { month: 0, name: 'road_farm_a_row', action: 'road', x: 37, y: 27, x2: 43, y2: 27 },
        { month: 0, name: 'farm_chickpeas_1', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 34, y: 24 },
        { month: 0, name: 'farm_chickpeas_2', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 37, y: 24 },
        { month: 0, name: 'work_camp_1', action: 'build', type: BUILDING_WORK_CAMP, x: 37, y: 32 },
        { month: 0, name: 'lots_farm', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 26, y: 32, w: 8, h: 2 },
        { month: 0, name: 'architect_w', action: 'build', type: BUILDING_ARCHITECT_POST, x: 41, y: 51 },

        { month: 1, name: 'firehouse_w', action: 'build', type: BUILDING_FIREHOUSE, x: 40, y: 51 },
        { month: 1, name: 'granary', action: 'build', type: BUILDING_GRANARY, x: 24, y: 35 },
        { month: 1, name: 'bazaar_1', action: 'build', type: BUILDING_BAZAAR, x: 45, y: 48 },
        { month: 1, name: 'salary', action: 'set_salary', value: 0 },
        { month: 1, name: 'farm_chickpeas_b1', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 41, y: 28 },
        { month: 1, name: 'road_farm_b', action: 'road', x: 40, y: 37, x2: 46, y2: 37 },
        { month: 1, name: 'road_farm_b_up', action: 'road', x: 46, y: 36, x2: 46, y2: 31 },
        { month: 1, name: 'road_farm_b_row', action: 'road', x: 47, y: 34, x2: 49, y2: 34 },
        { month: 1, name: 'farm_chickpeas_3', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 44, y: 28 },
        { month: 1, name: 'farm_chickpeas_4', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 47, y: 30 },
        { month: 1, name: 'farm_chickpeas_b2', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 50, y: 33 },
        { month: 1, name: 'work_camp_2', action: 'build', type: BUILDING_WORK_CAMP, x: 34, y: 32 },
        { month: 1, name: 'architect_farms', action: 'build', type: BUILDING_ARCHITECT_POST, x: 37, y: 35 },
        { month: 1, name: 'firehouse_farms', action: 'build', type: BUILDING_FIREHOUSE, x: 37, y: 34 },
        { month: 1, name: 'architect_granary', action: 'build', type: BUILDING_ARCHITECT_POST, x: 28, y: 35 },
        { month: 1, pop: 100, name: 'lots_s2_n_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 47, y: 48, w: 3, h: 2 },

        { month: 2, name: 'road_gold', action: 'road', x: 78, y: 83, x2: 49, y2: 83 },
        { month: 2, name: 'village_palace', action: 'build', type: BUILDING_VILLAGE_PALACE, x: 70, y: 79 },
        { month: 2, name: 'tax', action: 'set_tax', value: 7 },
        { month: 2, name: 'gold_mine_a', action: 'build', type: BUILDING_GOLD_MINE, x: 54, y: 84 },
        { month: 2, name: 'gold_mine_b', action: 'build', type: BUILDING_GOLD_MINE, x: 56, y: 84 },
        { month: 2, name: 'road_gold_x53', action: 'road', x: 53, y: 84, x2: 53, y2: 88 },
        { month: 2, name: 'gold_mine_c', action: 'build', type: BUILDING_GOLD_MINE, x: 51, y: 86 },
        { month: 2, name: 'lots_gold', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 58, y: 81, w: 10, h: 2 },
        { month: 2, name: 'lots_gold_e', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 68, y: 84, w: 8, h: 2 },
        { month: 2, name: 'water_gold_e', action: 'build', type: BUILDING_WATER_SUPPLY, x: 76, y: 84 },
        { month: 2, name: 'firehouse_gold', action: 'build', type: BUILDING_FIREHOUSE, x: 63, y: 84 },
        { month: 2, name: 'architect_gold', action: 'build', type: BUILDING_ARCHITECT_POST, x: 64, y: 84 },
        { month: 2, name: 'road_s3', action: 'road', x: 59, y: 55, x2: 24, y2: 55 },
        { month: 2, name: 'tax_collector_1', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 53, y: 53 },
        { month: 2, pop: 150, name: 'road_conn', action: 'road', x: 51, y: 51, x2: 51, y2: 54 },
        { month: 2, pop: 150, name: 'lots_s2_s_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 53, y: 51, w: 3, h: 2 },
        { month: 2, pop: 150, name: 'lots_s3_n_a_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 35, y: 53, w: 2, h: 2 },
        { month: 2, pop: 150, name: 'lots_s3_n_a_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 39, y: 53, w: 3, h: 2 },
        { month: 2, pop: 150, name: 'lots_s3_n_a_statue_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 37, y: 53 },
        { month: 2, pop: 150, name: 'shrine_osiris_2', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 49, y: 53 },

        { month: 3, min_funds: 400, name: 'road_gold_r88', action: 'road', x: 54, y: 88, x2: 56, y2: 88 },
        { month: 3, min_funds: 400, name: 'road_gold_x56', action: 'road', x: 56, y: 89, x2: 56, y2: 96 },
        { month: 3, min_funds: 400, name: 'gold_mine_d', action: 'build', type: BUILDING_GOLD_MINE, x: 54, y: 89 },
        { month: 3, min_funds: 400, name: 'gold_mine_e', action: 'build', type: BUILDING_GOLD_MINE, x: 57, y: 89 },
        { month: 3, min_funds: 400, name: 'road_gold_x62', action: 'road', x: 62, y: 84, x2: 62, y2: 93 },
        { month: 3, min_funds: 400, name: 'gold_mine_f', action: 'build', type: BUILDING_GOLD_MINE, x: 60, y: 86 },
        { month: 3, min_funds: 400, name: 'gold_mine_g', action: 'build', type: BUILDING_GOLD_MINE, x: 60, y: 91 },
        { month: 3, min_funds: 400, name: 'gold_mine_h', action: 'build', type: BUILDING_GOLD_MINE, x: 63, y: 92 },
        { month: 3, min_funds: 400, name: 'architect_gold_2', action: 'build', type: BUILDING_ARCHITECT_POST, x: 63, y: 86 },
        { month: 3, pop: 250, min_funds: 400, name: 'road_s1', action: 'road', x: 47, y: 45, x2: 30, y2: 45 },
        { month: 3, pop: 250, min_funds: 600, name: 'lots_s1_n_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 43, w: 4, h: 2 },
        { month: 3, pop: 250, min_funds: 600, name: 'lots_s1_n_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 40, y: 43, w: 5, h: 2 },
        { month: 3, pop: 250, min_funds: 600, name: 'lots_s1_n_statue_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 38, y: 43 },
        { month: 3, pop: 250, min_funds: 400, name: 'lots_s1_s_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 34, y: 46, w: 5, h: 2 },
        { month: 3, pop: 250, min_funds: 300, name: 'water_w3', action: 'build', type: BUILDING_WATER_SUPPLY, x: 39, y: 46 },
        { month: 3, pop: 250, min_funds: 500, name: 'lots_s1_s_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 41, y: 46, w: 7, h: 2 },
        { month: 3, pop: 250, min_funds: 300, name: 'shrine_ra_2', action: 'build', type: BUILDING_SHRINE_RA, x: 33, y: 46 },
        { month: 3, pop: 250, min_funds: 300, name: 'tax_collector_2', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 32, y: 48 },
        { month: 3, pop: 250, min_funds: 300, name: 'architect_s1', action: 'build', type: BUILDING_ARCHITECT_POST, x: 32, y: 46 },

        { month: 4, min_funds: 700, name: 'road_e1', action: 'road', x: 49, y: 44, x2: 65, y2: 44 },
        { month: 4, min_funds: 700, name: 'clay_pit_1', action: 'build', type: BUILDING_CLAY_PIT, x: 54, y: 42 },
        { month: 4, min_funds: 700, name: 'yard_goods', action: 'build', type: BUILDING_STORAGE_YARD, x: 52, y: 45 },
        { month: 4, min_funds: 700, name: 'pottery_1', action: 'build', type: BUILDING_POTTERY_WORKSHOP, x: 58, y: 45 },
        { month: 4, min_funds: 600, name: 'firehouse_e', action: 'build', type: BUILDING_FIREHOUSE, x: 57, y: 45 },
        { month: 4, min_funds: 600, name: 'architect_e', action: 'build', type: BUILDING_ARCHITECT_POST, x: 57, y: 46 },
        { month: 4, min_funds: 700, name: 'clay_pit_2', action: 'build', type: BUILDING_CLAY_PIT, x: 56, y: 42 },
        { month: 4, min_funds: 700, name: 'pottery_2', action: 'build', type: BUILDING_POTTERY_WORKSHOP, x: 60, y: 45 },
        { month: 4, pop: 400, min_funds: 800, name: 'lots_s3_n_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 44, y: 53, w: 5, h: 2 },
        { month: 4, pop: 400, min_funds: 600, name: 'water_w4', action: 'build', type: BUILDING_WATER_SUPPLY, x: 42, y: 53 },
        { month: 4, pop: 400, min_funds: 600, name: 'bazaar_2', action: 'build', type: BUILDING_BAZAAR, x: 37, y: 56 },
        { month: 4, pop: 400, min_funds: 800, name: 'lots_s3_s_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 39, y: 56, w: 3, h: 2 },
        { month: 4, pop: 400, min_funds: 800, name: 'lots_s3_s_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 44, y: 56, w: 3, h: 2 },
        { month: 4, pop: 400, min_funds: 800, name: 'lots_s3_s_statue_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 42, y: 56 },
        { month: 4, pop: 400, min_funds: 600, name: 'architect_s3', action: 'build', type: BUILDING_ARCHITECT_POST, x: 36, y: 56 },

        { month: 5, min_funds: 800, name: 'road_gold_t58', action: 'road', x: 58, y: 84, x2: 58, y2: 84 },
        { month: 5, min_funds: 800, name: 'gold_mine_i', action: 'build', type: BUILDING_GOLD_MINE, x: 58, y: 85 },
        { month: 5, min_funds: 800, name: 'gold_mine_j', action: 'build', type: BUILDING_GOLD_MINE, x: 57, y: 92 },
        { month: 5, min_funds: 800, name: 'gold_mine_k', action: 'build', type: BUILDING_GOLD_MINE, x: 57, y: 94 },
        { month: 5, min_funds: 800, name: 'gold_mine_l', action: 'build', type: BUILDING_GOLD_MINE, x: 54, y: 94 },
        { month: 5, min_funds: 800, name: 'gold_mine_m', action: 'build', type: BUILDING_GOLD_MINE, x: 57, y: 96 },
        { month: 5, min_funds: 800, name: 'road_gold_west', action: 'road', x: 48, y: 83, x2: 44, y2: 83 },
        { month: 5, min_funds: 900, name: 'lots_gold_west', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 44, y: 84, w: 5, h: 2 },
        { month: 5, min_funds: 900, name: 'wharf_1', action: 'build', type: BUILDING_FISHING_WHARF, x: 66, y: 43 },
        { month: 5, min_funds: 800, name: 'road_e2', action: 'road', x: 52, y: 48, x2: 69, y2: 48 },
        { month: 5, min_funds: 900, name: 'wharf_2', action: 'build', type: BUILDING_FISHING_WHARF, x: 70, y: 48 },
        { month: 5, min_funds: 800, name: 'road_e2_down', action: 'road', x: 69, y: 49, x2: 69, y2: 51 },
        { month: 5, min_funds: 900, name: 'wharf_3', action: 'build', type: BUILDING_FISHING_WHARF, x: 70, y: 50 },
        { month: 5, min_funds: 900, name: 'road_wharf_5', action: 'road', x: 53, y: 43, x2: 53, y2: 40 },
        { month: 5, min_funds: 900, name: 'road_wharf_5b', action: 'road', x: 54, y: 40, x2: 55, y2: 40 },
        { month: 5, min_funds: 900, name: 'wharf_5', action: 'build', type: BUILDING_FISHING_WHARF, x: 56, y: 39 },
        { month: 5, min_funds: 900, name: 'shipyard', action: 'build', type: BUILDING_SHIPWRIGHT, x: 58, y: 41 },
        { month: 5, min_funds: 700, name: 'firehouse_wharf', action: 'build', type: BUILDING_FIREHOUSE, x: 64, y: 45 },
        { month: 5, min_funds: 700, name: 'architect_wharf', action: 'build', type: BUILDING_ARCHITECT_POST, x: 65, y: 45 },
        { month: 5, min_funds: 900, name: 'temple_osiris', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 30, y: 51 },
        { month: 6, min_funds: 900, name: 'dock', action: 'build', type: BUILDING_DOCK, x: 61, y: 41 },
        { month: 6, min_funds: 800, name: 'open_mennefer', action: 'open_trade', city: 29 },
        { month: 6, name: 'import_chickpeas', action: 'import', resource: RESOURCE_CHICKPEAS, amount: 2500 },
        { month: 6, min_funds: 1000, name: 'road_e3', action: 'road', x: 61, y: 54, x2: 71, y2: 54 },
        { month: 6, min_funds: 1000, name: 'dock_2', action: 'build', type: BUILDING_DOCK, x: 72, y: 52 },
        { month: 6, min_funds: 1000, name: 'garden_s1n', action: 'decor', type: BUILDING_GARDENS, x: 34, y: 42, w: 10, h: 1 },

        { month: 7, min_funds: 900, name: 'booth', action: 'build', type: BUILDING_BOOTH, x: 50, y: 50 },
        { month: 7, min_funds: 900, name: 'juggler_school', action: 'build', type: BUILDING_JUGGLER_SCHOOL, x: 47, y: 56 },
        { month: 7, min_funds: 900, name: 'temple_ra', action: 'build', type: BUILDING_TEMPLE_RA, x: 31, y: 42 },
        { month: 7, min_funds: 900, name: 'physician', action: 'build', type: BUILDING_PHYSICIAN, x: 30, y: 48 },
        { month: 7, min_funds: 900, name: 'apothecary', action: 'build', type: BUILDING_APOTHECARY, x: 31, y: 46 },
        { month: 7, min_funds: 900, name: 'road_s6', action: 'road', x: 58, y: 75, x2: 74, y2: 75 },
        { month: 7, min_funds: 900, name: 'lots_s6_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 58, y: 76, w: 5, h: 2 },
        { month: 7, min_funds: 900, name: 'lots_s6_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 65, y: 76, w: 4, h: 2 },
        { month: 7, min_funds: 900, name: 'water_s6', action: 'build', type: BUILDING_WATER_SUPPLY, x: 69, y: 76 },
        { month: 7, min_funds: 900, name: 'lots_s6_c', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 71, y: 76, w: 3, h: 2 },
        { month: 7, min_funds: 900, name: 'shrine_osiris_s6', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 58, y: 74 },
        { month: 7, min_funds: 900, name: 'shrine_ra_s6', action: 'build', type: BUILDING_SHRINE_RA, x: 59, y: 74 },
        { month: 7, min_funds: 900, name: 'bazaar_s6', action: 'build', type: BUILDING_BAZAAR, x: 64, y: 73 },
        { month: 7, min_funds: 900, name: 'temple_ra_gold', action: 'build', type: BUILDING_TEMPLE_RA, x: 55, y: 80 },
        { month: 7, min_funds: 900, name: 'temple_osiris_farm', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 30, y: 35 },
        { month: 8, min_funds: 900, name: 'bandstand', action: 'build', type: BUILDING_BANDSTAND, x: 50, y: 53 },
        { month: 8, min_funds: 900, name: 'conservatory', action: 'build', type: BUILDING_CONSERVATORY, x: 49, y: 56 },

        { month: 8, min_funds: 1100, name: 'open_perwadjyt', action: 'open_trade', city: 35 },
        { month: 8, min_funds: 900, name: 'yard_bricks', action: 'build', type: BUILDING_STORAGE_YARD, x: 25, y: 56 },
        { month: 8, name: 'yard_bricks_orders', action: 'yard_only', yard: 'yard_bricks', resource: RESOURCE_BRICKS },
        { month: 9, min_funds: 900, name: 'yard_bricks_dock', action: 'build', type: BUILDING_STORAGE_YARD, x: 50, y: 41 },
        { month: 9, name: 'yard_bricks_dock_orders', action: 'yard_only', yard: 'yard_bricks_dock', resource: RESOURCE_BRICKS },
        { month: 8, min_funds: 600, name: 'firehouse_m', action: 'build', type: BUILDING_FIREHOUSE, x: 30, y: 54 },
        { month: 8, min_funds: 600, name: 'architect_m2', action: 'build', type: BUILDING_ARCHITECT_POST, x: 31, y: 54 },
        { month: 8, name: 'import_bricks', action: 'import', resource: RESOURCE_BRICKS, amount: 4000 },
        { month: 9, min_funds: 900, name: 'yard_figs', action: 'build', type: BUILDING_STORAGE_YARD, x: 65, y: 51 },
        { month: 9, name: 'yard_figs_orders', action: 'yard_only', yard: 'yard_figs', resource: RESOURCE_FIGS },
        { month: 9, name: 'import_figs', action: 'import', resource: RESOURCE_FIGS, amount: 2500 },
        { month: 8, min_funds: 700, name: 'medium_mastaba', action: 'build', type: BUILDING_MEDIUM_MASTABA, x: 24, y: 40 },
        { month: 8, min_funds: 900, name: 'bricklayers_guild', action: 'build', type: BUILDING_BRICKLAYERS_GUILD, x: 28, y: 56 },
        { month: 8, min_funds: 800, name: 'work_camp_m1', action: 'build', type: BUILDING_WORK_CAMP, x: 30, y: 56 },
        { month: 8, min_funds: 800, name: 'work_camp_m2', action: 'build', type: BUILDING_WORK_CAMP, x: 32, y: 56 },
        { month: 8, min_funds: 700, name: 'architect_m', action: 'build', type: BUILDING_ARCHITECT_POST, x: 34, y: 56 },
        { month: 9, min_funds: 1000, name: 'yard_goods_2', action: 'build', type: BUILDING_STORAGE_YARD, x: 59, y: 49 },
        { month: 9, min_funds: 900, name: 'yard_food', action: 'build', type: BUILDING_STORAGE_YARD, x: 62, y: 49 },
        { month: 9, name: 'yard_food_orders', action: 'yard_only', yard: 'yard_food', resource: RESOURCE_CHICKPEAS },
        { month: 9, min_funds: 800, name: 'open_nekhen', action: 'open_trade', city: 32 },
        { month: 9, name: 'import_pottery', action: 'import', resource: RESOURCE_POTTERY, amount: 1500 },
        { month: 9, name: 'import_beer', action: 'import', resource: RESOURCE_BEER, amount: 1200 },

        { month: 10, min_funds: 900, name: 'road_s4_x35', action: 'road', x: 35, y: 56, x2: 35, y2: 59 },
        { month: 10, min_funds: 900, name: 'road_s4_x57', action: 'road', x: 57, y: 56, x2: 57, y2: 59 },
        { month: 10, min_funds: 900, name: 'road_s4_r60', action: 'road', x: 30, y: 60, x2: 63, y2: 60 },
        { month: 10, min_funds: 900, name: 'water_w5', action: 'build', type: BUILDING_WATER_SUPPLY, x: 53, y: 58 },
        { month: 10, min_funds: 900, name: 'water_w6', action: 'build', type: BUILDING_WATER_SUPPLY, x: 53, y: 61 },
        { month: 10, min_funds: 1600, name: 'lots_s4_a', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 36, y: 59, w: 13, h: 1 },
        { month: 10, min_funds: 900, name: 'garden_s4_a', action: 'decor', type: BUILDING_GARDENS, x: 36, y: 58, w: 13, h: 1 },
        { month: 10, min_funds: 800, name: 'shrine_osiris_3', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 49, y: 59 },
        { month: 10, min_funds: 800, name: 'shrine_ra_3', action: 'build', type: BUILDING_SHRINE_RA, x: 50, y: 59 },
        { month: 10, min_funds: 900, name: 'granary_s', action: 'build', type: BUILDING_GRANARY, x: 60, y: 61 },
        { month: 10, min_funds: 900, name: 'lots_s4_b', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 30, y: 59, w: 5, h: 1 },
        { month: 10, min_funds: 800, name: 'garden_s4_b', action: 'decor', type: BUILDING_GARDENS, x: 30, y: 58, w: 5, h: 1 },
        { month: 11, min_funds: 900, name: 'road_s4_x30', action: 'road', x: 30, y: 61, x2: 30, y2: 64 },
        { month: 11, min_funds: 900, name: 'road_s4_r65', action: 'road', x: 30, y: 65, x2: 68, y2: 65 },
        { month: 11, min_funds: 1900, name: 'lots_s4_c_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 31, y: 61, w: 5, h: 2 },
        { month: 11, min_funds: 1900, name: 'lots_s4_c_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 38, y: 61, w: 8, h: 2 },
        { month: 11, min_funds: 1900, name: 'lots_s4_c_3', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 48, y: 61, w: 5, h: 2 },
        { month: 11, min_funds: 1900, name: 'lots_s4_c_statue_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 36, y: 61 },
        { month: 11, min_funds: 1900, name: 'lots_s4_c_statue_2', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 46, y: 61 },
        { month: 11, min_funds: 800, name: 'firehouse_s4', action: 'build', type: BUILDING_FIREHOUSE, x: 31, y: 63 },
        { month: 11, min_funds: 800, name: 'architect_s4', action: 'build', type: BUILDING_ARCHITECT_POST, x: 32, y: 63 },
        { month: 11, min_funds: 900, name: 'lots_s4_d1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 33, y: 64, w: 8, h: 1 },
        { month: 11, min_funds: 800, name: 'garden_s4_d1', action: 'decor', type: BUILDING_GARDENS, x: 33, y: 63, w: 8, h: 1 },
        { month: 11, min_funds: 900, name: 'bazaar_3', action: 'build', type: BUILDING_BAZAAR, x: 41, y: 63 },
        { month: 11, min_funds: 900, name: 'tax_collector_3', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 43, y: 63 },
        { month: 11, min_funds: 900, name: 'lots_s4_d2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 45, y: 64, w: 8, h: 1 },
        { month: 11, min_funds: 800, name: 'garden_s4_d2', action: 'decor', type: BUILDING_GARDENS, x: 45, y: 63, w: 8, h: 1 },
        { month: 11, min_funds: 900, name: 'water_w7', action: 'build', type: BUILDING_WATER_SUPPLY, x: 55, y: 63 },
        { month: 11, min_funds: 900, name: 'water_w8', action: 'build', type: BUILDING_WATER_SUPPLY, x: 55, y: 66 },
        { month: 11, min_funds: 900, name: 'architect_s4c', action: 'build', type: BUILDING_ARCHITECT_POST, x: 53, y: 64 },
        { month: 11, min_funds: 900, name: 'firehouse_s4c', action: 'build', type: BUILDING_FIREHOUSE, x: 54, y: 64 },
        { month: 11, min_funds: 900, name: 'temple_ra_s4', action: 'build', type: BUILDING_TEMPLE_RA, x: 57, y: 61 },

        { month: 12, min_funds: 900, name: 'road_farm_r60', action: 'road', x: 65, y: 60, x2: 80, y2: 60 },
        { month: 12, min_funds: 800, name: 'work_camp_f1', action: 'build', type: BUILDING_WORK_CAMP, x: 58, y: 58 },
        { month: 12, min_funds: 800, name: 'farm_fp_1', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 77, y: 57 },
        { month: 12, min_funds: 800, name: 'farm_fp_2', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 78, y: 61 },
        { month: 12, min_funds: 900, name: 'road_farm_r64', action: 'road', x: 70, y: 64, x2: 83, y2: 64 },
        { month: 12, min_funds: 800, name: 'farm_fp_3', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 80, y: 65 },
        { month: 12, min_funds: 800, name: 'work_camp_f2', action: 'build', type: BUILDING_WORK_CAMP, x: 60, y: 58 },
        { month: 12, min_funds: 800, name: 'road_farm_x83', action: 'road', x: 83, y: 65, x2: 83, y2: 67 },
        { month: 12, min_funds: 800, name: 'farm_fp_4', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 82, y: 68 },

        { month: 14, pop: 1500, min_funds: 900, name: 'shrine_osiris_4', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 31, y: 66 },
        { month: 14, pop: 1500, min_funds: 900, name: 'shrine_ra_4', action: 'build', type: BUILDING_SHRINE_RA, x: 32, y: 66 },
        { month: 14, pop: 1500, min_funds: 800, name: 'lots_s4_e_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 33, y: 66, w: 5, h: 2 },
        { month: 14, pop: 1500, min_funds: 800, name: 'lots_s4_e_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 40, y: 66, w: 8, h: 2 },
        { month: 14, pop: 1500, min_funds: 800, name: 'lots_s4_e_3', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 50, y: 66, w: 4, h: 2 },
        { month: 14, pop: 1500, min_funds: 800, name: 'lots_s4_e_statue_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 38, y: 66 },
        { month: 14, pop: 1500, min_funds: 800, name: 'lots_s4_e_statue_2', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 48, y: 66 },
        { month: 14, pop: 1500, min_funds: 900, name: 'road_s4_x30b', action: 'road', x: 30, y: 66, x2: 30, y2: 69 },
        { month: 14, pop: 1500, min_funds: 900, name: 'road_s4_x57b', action: 'road', x: 57, y: 66, x2: 57, y2: 69 },
        { month: 14, pop: 1500, min_funds: 1000, name: 'road_s4_r70', action: 'road', x: 30, y: 70, x2: 57, y2: 70 },
        { month: 14, pop: 1500, min_funds: 800, name: 'firehouse_s4b', action: 'build', type: BUILDING_FIREHOUSE, x: 31, y: 68 },
        { month: 14, pop: 1500, min_funds: 800, name: 'architect_s4b', action: 'build', type: BUILDING_ARCHITECT_POST, x: 32, y: 68 },
        { month: 14, pop: 1500, min_funds: 1000, name: 'lots_s4_f1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 33, y: 69, w: 8, h: 1 },
        { month: 14, min_funds: 800, name: 'garden_s4_f1', action: 'decor', type: BUILDING_GARDENS, x: 33, y: 68, w: 8, h: 1 },
        { month: 14, pop: 1500, min_funds: 900, name: 'bazaar_4', action: 'build', type: BUILDING_BAZAAR, x: 41, y: 68 },
        { month: 14, pop: 1500, min_funds: 800, name: 'lots_s4_f2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 43, y: 69, w: 14, h: 1 },
        { month: 14, min_funds: 900, name: 'garden_s4_f2', action: 'decor', type: BUILDING_GARDENS, x: 43, y: 68, w: 14, h: 1 },
        { month: 14, pop: 1800, min_funds: 900, name: 'shrine_ra_5', action: 'build', type: BUILDING_SHRINE_RA, x: 31, y: 71 },
        { month: 14, pop: 1800, min_funds: 900, name: 'shrine_osiris_5', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 32, y: 71 },
        { month: 14, pop: 1800, min_funds: 900, name: 'lots_s4_g_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 33, y: 71, w: 5, h: 2 },
        { month: 14, pop: 1800, min_funds: 900, name: 'lots_s4_g_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 40, y: 71, w: 9, h: 2 },
        { month: 14, pop: 1800, min_funds: 900, name: 'lots_s4_g_3', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 51, y: 71, w: 6, h: 2 },
        { month: 14, pop: 1800, min_funds: 900, name: 'lots_s4_g_statue_1', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 38, y: 71 },
        { month: 14, pop: 1800, min_funds: 900, name: 'lots_s4_g_statue_2', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 49, y: 71 },
        { month: 14, min_funds: 900, name: 'garden_s4_g', action: 'decor', type: BUILDING_GARDENS, x: 33, y: 73, w: 24, h: 1 },
        { month: 14, min_funds: 900, name: 'temple_osiris_w4', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 27, y: 66 },
        { month: 14, pop: 1800, min_funds: 900, name: 'temple_ra_w5', action: 'build', type: BUILDING_TEMPLE_RA, x: 27, y: 71 },
        { month: 15, min_funds: 1000, name: 'statue_s6', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 63, y: 76 },
        { month: 15, min_funds: 1000, name: 'garden_s6', action: 'decor', type: BUILDING_GARDENS, x: 58, y: 78, w: 16, h: 1 },

        { month: 20, pop: 1200, min_funds: 800, name: 'lots_e1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 71, y: 65, w: 4, h: 2 },
        { month: 20, pop: 1200, min_funds: 800, name: 'water_e1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 75, y: 65 },
        { month: 20, pop: 1200, min_funds: 800, name: 'road_e70', action: 'road', x: 73, y: 70, x2: 79, y2: 70 },
        { month: 20, pop: 1200, min_funds: 800, name: 'bazaar_e', action: 'build', type: BUILDING_BAZAAR, x: 72, y: 67 },
        { month: 20, pop: 1200, min_funds: 800, name: 'shrine_osiris_e', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 74, y: 67 },
        { month: 20, pop: 1200, min_funds: 800, name: 'shrine_ra_e', action: 'build', type: BUILDING_SHRINE_RA, x: 75, y: 67 },
        { month: 20, pop: 1200, min_funds: 800, name: 'lots_e2_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 74, y: 68, w: 3, h: 2 },
        { month: 20, pop: 1200, min_funds: 800, name: 'lots_e2_statue', action: 'build', type: BUILDING_MEDIUM_STATUE, x: 77, y: 68 },
        { month: 20, pop: 1200, min_funds: 800, name: 'lots_e3', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 74, y: 71, w: 4, h: 2 },
        { month: 20, pop: 1200, min_funds: 800, name: 'water_e2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 78, y: 71 },
        { month: 20, min_funds: 800, name: 'garden_e', action: 'decor', type: BUILDING_GARDENS, x: 76, y: 67, w: 4, h: 1 },
        { month: 20, min_funds: 800, name: 'temple_osiris_e', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 67, y: 66 },

        { month: 19, name: 'dispatch_pottery', action: 'dispatch', resource: RESOURCE_POTTERY },
        { month: 22, name: 'stop_pottery', action: 'import', resource: RESOURCE_POTTERY, amount: 0 },
        { month: 24, name: 'dispatch_beer', action: 'dispatch', resource: RESOURCE_BEER },
        { month: 24, name: 'accept_gift', action: 'accept_gift' },
        { month: 27, name: 'stop_beer', action: 'import', resource: RESOURCE_BEER, amount: 0 },
        { month: 39, name: 'dispatch_fish', action: 'dispatch', resource: RESOURCE_FISH },
        { month: 24, min_funds: 600, name: 'mansion', action: 'build', type: BUILDING_PERSONAL_MANSION, x: 68, y: 72 },
        { month: 37, name: 'salary_high', action: 'set_salary', value: 10 },
        { month: 39, name: 'gift_1', action: 'gift', size: 2 },
        { month: 42, name: 'gift_2', action: 'gift', size: 2 },
        { month: 45, name: 'gift_3', action: 'gift', size: 2 },
        { month: 46, name: 'salary_low', action: 'set_salary', value: 0 },
        { month: 61, name: 'salary_high_2', action: 'set_salary', value: 10 },
        { month: 63, name: 'gift_4', action: 'gift', size: 2 },
        { month: 66, name: 'gift_5', action: 'gift', size: 2 },
        { month: 69, name: 'gift_6', action: 'gift', size: 2 },
        { month: 70, name: 'salary_low_2', action: 'set_salary', value: 0 },
        { month: 40, min_funds: 1500, name: 'road_temple_s6', action: 'road', x: 74, y: 75, x2: 76, y2: 75 },
        { month: 40, min_funds: 1500, name: 'temple_osiris_s6', action: 'build', type: BUILDING_TEMPLE_OSIRIS, x: 77, y: 73 },
        { month: 40, min_funds: 1500, name: 'booth_s4_w', action: 'build', type: BUILDING_BOOTH, x: 30, y: 64 },
        { month: 40, min_funds: 1500, name: 'booth_s4_e', action: 'build', type: BUILDING_BOOTH, x: 57, y: 65 },
        { month: 40, min_funds: 1500, name: 'booth_s4_sw', action: 'build', type: BUILDING_BOOTH, x: 30, y: 69 },
        { month: 30, pop: 1500, min_funds: 900, name: 'road_s5_x30', action: 'road', x: 30, y: 71, x2: 30, y2: 75 },
        { month: 30, pop: 1500, min_funds: 900, name: 'road_s5', action: 'road', x: 31, y: 75, x2: 57, y2: 75 },
        { month: 30, pop: 1500, min_funds: 900, name: 'work_camp_j1', action: 'build', type: BUILDING_WORK_CAMP, x: 31, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'work_camp_j2', action: 'build', type: BUILDING_WORK_CAMP, x: 33, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'work_camp_j3', action: 'build', type: BUILDING_WORK_CAMP, x: 35, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'scribal_school_1', action: 'build', type: BUILDING_SCRIBAL_SCHOOL, x: 37, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'courthouse', action: 'build', type: BUILDING_COURTHOUSE, x: 39, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'work_camp_j5', action: 'build', type: BUILDING_WORK_CAMP, x: 42, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'juggler_school_2', action: 'build', type: BUILDING_JUGGLER_SCHOOL, x: 44, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'physician_2', action: 'build', type: BUILDING_PHYSICIAN, x: 46, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'police_1', action: 'build', type: BUILDING_POLICE_STATION, x: 48, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'police_2', action: 'build', type: BUILDING_POLICE_STATION, x: 49, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'apothecary_2', action: 'build', type: BUILDING_APOTHECARY, x: 50, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'work_camp_j4', action: 'build', type: BUILDING_WORK_CAMP, x: 51, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'scribal_school_2', action: 'build', type: BUILDING_SCRIBAL_SCHOOL, x: 53, y: 76 },
        { month: 30, pop: 1500, min_funds: 900, name: 'physician_3', action: 'build', type: BUILDING_PHYSICIAN, x: 55, y: 76 },
        { month: 36, pop: 1500, min_funds: 900, name: 'granary_w', action: 'build', type: BUILDING_GRANARY, x: 18, y: 56 },
        { month: 36, pop: 1500, min_funds: 900, name: 'work_camp_w1', action: 'build', type: BUILDING_WORK_CAMP, x: 22, y: 58 },
        { month: 36, pop: 1500, min_funds: 900, name: 'work_camp_w2', action: 'build', type: BUILDING_WORK_CAMP, x: 14, y: 58 },
        { month: 36, pop: 1500, min_funds: 900, name: 'work_camp_w3', action: 'build', type: BUILDING_WORK_CAMP, x: 16, y: 58 },
    ]
}
