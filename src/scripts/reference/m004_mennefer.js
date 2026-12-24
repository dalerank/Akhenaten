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
        labor_focus: [LABOR_CATEGORY_FOOD_PRODUCTION, LABOR_CATEGORY_GOVERNMENT, LABOR_CATEGORY_WATER_HEALTH, LABOR_CATEGORY_ENTERTAINMENT, LABOR_CATEGORY_INDUSTRY_COMMERCE, LABOR_CATEGORY_RELIGION, LABOR_CATEGORY_INFRASTRUCTURE]
        labor_focus_people: 30
        labor_focus_below: 100
        labor_focus_drop: 100
        tax_min: 14
        tax_max: 19
        tax_raise_below: 3000
        tax_lower_above: 5000
        care: {
            mood_low: 50
            mood_high: 60
            mood_spare: 80
            tax_floor: 13
            tax_step: 2
            wages_over: 8
            square_radius: 30
            square_funds: 3000
            festival_funds: 2500
            god_low: 35
            god_festival_months: 6
            god_coverage: 35
            temple_funds: 2500
            health_risk: 950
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
            request_radius: 60
            request_shortage: 10
            gift_margin: 5
            gift_savings: 200
            gift_size: 2
            gift_salary: 5
            gift_salary_funds: 500
            retry_days: 32
        }
        site: {
            shrines: {
                coverage_next_to: 4
                coverage_falloff: -1
                coverage_range: 4
                covered_from: 3
            }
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
            housing_room: 200
            housing_margin: 500
            retry_days: 16
        }
        district: {
            inner: 4
            depth: 2
            min_length: 6
            max_length: 14
            max_exits: 2
            min_lots: 145
            extra_lots: 80
            max_extra: 3
            max_districts: 4
            starts: 80
            lot_people: 5
            source_gap: 3
            farm_gap: 3
            works_gap: 8
            gate: 2
            link: 40
            water_slot: 1
            services: [
                { type: BUILDING_WATER_SUPPLY, people: 0 },
                { type: BUILDING_FIREHOUSE, people: 20 },
                { type: BUILDING_ARCHITECT_POST, people: 60 },
                { type: BUILDING_BAZAAR, people: 120, funds: 100 },
                { type: BUILDING_WATER_SUPPLY, people: 100, funds: 200 },
                { type: BUILDING_WATER_SUPPLY, people: 125, lots: 80, funds: 300 },
                { type: BUILDING_BOOTH, people: 150, funds: 300 },
                { type: BUILDING_TEMPLE_OSIRIS, god: 1, people: 200, funds: 300 },
                { type: BUILDING_SHRINE_BAST, people: 200, funds: 300 },
                { type: BUILDING_TEMPLE_PTAH, god: 1, people: 250, funds: 300 },
                { type: BUILDING_PHYSICIAN, people: 210, funds: 600 },
                { type: BUILDING_APOTHECARY, on_danger: 1 },
                { type: BUILDING_TAX_COLLECTOR, people: 200, funds: 100 },
                { type: BUILDING_COURTHOUSE, people: 280, lots: 80, funds: 400 },
                { type: BUILDING_ROADBLOCK, people: 400 },
                { type: BUILDING_BAZAAR, people: 250, lots: 80, funds: 500, after_goals: 1 },
                { type: BUILDING_BANDSTAND, people: 300, lots: 80, funds: 700, streets: [".#.", ".#.", "###"] },
                { type: BUILDING_MEDIUM_STATUE, people: 250, lots: 80, funds: 700 },
                { type: BUILDING_MEDIUM_STATUE, people: 320, lots: 80, funds: 700 },
                { type: BUILDING_SHRINE_OSIRIS, god: 1, people: 360, funds: 2500, after_goals: 1 },
            ]
        }
        town: {
            open_people: 500
            open_funds: 800
            open_after_goals: 1
            idle_people: 160
            max_unemployment: 12
            idle_funds: 900
            idle_unemployment: 30
            push_unemployment: 60
            lot_funds: 300
            rescue_first: 1
            radius: 40
            link: 30
            link_cost: 2
            max_sealed: 12
            seal_detour: 12
            guard_passages: 1
            retry_days: 16
            hamlet_days: 1
            hamlet_people: 200
            hamlet_lots: 3
            hamlet_radius: 10
            hamlet_rebuild_days: 64
            monument: {
                people: 900
                funds: 800
                open_funds: 300
                days: 4
                retry_days: 16
                radius: 30
                crew_radius: 20
                link: 30
                link_cost: 2
                types: [BUILDING_SMALL_MASTABA]
                crew: [
                    { type: BUILDING_BRICKLAYERS_GUILD, count: 1 },
                    { type: BUILDING_WORK_CAMP, count: 2 },
                ]
            }
            services: [
                { type: BUILDING_GRANARY, people: 60, funds: 100 },
                { type: BUILDING_JUGGLER_SCHOOL, people: 150, funds: 400 },
                { type: BUILDING_VILLAGE_PALACE, people: 250, funds: 300 },
                { type: BUILDING_BREWERY_WORKSHOP, people: 250, every: 1200, funds: 300 },
                { type: BUILDING_CONSERVATORY, people: 500, funds: 800 },
                { type: BUILDING_POLICE_STATION, people: 700, every: 1500, funds: 600, after_goals: 1 },
                { type: BUILDING_SCRIBAL_SCHOOL, people: 900, funds: 800, after_goals: 1 },
            ]
        }
        works: {
            people: 100
            unemployment: 3
            max_unfilled: 25
            funds: 200
            horizon: 4
            sell_stock: 100
            wait_empire: 1
            feed_exports: 1
            export_capacity: 1
            goals_first: 0
            days: 4
            retry_days: 16
            import_stock: 200
            import_months: 4
            home_stock: 400
            home_plenty: 1200
            radius: 40
            source_radius: 100
            sail_tiles: 4
            opening_reserve: 100
            save_people: 900
            rich_funds: 1500
            guard_radius: 12
            guard_funds: 200
            home: [
                { resource: RESOURCE_CLAY, people: 200, every: 1400 },
                { resource: RESOURCE_POTTERY, people: 200, every: 1400 },
            ]
            goals: [
                { resource: RESOURCE_PAPYRUS, amount: 100 },
                { resource: RESOURCE_BRICKS, amount: 100 },
            ]
            harvest: {
                walk_cost: 3
                reach: 12
                radius: 30
            }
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
            credit: 4500
            tries: 400
        }
        supply: {
            people: 600
            food_months: 4
            food_stock: 800
            funds: 2000
            days: 8
            goods_stock: 800
            goods_funds: 1200
            goods_unmade: 1
            open_funds: 600
            monument_stock: 4000
            monument_pause_below: 700
        }
        farming: {
            farm_people: 120
            people_ahead: 300
            max_farms: 24
            camp_farms: 4
            camp_radius: 20
            link: 30
            link_cost: 2
            days: 2
            funds: 100
            farms: [BUILDING_CHICKPEAS_FARM, BUILDING_BARLEY_FARM]
            shares: [3, 1]
        }
    }
    plan: []
}
