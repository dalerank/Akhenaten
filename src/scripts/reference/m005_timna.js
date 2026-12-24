log_info("akhenaten: reference m005 timna started")

reference_mission5 {
    seed: 1
    month_cap: 60
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_GAMEMEAT, RESOURCE_CHICKPEAS]
    yards_stored: [RESOURCE_COPPER, RESOURCE_GEMS, RESOURCE_POTTERY]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        labor_focus: [LABOR_CATEGORY_INDUSTRY_COMMERCE]
        labor_focus_people: 50
        labor_focus_below: 100
        labor_focus_drop: 100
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
        care: {
            mood_low: 62
            mood_high: 70
            mood_spare: 85
            tax_floor: 5
            tax_step: 2
            wages_over: 10
            request_funds: 500
            request_margin: 2
            request_radius: 16
            request_shortage: 30
            gift_margin: 5
            gift_savings: 220
            gift_size: 2
            gift_salary: 8
            gift_salary_funds: 800
            health_risk: 100
            health_radius: 8
            health_days: 8
            malaria_months: 12
            malaria_months_near: 4
            malaria_people: 60
            malaria_reach: 5
            malaria_grace_days: 64
            malaria_healers: 2
            retry_days: 32
        }
        site: {
            housing_room: 300
            housing_margin: 100
            food_reach: 12
            food_months: 2
            food_days: 16
            food_people: 300
            retry_days: 16
            food_sources: [BUILDING_HUNTING_LODGE]
            prey_per_lodge: 3
            road_reach: 40
        }
        income: {
            funds: 8000
            people: 400
            days: 16
            sources: [BUILDING_GOLD_MINE]
        }
        district: {
            inner: 4
            depth: 2
            min_length: 6
            max_length: 14
            max_exits: 2
            min_lots: 145
            extra_lots: 50
            max_extra: 2
            max_districts: 3
            starts: 80
            lot_people: 8
            source_gap: 3
            farm_gap: 3
            gate: 2
            link: 40
            water_slot: 1
            services: [
                { type: BUILDING_WATER_SUPPLY, people: 0 },
                { type: BUILDING_WATER_SUPPLY, people: 0 },
                { type: BUILDING_FIREHOUSE, people: 20 },
                { type: BUILDING_ARCHITECT_POST, people: 60 },
                { type: BUILDING_BAZAAR, people: 100 },
                { type: BUILDING_WATER_SUPPLY, people: 100 },
                { type: BUILDING_BOOTH, people: 150 },
                { type: BUILDING_TEMPLE_OSIRIS, god: 1, people: 150 },
                { type: BUILDING_BOOTH, people: 200, streets: ["##", "#."] },
                { type: BUILDING_BAZAAR, people: 250 },
                { type: BUILDING_BOOTH, people: 250, streets: ["##", "#."] },
                { type: BUILDING_PHYSICIAN, people: 150 },
                { type: BUILDING_TEMPLE_OSIRIS, god: 1, people: 350 },
                { type: BUILDING_BAZAAR, people: 350 },
                { type: BUILDING_WATER_SUPPLY, people: 250, lots: 80 },
                { type: BUILDING_BANDSTAND, people: 400, streets: [".#.", ".#.", "###"] },
                { type: BUILDING_ROADBLOCK, people: 300 },
                { type: BUILDING_FIREHOUSE, people: 400, lots: 80 },
                { type: BUILDING_POLICE_STATION, people: 500 },
                { type: BUILDING_BAZAAR, people: 450, lots: 80 },
                { type: BUILDING_PHYSICIAN, people: 600, lots: 80 },
            ]
        }
        town: {
            open_people: 300
            open_funds: 500
            idle_people: 160
            max_unemployment: 20
            idle_funds: 1500
            idle_unemployment: 25
            push_unemployment: 40
            lot_funds: 250
            rescue_first: 1
            radius: 40
            link: 30
            link_cost: 2
            max_sealed: 12
            seal_detour: 12
            retry_days: 16
            hamlet_days: 4
            hamlet_lots: 3
            hamlet_radius: 10
            hamlet_rebuild_days: 64
            services: [
                { type: BUILDING_VILLAGE_PALACE, people: 0 },
                { type: BUILDING_TAX_COLLECTOR, people: 60 },
                { type: BUILDING_GRANARY, people: 60 },
                { type: BUILDING_JUGGLER_SCHOOL, people: 150 },
                { type: BUILDING_TAX_COLLECTOR, people: 600, every: 600 },
                { type: BUILDING_CONSERVATORY, people: 400 },
                { type: BUILDING_PERSONAL_MANSION, people: 300 },
            ]
        }
        beauty: {
            radius: 30
            people: 300
            funds: 600
            houses: 20
            margin: 2
            by_road: 1
            prosperity_over: 10
            days: 2
            strip: 8
            decor: [BUILDING_GARDENS, BUILDING_PLAZA]
            types: [BUILDING_LARGE_STATUE, BUILDING_MEDIUM_STATUE, BUILDING_SMALL_STATUE]
        }
        works: {
            people: 60
            max_unfilled: 120
            funds: 100
            horizon: 4
            days: 2
            retry_days: 16
            home_stock: 400
            home_plenty: 1200
            radius: 40
            source_radius: 100
            guard_radius: 9
            guard_funds: 100
            home: [
                { resource: RESOURCE_CLAY, people: 400, every: 400 },
                { resource: RESOURCE_POTTERY, people: 400, every: 400 },
            ]
        }
        supply: {
            people: 50
            food_months: 12
            food_stock: 800
            funds: 200
            days: 8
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
    }
    plan: []
}
