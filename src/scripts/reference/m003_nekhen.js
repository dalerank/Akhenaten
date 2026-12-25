log_info("akhenaten: reference m003 nekhen started")

reference_mission3 {
    seed: 1
    month_cap: 36
    blocked_days: 32
    ticks_per_day: 50
    city_stored: [RESOURCE_GRAIN, RESOURCE_BARLEY]
    yards_stored: [RESOURCE_BEER, RESOURCE_POTTERY, RESOURCE_CLAY, RESOURCE_BARLEY]
    governor: {
        fire_cover_radius: 5
        collapse_cover_radius: 5
        place_radius: 8
        site: {
            architects: {
                by_coverage: 1
                risk_budget: 400
                min_risk: 6
                cluster_reach: 4
                place_radius: 4
                tries: 3
                grace_days: 30
            }
            shrines: {
                coverage_next_to: 4
                coverage_falloff: -1
                coverage_range: 4
                covered_from: 3
            }
            housing_room: 200
            housing_margin: 50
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
            lot_people: 6
            source_gap: 3
            farm_gap: 3
            gate: 2
            link: 40
            services: [
                { type: BUILDING_WATER_SUPPLY, people: 0 },
                { type: BUILDING_WATER_SUPPLY, people: 0 },
                { type: BUILDING_FIREHOUSE, people: 20 },
                { type: BUILDING_ARCHITECT_POST, people: 60 },
                { type: BUILDING_WATER_SUPPLY, people: 100 },
                { type: BUILDING_BOOTH, people: 150 },
                { type: BUILDING_BOOTH, people: 200, streets: ["##", "#."] },
                { type: BUILDING_BOOTH, people: 250, streets: ["##", "#."] },
                { type: BUILDING_TEMPLE_OSIRIS, god: 1, people: 200 },
                { type: BUILDING_BAZAAR, people: 250 },
                { type: BUILDING_BAZAAR, people: 350 },
                { type: BUILDING_SHRINE_BAST, people: 200 },
                { type: BUILDING_PHYSICIAN, people: 300 },
                { type: BUILDING_TEMPLE_OSIRIS, god: 1, people: 350 },
                { type: BUILDING_WATER_SUPPLY, people: 250, lots: 80 },
                { type: BUILDING_BANDSTAND, people: 400, streets: [".#.", ".#.", "###"] },
                { type: BUILDING_ROADBLOCK, people: 300 },
                { type: BUILDING_FIREHOUSE, people: 400, lots: 80 },
                { type: BUILDING_POLICE_STATION, people: 400 },
                { type: BUILDING_BAZAAR, people: 450, lots: 80 },
            ]
        }
        town: {
            open_people: 400
            open_funds: 300
            idle_people: 160
            max_unemployment: 5
            idle_funds: 0
            idle_unemployment: 30
            push_unemployment: 5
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
                { type: BUILDING_GRANARY, people: 60 },
                { type: BUILDING_JUGGLER_SCHOOL, people: 150 },
                { type: BUILDING_BREWERY_WORKSHOP, people: 150, every: 200 },
                { type: BUILDING_CONSERVATORY, people: 350 },
                { type: BUILDING_VILLAGE_PALACE, people: 500 },
                { type: BUILDING_TAX_COLLECTOR, people: 0 },
            ]
        }
        beauty: {
            radius: 30
            people: 300
            funds: 300
            houses: 20
            margin: 2
            by_road: 1
            days: 2
            strip: 8
            decor: [BUILDING_GARDENS, BUILDING_PLAZA]
            types: [BUILDING_LARGE_STATUE, BUILDING_MEDIUM_STATUE, BUILDING_SMALL_STATUE]
        }
        works: {
            people: 100
            max_unfilled: 60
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
                { resource: RESOURCE_CLAY, people: 150, every: 300 },
                { resource: RESOURCE_POTTERY, people: 150, every: 300 },
            ]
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
        farming: {
            farm_people: 80
            people_ahead: 300
            max_farms: 12
            camp_farms: 4
            camp_radius: 20
            link: 30
            link_cost: 2
            days: 2
            funds: 100
            farms: [BUILDING_GRAIN_FARM, BUILDING_BARLEY_FARM]
            shares: [2, 1]
        }
    }
    plan: []
}
