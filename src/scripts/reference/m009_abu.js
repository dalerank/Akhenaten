log_info("akhenaten: reference m009 abu started")

reference_mission9 {
    seed: 1
    month_cap: 240
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_GRAIN, RESOURCE_CHICKPEAS, RESOURCE_LETTUCE, RESOURCE_FISH]
    yards_stored: [RESOURCE_GEMS, RESOURCE_GRANITE, RESOURCE_SANDSTONE, RESOURCE_PAPYRUS, RESOURCE_POTTERY]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        import_pause_below: 200
        import_resume_above: 600
        keep_food_imports: 1
        tax_min: 7
        tax_max: 10
        tax_raise_below: 1500
        tax_lower_above: 5000
        care: {
            mood_low: 62
            mood_high: 70
            mood_spare: 85
            tax_floor: 5
            tax_step: 2
            wages_over: 8
            square_radius: 30
            square_funds: 1200
            festival_funds: 1000
            god_low: 35
            god_festival_months: 6
            god_coverage: 60
            temple_funds: 900
            health_risk: 250
            health_radius: 8
            health_days: 8
            malaria_months: 12
            malaria_months_near: 4
            malaria_people: 60
            malaria_reach: 5
            malaria_grace_days: 64
            malaria_healers: 2
            request_funds: 500
            request_margin: 2
            request_radius: 16
            request_shortage: 10
            gift_margin: 15
            gift_savings: 220
            gift_size: 2
            retry_days: 32
        }
        site: {
            architects: {
                by_coverage: 1
                risk_budget: 400
                min_risk: 6
                cluster_reach: 4
                place_radius: 4
                tries: 3
                grace_days: 30
                retry_days: 120
            }
            shrines: {
                coverage_next_to: 4
                coverage_falloff: -1
                coverage_range: 4
                covered_from: 3
            }
            housing_room: 100
            housing_margin: 400
        }
        crossing: {
            land_per_100: 30
            max_road: 20
            tries: 20
            guard_people: 60
            sources: 1
            source_funds: 300
        }
        district: {
            inner: 4
            depth: 2
            min_length: 6
            max_length: 14
            max_exits: 2
            min_lots: 145
            extra_lots: 50
            max_extra: 3
            max_districts: 6
            starts: 80
            lot_people: 8
            source_gap: 3
            farm_gap: 3
            works_gap: 8
            gate: 2
            link: 40
            sources: [BUILDING_GEMSTONE_MINE, BUILDING_GRANITE_QUARRY, BUILDING_SANDSTONE_QUARRY, BUILDING_LIMESTONE_QUARRY,
                      BUILDING_STONE_QUARRY]
            services: [
                { type: BUILDING_WATER_SUPPLY, people: 0 },
                { type: BUILDING_FIREHOUSE, people: 20 },
                { type: BUILDING_ARCHITECT_POST, people: 60 },
                { type: BUILDING_BAZAAR, people: 120, funds: 100 },
                { type: BUILDING_WATER_SUPPLY, people: 250, lots: 80, funds: 300 },
                { type: BUILDING_TEMPLE_OSIRIS, god: 1, people: 200, funds: 300 },
                { type: BUILDING_TEMPLE_PTAH, god: 1, people: 350, funds: 300 },
                { type: BUILDING_BOOTH, people: 300, funds: 500 },
                { type: BUILDING_FIREHOUSE, people: 400, lots: 80, funds: 300 },
                { type: BUILDING_PHYSICIAN, people: 350, funds: 600 },
                { type: BUILDING_ROADBLOCK, people: 400 },
                { type: BUILDING_BAZAAR, people: 500, lots: 80, funds: 500 },
                { type: BUILDING_PHYSICIAN, people: 500, lots: 80, funds: 600 },
                { type: BUILDING_DENTIST, people: 600, funds: 900 },
                { type: BUILDING_TAX_COLLECTOR, people: 450, funds: 100 },
                { type: BUILDING_BANDSTAND, people: 600, lots: 80, funds: 800, streets: [".#.", ".#.", "###"] },
                { type: BUILDING_PAVILLION, people: 700, lots: 80, funds: 1000, streets: ["..#.", "..#.", "..#.", "####"] },
                { type: BUILDING_MEDIUM_STATUE, people: 700, lots: 80, funds: 1500 },
                { type: BUILDING_MEDIUM_STATUE, people: 700, lots: 80, funds: 1500 },
                { type: BUILDING_SHRINE_OSIRIS, god: 1, people: 600, funds: 1200 },
                { type: BUILDING_SHRINE_OSIRIS, god: 1, people: 700, funds: 1200 },
                { type: BUILDING_SHRINE_OSIRIS, god: 1, people: 800, funds: 1200 },
            ]
        }
        town: {
            open_people: 500
            open_funds: 800
            idle_people: 160
            max_unemployment: 12
            idle_funds: 900
            idle_unemployment: 30
            push_unemployment: 60
            lot_funds: 250
            rescue_first: 1
            radius: 40
            link: 30
            link_cost: 2
            max_sealed: 12
            seal_detour: 12
            lane_step: 7
            retry_days: 16
            hamlet_days: 4
            hamlet_lots: 3
            hamlet_radius: 10
            hamlet_rebuild_days: 64
            services: [
                { type: BUILDING_GRANARY, people: 60, funds: 100 },
                { type: BUILDING_JUGGLER_SCHOOL, people: 300, funds: 500 },
                { type: BUILDING_TOWN_PALACE, people: 600, funds: 300 },
                { type: BUILDING_FAMILY_MANSION, people: 700, funds: 450 },
                { type: BUILDING_POLICE_STATION, people: 900, every: 1500, funds: 600 },
                { type: BUILDING_CONSERVATORY, people: 800, funds: 800 },
                { type: BUILDING_DANCE_SCHOOL, people: 1300, funds: 900 },
            ]
        }
        beauty: {
            radius: 45
            people: 600
            funds: 500
            houses: 60
            margin: 2
            by_road: 1
            prosperity_over: 10
            days: 2
            strip: 8
            decor: [BUILDING_PLAZA, BUILDING_GARDENS]
            types: [BUILDING_LARGE_STATUE, BUILDING_MEDIUM_STATUE, BUILDING_SMALL_STATUE]
        }
        works: {
            people: 100
            unemployment: 8
            max_unfilled: 10
            funds: 200
            horizon: 4
            days: 4
            retry_days: 16
            import_stock: 400
            import_months: 4
            home_stock: 400
            home_plenty: 1200
            radius: 40
            source_radius: 100
            sail_tiles: 4
            opening_reserve: 100
            save_people: 900
            rich_funds: 1500
            guard_radius: 9
            guard_funds: 200
            docks: 3
            dock_wait: 24
            dock_room: 4
            home: [
                { resource: RESOURCE_POTTERY, people: 1200, every: 700 },
            ]
        }
        roads: {
            days: 16
            gain: 20
            funds: 200
        }
        storage: {
            days: 16
            room: 400
            granary_room: 400
            reach: 40
            funds: 100
        }
        repair: {
            days: 4
            credit: 1000
            tries: 60
        }
        supply: {
            people: 800
            food_months: 4
            food_stock: 1200
            funds: 800
            days: 8
            goods_stock: 800
            goods_funds: 1200
        }
        farming: {
            farm_people: 130
            people_ahead: 300
            max_farms: 32
            camp_farms: 4
            camp_radius: 20
            link: 30
            link_cost: 2
            days: 2
            funds: 100
            farms: [BUILDING_GRAIN_FARM, BUILDING_CHICKPEAS_FARM]
        }
    }
    plan: []
}
