[config_table]
function reference_mission(var mission : reference_mission_t) {
    with (mission) {
        seed = 1
        month_cap = 240
        blocked_days = 32
        ticks_per_day = 50
        city_stored.set([Resource.grain, Resource.chickpeas, Resource.lettuce, Resource.fish])
        yards_stored.set([Resource.gems, Resource.granite, Resource.sandstone, Resource.papyrus, Resource.pottery])
    }
    with (mission.governor) {
        fire_cover_radius = 5
        collapse_cover_radius = 5
        place_radius = 8
        import_pause_below = 200
        import_resume_above = 600
        keep_food_imports = 1
        tax_min = 7
        tax_max = 10
        tax_raise_below = 1500
        tax_lower_above = 5000
    }
    with (mission.governor.care) {
        mood_low = 62
        mood_high = 70
        mood_spare = 85
        tax_floor = 5
        tax_step = 2
        wages_over = 8
        square_radius = 30
        square_funds = 1200
        festival_funds = 1000
        god_low = 35
        god_festival_months = 6
        god_coverage = 60
        temple_funds = 900
        health_risk = 250
        health_radius = 8
        health_days = 8
        malaria_months = 12
        malaria_months_near = 4
        malaria_people = 60
        malaria_reach = 5
        malaria_grace_days = 64
        malaria_healers = 2
        request_funds = 500
        request_margin = 2
        request_radius = 16
        request_shortage = 10
        gift_margin = 15
        gift_savings = 220
        gift_size = 2
        retry_days = 32
    }
    with (mission.governor.site) {
        housing_room = 100
        housing_margin = 400
    }
    with (mission.governor.site.architects) {
        by_coverage = 1
        risk_budget = 400
        min_risk = 6
        cluster_reach = 4
        place_radius = 4
        tries = 3
        grace_days = 30
        retry_days = 120
    }
    with (mission.governor.site.shrines) {
        coverage_next_to = 4
        coverage_falloff = -1
        coverage_range = 4
        covered_from = 3
    }
    with (mission.governor.crossing) {
        land_per_100 = 30
        max_road = 20
        tries = 20
        guard_people = 60
        sources = 1
        source_funds = 300
    }
    with (mission.governor.district) {
        inner = 4
        depth = 2
        min_length = 6
        max_length = 14
        max_exits = 2
        min_lots = 145
        extra_lots = 50
        max_extra = 3
        max_districts = 6
        starts = 80
        lot_people = 8
        source_gap = 3
        farm_gap = 3
        works_gap = 8
        gate = 2
        link = 40
        sources.set([
            BuildingType.gemstone_mine, BuildingType.granite_quarry, BuildingType.sandstone_quarry,
            BuildingType.limestone_quarry, BuildingType.stone_quarry
        ])
        services.add(building = BuildingType.water_supply, people = 0)
        services.add(building = BuildingType.firehouse, people = 20)
        services.add(building = BuildingType.architect_post, people = 60)
        services.add(building = BuildingType.bazaar, people = 120, funds = 100)
        services.add(building = BuildingType.water_supply, people = 250, lots = 80, funds = 300)
        services.add(building = BuildingType.temple_osiris, god = 1, people = 200, funds = 300)
        services.add(building = BuildingType.temple_ptah, god = 1, people = 350, funds = 300)
        services.add(building = BuildingType.booth, people = 300, funds = 500)
        services.add(building = BuildingType.firehouse, people = 400, lots = 80, funds = 300)
        services.add(building = BuildingType.physician, people = 350, funds = 600)
        services.add(building = BuildingType.roadblock, people = 400)
        services.add(building = BuildingType.bazaar, people = 500, lots = 80, funds = 500)
        services.add(building = BuildingType.physician, people = 500, lots = 80, funds = 600)
        services.add(building = BuildingType.dentist, people = 600, funds = 900)
        services.add(building = BuildingType.tax_collector, people = 450, funds = 100)
        services.add(
            building = BuildingType.bandstand, people = 600, lots = 80, funds = 800, streets = [".#.", ".#.", "###"]
        )
        services.add(
            building = BuildingType.pavillion, people = 700, lots = 80, funds = 1000,
            streets = ["..#.", "..#.", "..#.", "####"]
        )
        services.add(building = BuildingType.medium_statue, people = 700, lots = 80, funds = 1500)
        services.add(building = BuildingType.medium_statue, people = 700, lots = 80, funds = 1500)
        services.add(building = BuildingType.shrine_osiris, god = 1, people = 600, funds = 1200)
        services.add(building = BuildingType.shrine_osiris, god = 1, people = 700, funds = 1200)
        services.add(building = BuildingType.shrine_osiris, god = 1, people = 800, funds = 1200)
    }
    with (mission.governor.town) {
        open_people = 500
        open_funds = 800
        idle_people = 160
        max_unemployment = 12
        idle_funds = 900
        idle_unemployment = 30
        push_unemployment = 60
        lot_funds = 250
        rescue_first = 1
        radius = 40
        link = 30
        link_cost = 2
        max_sealed = 12
        seal_detour = 12
        lane_step = 7
        retry_days = 16
        hamlet_days = 4
        hamlet_lots = 3
        hamlet_radius = 10
        hamlet_rebuild_days = 64
        services.add(building = BuildingType.granary, people = 60, funds = 100)
        services.add(building = BuildingType.juggler_school, people = 300, funds = 500)
        services.add(building = BuildingType.town_palace, people = 600, funds = 300)
        services.add(building = BuildingType.family_mansion, people = 700, funds = 450)
        services.add(building = BuildingType.police_station, people = 900, every = 1500, funds = 600)
        services.add(building = BuildingType.conservatory, people = 800, funds = 800)
        services.add(building = BuildingType.dance_school, people = 1300, funds = 900)
    }
    with (mission.governor.beauty) {
        radius = 45
        people = 600
        funds = 500
        houses = 60
        margin = 2
        by_road = 1
        prosperity_over = 10
        days = 2
        strip = 8
        decor.set([BuildingType.plaza, BuildingType.gardens])
        types.set([BuildingType.large_statue, BuildingType.medium_statue, BuildingType.small_statue])
    }
    with (mission.governor.works) {
        people = 100
        unemployment = 8
        max_unfilled = 10
        funds = 200
        horizon = 4
        days = 4
        retry_days = 16
        import_stock = 400
        import_months = 4
        home_stock = 400
        home_plenty = 1200
        radius = 40
        source_radius = 100
        sail_tiles = 4
        opening_reserve = 100
        save_people = 900
        rich_funds = 1500
        guard_radius = 9
        guard_funds = 200
        docks = 3
        dock_wait = 24
        dock_room = 4
        home.add(resource = Resource.pottery, people = 1200, every = 700)
    }
    with (mission.governor.roads) {
        days = 16
        gain = 20
        funds = 200
    }
    with (mission.governor.storage) {
        days = 16
        room = 400
        granary_room = 400
        reach = 40
        funds = 100
    }
    with (mission.governor.repair) {
        days = 4
        credit = 1000
        tries = 60
    }
    with (mission.governor.supply) {
        people = 800
        food_months = 4
        food_stock = 1200
        funds = 800
        days = 8
        goods_stock = 800
        goods_funds = 1200
    }
    with (mission.governor.farming) {
        farm_people = 130
        people_ahead = 300
        max_farms = 32
        camp_farms = 4
        camp_radius = 20
        link = 30
        link_cost = 2
        days = 2
        funds = 100
        farms.set([BuildingType.grain_farm, BuildingType.chickpeas_farm])
    }
}
