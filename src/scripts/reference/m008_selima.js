log_info("akhenaten: reference m008 selima started")

reference_mission8 {
    seed: 1
    month_cap: 130
    blocked_days: 64
    ticks_per_day: 50
    city_stored: [RESOURCE_GAMEMEAT, RESOURCE_FISH, RESOURCE_CHICKPEAS]
    yards_stored: [RESOURCE_TIMBER, RESOURCE_REEDS, RESOURCE_PAPYRUS, RESOURCE_LUXURY_GOODS]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        reclear_ruins: 1
        defend_city: 1
        labor_focus: [LABOR_CATEGORY_WATER_HEALTH, LABOR_CATEGORY_FOOD_PRODUCTION]
        labor_focus_people: 300
        labor_focus_below: 100
        labor_focus_drop: 100
        defend_min_morale: 30
        retarget_distance: 3
        army: {
            lead_months: 12
            strength: 150
            funds: 300
            radius: 24
            reach: 8
            days: 4
            retry_days: 16
            clearance: 3
            link: 30
            link_cost: 2
            weapons: 10
            forts: [BUILDING_FORT_ARCHERS, BUILDING_FORT_INFANTRY]
        }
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
            health_risk: 400
            health_radius: 8
            health_days: 16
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
            shrines: {
                coverage_next_to: 4
                coverage_falloff: -1
                coverage_range: 4
                covered_from: 3
            }
            housing_room: 400
            housing_margin: 1000
            food_reach: 12
            food_months: 2
            food_days: 16
            food_people: 300
            retry_days: 16
            food_sources: [BUILDING_HUNTING_LODGE]
            prey_per_lodge: 2
            road_reach: 40
        }
        district: {
            inner: 4
            depth: 2
            min_length: 6
            max_length: 8
            max_exits: 2
            min_lots: 66
            extra_lots: 45
            max_extra: 4
            max_districts: 12
            starts: 80
            lot_people: 3
            source_gap: 3
            farm_gap: 3
            works_gap: 8
            gate: 2
            link: 40
            water_slot: 1
            sources: [BUILDING_GEMSTONE_MINE, BUILDING_GRANITE_QUARRY, BUILDING_SANDSTONE_QUARRY, BUILDING_LIMESTONE_QUARRY,
                      BUILDING_STONE_QUARRY]
            services: [
                { type: BUILDING_WATER_SUPPLY, people: 0 },
                { type: BUILDING_FIREHOUSE, people: 20 },
                { type: BUILDING_ARCHITECT_POST, people: 60 },
                { type: BUILDING_BAZAAR, people: 120, funds: 100 },
                { type: BUILDING_WATER_SUPPLY, people: 100, funds: 200 },
                { type: BUILDING_WATER_SUPPLY, people: 125, lots: 50, funds: 300 },
                { type: BUILDING_TEMPLE_OSIRIS, god: 1, people: 200, funds: 300 },
                { type: BUILDING_TEMPLE_PTAH, god: 1, people: 210, funds: 300 },
                { type: BUILDING_BOOTH, people: 180, funds: 500 },
                { type: BUILDING_FIREHOUSE, people: 200, lots: 50, funds: 300 },
                { type: BUILDING_PHYSICIAN, people: 210, funds: 600 },
                { type: BUILDING_ROADBLOCK, people: 400 },
                { type: BUILDING_BAZAAR, people: 250, lots: 50, funds: 500 },
                { type: BUILDING_PHYSICIAN, people: 250, lots: 50, funds: 600 },
                { type: BUILDING_DENTIST, people: 360, funds: 900 },
                { type: BUILDING_TAX_COLLECTOR, people: 250, funds: 100 },
                { type: BUILDING_BANDSTAND, people: 300, lots: 50, funds: 800, streets: [".#.", ".#.", "###"] },
                { type: BUILDING_PAVILLION, people: 350, lots: 50, funds: 1000, streets: ["..#.", "..#.", "..#.", "####"] },
                { type: BUILDING_MEDIUM_STATUE, people: 350, lots: 50, funds: 1000 },
                { type: BUILDING_MEDIUM_STATUE, people: 350, lots: 50, funds: 1000 },
                { type: BUILDING_SHRINE_OSIRIS, god: 1, people: 360, funds: 1000 },
                { type: BUILDING_SHRINE_OSIRIS, god: 1, people: 420, funds: 1000 },
                { type: BUILDING_SHRINE_OSIRIS, god: 1, people: 480, funds: 1000 },
            ]
        }
        town: {
            open_people: 150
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
            hamlet_lots: 1
            hamlet_radius: 10
            hamlet_rebuild_days: 64
            services: [
                { type: BUILDING_GRANARY, people: 60, funds: 100 },
                { type: BUILDING_JUGGLER_SCHOOL, people: 300, funds: 500 },
                { type: BUILDING_VILLAGE_PALACE, people: 60, funds: 300 },
                { type: BUILDING_PERSONAL_MANSION, people: 700, funds: 450 },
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
            unemployment: 3
            max_unfilled: 25
            funds: 200
            horizon: 4
            export_capacity: 1
            sell_stock: 200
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
                { resource: RESOURCE_LUXURY_GOODS, people: 300 },
                { resource: RESOURCE_FISH, people: 250 },
                { resource: RESOURCE_POTTERY, people: 900, every: 700 },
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
            people: 250
            food_months: 4
            food_stock: 3000
            funds: 300
            days: 8
            goods_stock: 400
            goods_funds: 1500
            open_funds: 600
        }
    }
    plan: []
}
