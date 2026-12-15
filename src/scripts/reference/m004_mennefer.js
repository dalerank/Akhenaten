log_info("akhenaten: reference m004 mennefer started")

reference_mission4 {
    seed: 1
    month_cap: 180
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_CHICKPEAS, RESOURCE_BARLEY]
    yards_stored: [RESOURCE_FIGS, RESOURCE_BEER, RESOURCE_POTTERY, RESOURCE_PAPYRUS, RESOURCE_BRICKS]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        reclear_ruins: 1
        import_pause_below: 300
        import_resume_above: 700
        shortage_unemployment: 0
        shortage_days: 32
        keep_food_imports: 1
        camps_every: 30
        camps_max: 3
        camps_min_funds: 400
        camps_min_unemployment: 5
        camps_radius: 10
        tax_min: 17
        tax_max: 22
        tax_raise_below: 600
        tax_lower_above: 2500
        care: {
            mood_low: 48
            mood_high: 55
            tax_floor: 15
            tax_step: 2
            wages_over: 8
            square_radius: 24
            square_funds: 900
            festival_funds: 600
            god_low: 35
            god_festival_months: 6
            god_coverage: 60
            temple_funds: 2500
            health_risk: 700
            health_radius: 10
            health_days: 16
            request_funds: 500
            request_margin: 2
            request_radius: 16
            request_shortage: 10
            retry_days: 32
        }
    }
    plan: [
        { month: 0, name: 'road_street', action: 'road', x: 34, y: 60, x2: 52, y2: 60 },
        { month: 0, name: 'road_east_link', action: 'road', x: 53, y: 57, x2: 53, y2: 75 },
        { month: 0, name: 'road_west_link', action: 'road', x: 35, y: 61, x2: 35, y2: 75 },
        { month: 0, name: 'water_supply_1', action: 'build', type: BUILDING_WATER_SUPPLY, x: 38, y: 58 },
        { month: 0, name: 'lots_north_west', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 39, y: 54, w: 5, h: 2 },
        { month: 0, name: 'lots_north_east', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 45, y: 55, w: 12, h: 1 },
        { month: 0, name: 'lots_target', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 36, y: 61, w: 17, h: 2 },

        { month: 1, pop: 120, name: 'water_supply_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 48, y: 58 },
        { month: 1, pop: 120, name: 'road_back_street', action: 'road', x: 36, y: 66, x2: 54, y2: 66 },
        { month: 1, pop: 120, name: 'shrine_osiris_1', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 44, y: 67 },
        { month: 1, pop: 120, name: 'shrine_bast_1', action: 'build', type: BUILDING_SHRINE_BAST, x: 45, y: 67 },
        { month: 1, pop: 120, name: 'shrine_ptah_1', action: 'build', type: BUILDING_SHRINE_PTAH, x: 46, y: 67 },
        { month: 1, pop: 120, name: 'booth', action: 'build', type: BUILDING_BOOTH, x: 34, y: 60 },
        { month: 1, pop: 120, name: 'juggler_school', action: 'build', type: BUILDING_JUGGLER_SCHOOL, x: 42, y: 67 },

        { month: 0, name: 'tax', action: 'set_tax', value: 17 },
        { month: 0, name: 'wages', action: 'set_wages', value: 38 },
        { month: 0, name: 'salary', action: 'set_salary', value: 0 },
        { month: 0, name: 'road_farm_link', action: 'road', x: 65, y: 55, x2: 86, y2: 55 },
        { month: 0, name: 'road_farm_entry', action: 'road', x: 86, y: 54, x2: 86, y2: 39 },
        { month: 0, name: 'road_farm_row', action: 'road', x: 85, y: 39, x2: 77, y2: 39 },
        { month: 0, name: 'road_farm_spine', action: 'road', x: 80, y: 38, x2: 80, y2: 29 },
        { month: 0, name: 'farm_chickpeas_1', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 77, y: 36 },
        { month: 0, name: 'farm_chickpeas_2', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 81, y: 36 },
        { month: 0, name: 'farm_chickpeas_3', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 77, y: 33 },
        { month: 0, name: 'farm_chickpeas_4', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 81, y: 33 },
        { month: 0, name: 'farm_chickpeas_5', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 79, y: 40 },
        { month: 0, name: 'farm_barley_1', action: 'build', type: BUILDING_BARLEY_FARM, x: 82, y: 40 },
        { month: 0, name: 'farm_barley_2', action: 'build', type: BUILDING_BARLEY_FARM, x: 77, y: 30 },
        { month: 0, name: 'farm_chickpeas_6', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 87, y: 38 },
        { month: 0, name: 'road_farm_west', action: 'road', x: 79, y: 29, x2: 72, y2: 29 },
        { month: 0, name: 'farm_chickpeas_7', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 72, y: 26 },
        { month: 0, name: 'farm_chickpeas_8', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 73, y: 30 },
        { month: 0, name: 'farm_chickpeas_9', action: 'build', type: BUILDING_CHICKPEAS_FARM, x: 75, y: 26 },
        { month: 0, name: 'work_camp_1', action: 'build', type: BUILDING_WORK_CAMP, x: 66, y: 53 },
        { month: 0, name: 'work_camp_2', action: 'build', type: BUILDING_WORK_CAMP, x: 68, y: 53 },
        { month: 0, name: 'work_camp_3', action: 'build', type: BUILDING_WORK_CAMP, x: 87, y: 45 },
        { month: 0, name: 'work_camp_4', action: 'build', type: BUILDING_WORK_CAMP, x: 87, y: 47 },
        { month: 0, name: 'work_camp_5', action: 'build', type: BUILDING_WORK_CAMP, x: 81, y: 53 },
        { month: 0, name: 'work_camp_6', action: 'build', type: BUILDING_WORK_CAMP, x: 83, y: 53 },
        { month: 0, name: 'granary', action: 'build', type: BUILDING_GRANARY, x: 70, y: 51 },
        { month: 0, name: 'firehouse_farms', action: 'build', type: BUILDING_FIREHOUSE, x: 85, y: 52 },
        { month: 0, name: 'architect_farms', action: 'build', type: BUILDING_ARCHITECT_POST, x: 85, y: 51 },
        { month: 0, name: 'architect_granary', action: 'build', type: BUILDING_ARCHITECT_POST, x: 71, y: 56 },
        { month: 0, name: 'firehouse_farms_west', action: 'build', type: BUILDING_FIREHOUSE, x: 65, y: 54 },
        { month: 0, name: 'lots_farm_workers_west', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 66, y: 56, w: 5, h: 2 },
        { month: 0, name: 'lots_farm_workers_east', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 72, y: 56, w: 12, h: 1 },
        { month: 0, name: 'lots_camp_workers', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 87, y: 49, w: 2, h: 5 },
        { month: 0, name: 'apothecary_farms', action: 'build', type: BUILDING_APOTHECARY, x: 66, y: 58 },
        { month: 0, name: 'apothecary_camp', action: 'build', type: BUILDING_APOTHECARY, x: 87, y: 54 },

        { month: 2, pop: 250, name: 'storage_yard_1', action: 'build', type: BUILDING_STORAGE_YARD, x: 74, y: 52 },
        { month: 2, pop: 250, name: 'beer_yard_orders', action: 'yard_only', yard: 'storage_yard_1', resource: RESOURCE_BEER },
        { month: 2, pop: 250, name: 'brewery_1', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 77, y: 53 },
        { month: 2, pop: 250, name: 'road_south_street', action: 'road', x: 36, y: 72, x2: 52, y2: 72 },
        { month: 2, pop: 250, name: 'police', action: 'build', type: BUILDING_POLICE_STATION, x: 47, y: 67 },
        { month: 2, pop: 250, name: 'firehouse', action: 'build', type: BUILDING_FIREHOUSE, x: 48, y: 67 },
        { month: 2, pop: 250, name: 'architect', action: 'build', type: BUILDING_ARCHITECT_POST, x: 49, y: 67 },

        { month: 4, pop: 400, name: 'brewery_2', action: 'build', type: BUILDING_BREWERY_WORKSHOP, x: 79, y: 53 },
        { month: 4, pop: 400, name: 'clay_pit', action: 'build', type: BUILDING_CLAY_PIT, x: 35, y: 40 },
        { month: 4, pop: 400, name: 'pottery', action: 'build', type: BUILDING_POTTERY_WORKSHOP, x: 35, y: 43 },
        { month: 4, pop: 400, name: 'storage_yard_2', action: 'build', type: BUILDING_STORAGE_YARD, x: 35, y: 46 },
        { month: 4, pop: 400, name: 'pottery_yard_orders', action: 'yard_only', yard: 'storage_yard_2', resource: RESOURCE_POTTERY },
        { month: 4, pop: 400, name: 'bazaar_1', action: 'build', type: BUILDING_BAZAAR, x: 36, y: 58 },
        { month: 3, pop: 250, name: 'village_palace', action: 'build', type: BUILDING_VILLAGE_PALACE, x: 35, y: 50 },
        { month: 3, pop: 250, name: 'lots_palace_workers', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 32, y: 44, w: 2, h: 6 },
        { month: 4, pop: 250, name: 'tax_collector', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 51, y: 67 },
        { month: 4, pop: 250, name: 'architect_palace', action: 'build', type: BUILDING_ARCHITECT_POST, x: 35, y: 45 },
        { month: 4, pop: 250, name: 'firehouse_palace', action: 'build', type: BUILDING_FIREHOUSE, x: 35, y: 42 },
        { month: 4, pop: 250, name: 'firehouse_palace_2', action: 'build', type: BUILDING_FIREHOUSE, x: 33, y: 50 },

        { month: 6, pop: 500, name: 'temple_ptah', action: 'build', type: BUILDING_TEMPLE_PTAH, x: 36, y: 67 },
        { month: 6, pop: 500, name: 'shrine_osiris_2', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 50, y: 67 },
        { month: 6, pop: 500, name: 'shrine_bast_2', action: 'build', type: BUILDING_SHRINE_BAST, x: 54, y: 67 },
        { month: 6, pop: 500, name: 'bazaar_2', action: 'build', type: BUILDING_BAZAAR, x: 50, y: 58 },
        { month: 6, pop: 500, name: 'conservatory', action: 'build', type: BUILDING_CONSERVATORY, x: 39, y: 67 },
        { month: 6, pop: 500, name: 'bandstand', action: 'build', type: BUILDING_BANDSTAND, x: 52, y: 64 },
        { month: 6, pop: 500, name: 'physician', action: 'build', type: BUILDING_PHYSICIAN, x: 43, y: 58 },
        { month: 6, pop: 500, name: 'courthouse', action: 'build', type: BUILDING_COURTHOUSE, x: 48, y: 63 },

        { month: 8, name: 'statue_1', action: 'build', type: BUILDING_LARGE_STATUE, x: 36, y: 63 },
        { month: 8, name: 'statue_2', action: 'build', type: BUILDING_LARGE_STATUE, x: 39, y: 63 },
        { month: 8, name: 'statue_3', action: 'build', type: BUILDING_LARGE_STATUE, x: 42, y: 63 },
        { month: 8, name: 'statue_4', action: 'build', type: BUILDING_LARGE_STATUE, x: 45, y: 63 },
        { month: 10, name: 'granary_2', action: 'build', type: BUILDING_GRANARY, x: 57, y: 57 },
        { month: 10, pop: 600, name: 'shrine_ptah_2', action: 'build', type: BUILDING_SHRINE_PTAH, x: 37, y: 73 },
        { month: 10, pop: 600, name: 'shrine_ptah_3', action: 'build', type: BUILDING_SHRINE_PTAH, x: 38, y: 73 },
        { month: 10, pop: 600, name: 'shrine_ptah_4', action: 'build', type: BUILDING_SHRINE_PTAH, x: 39, y: 73 },
        { month: 12, pop: 700, name: 'tax_collector_camp', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 84, y: 47 },
        { month: 14, pop: 900, name: 'shrine_ptah_5', action: 'build', type: BUILDING_SHRINE_PTAH, x: 40, y: 73 },
        { month: 14, pop: 900, name: 'shrine_ptah_6', action: 'build', type: BUILDING_SHRINE_PTAH, x: 41, y: 73 },
        { month: 24, pop: 1200, name: 'shrine_ptah_7', action: 'build', type: BUILDING_SHRINE_PTAH, x: 42, y: 73 },
        { month: 24, pop: 1200, name: 'shrine_ptah_8', action: 'build', type: BUILDING_SHRINE_PTAH, x: 43, y: 73 },

        { month: 0, name: 'road_north', action: 'road', x: 57, y: 55, x2: 57, y2: 22, after: BUILDING_REED_GATHERER },
        { month: 0, name: 'reed_gatherer_1', action: 'build', type: BUILDING_REED_GATHERER, x: 55, y: 22 },
        { month: 0, name: 'reed_gatherer_2', action: 'build', type: BUILDING_REED_GATHERER, x: 58, y: 22 },
        { month: 0, name: 'reed_gatherer_3', action: 'build', type: BUILDING_REED_GATHERER, x: 55, y: 24 },
        { month: 0, name: 'papyrus_workshop_1', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 55, y: 44 },
        { month: 0, name: 'papyrus_workshop_2', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 58, y: 44 },
        { month: 0, name: 'storage_yard_papyrus', action: 'build', type: BUILDING_STORAGE_YARD, x: 58, y: 40, after: BUILDING_PAPYRUS_WORKSHOP },
        { month: 0, name: 'papyrus_yard_orders', action: 'yard_only', yard: 'storage_yard_papyrus', resource: RESOURCE_PAPYRUS },
        { month: 0, name: 'architect_papyrus', action: 'build', type: BUILDING_ARCHITECT_POST, x: 56, y: 38, after: BUILDING_PAPYRUS_WORKSHOP },
        { month: 0, name: 'architect_reeds', action: 'build', type: BUILDING_ARCHITECT_POST, x: 58, y: 25, after: BUILDING_REED_GATHERER },
        { month: 0, name: 'firehouse_papyrus', action: 'build', type: BUILDING_FIREHOUSE, x: 56, y: 39, after: BUILDING_PAPYRUS_WORKSHOP },
        { month: 0, name: 'lots_reeds_west', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 56, y: 27, w: 1, h: 6, after: BUILDING_REED_GATHERER },
        { month: 0, name: 'lots_reeds_east', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 58, y: 27, w: 1, h: 6, after: BUILDING_REED_GATHERER },

        { month: 0, name: 'open_nekhen', action: 'open_trade', city: 32, after: BUILDING_DOCK },
        { month: 0, name: 'export_papyrus', action: 'export', resource: RESOURCE_PAPYRUS, amount: 0 },
        { month: 0, name: 'export_beer', action: 'export', resource: RESOURCE_BEER, amount: 1000 },
        { month: 0, name: 'export_barley', action: 'export', resource: RESOURCE_BARLEY, amount: 1000 },
        { month: 0, min_funds: 350, name: 'open_perwadjyt', action: 'open_trade', city: 35, after: BUILDING_DOCK },
        { month: 0, name: 'import_bricks', action: 'import', resource: RESOURCE_BRICKS, amount: 2000 },
        { month: 0, name: 'yard_1_figs', action: 'yard_accept', yard: 'storage_yard_1', resource: RESOURCE_FIGS },
        { month: 0, name: 'import_figs', action: 'import', resource: RESOURCE_FIGS, amount: 800 },
        { month: 0, min_funds: 500, name: 'road_reeds_west', action: 'road', x: 56, y: 26, x2: 46, y2: 26, after: BUILDING_DOCK },
        { month: 0, min_funds: 300, name: 'reed_gatherer_4', action: 'build', type: BUILDING_REED_GATHERER, x: 52, y: 24, after: BUILDING_DOCK },
        { month: 0, min_funds: 300, name: 'reed_gatherer_5', action: 'build', type: BUILDING_REED_GATHERER, x: 49, y: 24, after: BUILDING_DOCK },
        { month: 0, min_funds: 300, name: 'papyrus_workshop_3', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 55, y: 46, after: BUILDING_DOCK },
        { month: 0, min_funds: 300, name: 'papyrus_workshop_4', action: 'build', type: BUILDING_PAPYRUS_WORKSHOP, x: 58, y: 46, after: BUILDING_DOCK },

        { month: 0, min_funds: 100, name: 'road_mastaba', action: 'road', x: 63, y: 55, x2: 63, y2: 38, after: BUILDING_DOCK },
        { month: 0, min_funds: 400, name: 'storage_yard_barley', action: 'build', type: BUILDING_STORAGE_YARD, x: 54, y: 50, after: BUILDING_DOCK },
        { month: 0, name: 'barley_yard_orders', action: 'yard_only', yard: 'storage_yard_barley', resource: RESOURCE_BARLEY },
        { month: 0, min_funds: 150, name: 'small_mastaba', action: 'build', type: BUILDING_SMALL_MASTABA, x: 64, y: 40 },
        { month: 0, min_funds: 100, name: 'storage_yard_bricks', action: 'build', type: BUILDING_STORAGE_YARD, x: 60, y: 36, after: BUILDING_DOCK },
        { month: 0, name: 'brick_yard_orders', action: 'yard_only', yard: 'storage_yard_bricks', resource: RESOURCE_BRICKS },
        { month: 0, min_funds: 150, name: 'bricklayers_guild', action: 'build', type: BUILDING_BRICKLAYERS_GUILD, x: 61, y: 44 },
        { month: 0, min_funds: 150, name: 'work_camp_mastaba', action: 'build', type: BUILDING_WORK_CAMP, x: 61, y: 47, after: BUILDING_SMALL_MASTABA },
        { month: 0, min_funds: 250, name: 'lots_mastaba_workers', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 61, y: 50, w: 2, h: 5, after: BUILDING_SMALL_MASTABA },
        { month: 0, name: 'architect_mastaba', action: 'build', type: BUILDING_ARCHITECT_POST, x: 62, y: 49, after: BUILDING_SMALL_MASTABA },
        { month: 30, unemployment: 12, name: 'work_camp_jobs_1', action: 'build', type: BUILDING_WORK_CAMP, x: 54, y: 57 },
        { month: 30, unemployment: 12, name: 'work_camp_jobs_2', action: 'build', type: BUILDING_WORK_CAMP, x: 54, y: 59 },
        { month: 30, unemployment: 12, name: 'work_camp_jobs_3', action: 'build', type: BUILDING_WORK_CAMP, x: 54, y: 61 },
        { month: 30, unemployment: 12, name: 'work_camp_jobs_4', action: 'build', type: BUILDING_WORK_CAMP, x: 33, y: 62 },
        { month: 30, unemployment: 12, name: 'work_camp_jobs_5', action: 'build', type: BUILDING_WORK_CAMP, x: 33, y: 64 },

        { month: 24, min_funds: 600, name: 'road_north_street', action: 'road', x: 56, y: 34, x2: 45, y2: 34 },
        { month: 24, min_funds: 600, name: 'road_north_street_west', action: 'road', x: 44, y: 34, x2: 36, y2: 34 },
        { month: 24, min_funds: 700, name: 'water_supply_north_2', action: 'build', type: BUILDING_WATER_SUPPLY, x: 46, y: 32 },
        { month: 24, min_funds: 700, name: 'lots_north_block_1', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 36, y: 35, w: 20, h: 2 },
        { month: 24, min_funds: 600, name: 'tax_collector_north', action: 'build', type: BUILDING_TAX_COLLECTOR, x: 55, y: 48 },
        { month: 24, min_funds: 600, name: 'architect_north', action: 'build', type: BUILDING_ARCHITECT_POST, x: 39, y: 33 },
        { month: 24, min_funds: 600, name: 'firehouse_north', action: 'build', type: BUILDING_FIREHOUSE, x: 35, y: 37 },
        { month: 24, min_funds: 600, name: 'apothecary_north', action: 'build', type: BUILDING_APOTHECARY, x: 40, y: 33 },
        { month: 24, min_funds: 700, name: 'bazaar_north', action: 'build', type: BUILDING_BAZAAR, x: 48, y: 32 },
        { month: 24, min_funds: 700, name: 'shrine_osiris_north', action: 'build', type: BUILDING_SHRINE_OSIRIS, x: 42, y: 33 },
        { month: 24, min_funds: 700, name: 'shrine_bast_north', action: 'build', type: BUILDING_SHRINE_BAST, x: 41, y: 33 },
        { month: 24, min_funds: 700, name: 'water_supply_north_3', action: 'build', type: BUILDING_WATER_SUPPLY, x: 52, y: 32 },
        { month: 24, min_funds: 600, name: 'lots_north_block_2', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 43, y: 33, w: 3, h: 1 },
        { month: 24, min_funds: 600, name: 'lots_north_block_3', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 50, y: 33, w: 2, h: 1 },
        { month: 24, min_funds: 600, name: 'lots_north_block_4', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 54, y: 33, w: 2, h: 1 },
        { month: 24, min_funds: 600, name: 'apothecary_reeds', action: 'build', type: BUILDING_APOTHECARY, x: 56, y: 33, after: BUILDING_REED_GATHERER },
        { month: 8, min_funds: 600, name: 'apothecary_north_row', action: 'build', type: BUILDING_APOTHECARY, x: 44, y: 57 },
        { month: 8, min_funds: 600, name: 'architect_target', action: 'build', type: BUILDING_ARCHITECT_POST, x: 46, y: 57 },
        { month: 8, min_funds: 600, name: 'firehouse_target', action: 'build', type: BUILDING_FIREHOUSE, x: 45, y: 57 },
        { month: 48, min_funds: 300, name: 'road_reserve_link', action: 'road', x: 46, y: 27, x2: 46, y2: 29 },
        { month: 48, min_funds: 300, name: 'road_reserve_street', action: 'road', x: 47, y: 29, x2: 55, y2: 29 },
        { month: 48, min_funds: 400, name: 'lots_reserve_south', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 47, y: 30, w: 9, h: 2, reserve: 'housing' },
        { month: 48, min_funds: 300, name: 'lots_reserve_north', action: 'lots', type: BUILDING_HOUSE_VACANT_LOT, x: 47, y: 27, w: 9, h: 2, reserve: 'housing' },
        { month: 40, min_funds: 1200, name: 'physician_north', action: 'build', type: BUILDING_PHYSICIAN, x: 58, y: 37 },
        { month: 40, min_funds: 1200, name: 'physician_north_row', action: 'build', type: BUILDING_PHYSICIAN, x: 40, y: 57 },
        { month: 40, min_funds: 1200, name: 'physician_farms', action: 'build', type: BUILDING_PHYSICIAN, x: 66, y: 59 },
        { month: 40, min_funds: 1200, name: 'physician_camp', action: 'build', type: BUILDING_PHYSICIAN, x: 87, y: 55 },
    ]
}
