[config_table]
function reference_mission(var mission : reference_mission_t) {
    with (mission) {
        seed = 1
        month_cap = 240
        blocked_days = 64
        ticks_per_day = 50
        city_stored.set([Resource.chickpeas, Resource.figs, Resource.fish])
        yards_stored.set([Resource.bricks, Resource.pottery, Resource.beer, Resource.clay])
    }
    with (mission.governor) {
        fire_cover_radius = 5
        collapse_cover_radius = 5
        place_radius = 8
        reclear_ruins = 1
        defend_city = 1
        labor_focus.set([
            LaborCategory.food_production, LaborCategory.military, LaborCategory.government, LaborCategory.water_health,
            LaborCategory.religion, LaborCategory.infrastructure, LaborCategory.industry_commerce
        ])
        labor_focus_people = 30
        labor_focus_below = 100
        labor_focus_drop = 100
        defend_min_morale = 30
        retarget_distance = 3
        tax_min = 7
        tax_max = 10
        tax_raise_below = 1500
        tax_lower_above = 5000
    }
    with (mission.governor.income) {
        funds = 10000
        people = 60
        days = 6
        palace_radius = 26
        sources.set([BuildingType.gold_mine])
    }
    with (mission.governor.army) {
        lead_months = 18
        strength = 150
        funds = 0
        radius = 45
        reach = 6
        days = 4
        retry_days = 16
        clearance = 0
        link = 30
        link_cost = 2
        weapons = 10
        forts.set([BuildingType.fort_archers, BuildingType.fort_infantry])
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
        god_coverage = 35
        temple_funds = 2500
        health_risk = 800
        health_radius = 8
        health_days = 16
        malaria_months = 12
        malaria_months_near = 4
        malaria_people = 60
        malaria_reach = 5
        malaria_grace_days = 64
        malaria_healers = 2
        request_funds = 500
        request_margin = 2
        request_radius = 60
        request_shortage = 10
        gift_margin = 15
        gift_savings = 220
        gift_size = 2
        gift_salary = 8
        gift_salary_funds = 800
        retry_days = 32
    }
    with (mission.governor.site) {
        housing_room = 400
        housing_margin = 1000
        retry_days = 16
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
        max_length = 8
        max_exits = 2
        min_lots = 66
        extra_lots = 45
        max_extra = 4
        max_districts = 12
        starts = 80
        lot_people = 3
        source_gap = 3
        farm_gap = 3
        works_gap = 8
        gate = 2
        link = 40
        water_slot = 1
        sources.set([BuildingType.gold_mine])
        services.add(building = BuildingType.water_supply, people = 0)
        services.add(building = BuildingType.firehouse, people = 20)
        services.add(building = BuildingType.architect_post, people = 60)
        services.add(building = BuildingType.bazaar, people = 120, funds = 100)
        services.add(building = BuildingType.water_supply, people = 100, funds = 200)
        services.add(building = BuildingType.water_supply, people = 125, lots = 50, funds = 300)
        services.add(building = BuildingType.temple_osiris, god = 1, people = 200, funds = 300)
        services.add(building = BuildingType.temple_ptah, god = 1, people = 210, funds = 300)
        services.add(building = BuildingType.booth, people = 180, funds = 500)
        services.add(building = BuildingType.firehouse, people = 200, lots = 50, funds = 300)
        services.add(building = BuildingType.physician, people = 210, funds = 600)
        services.add(building = BuildingType.roadblock, people = 400)
        services.add(building = BuildingType.bazaar, people = 250, lots = 50, funds = 500)
        services.add(building = BuildingType.tax_collector, people = 200, funds = 100)
        services.add(
            building = BuildingType.bandstand, people = 300, lots = 50, funds = 2500, streets = [".#.", ".#.", "###"]
        )
        services.add(
            building = BuildingType.pavillion, people = 350, lots = 50, funds = 3000,
            streets = ["..#.", "..#.", "..#.", "####"]
        )
        services.add(building = BuildingType.medium_statue, people = 350, lots = 50, funds = 4000)
        services.add(building = BuildingType.medium_statue, people = 350, lots = 50, funds = 4000)
        services.add(building = BuildingType.shrine_osiris, god = 1, people = 360, funds = 4000)
        services.add(building = BuildingType.shrine_osiris, god = 1, people = 420, funds = 4000)
        services.add(building = BuildingType.shrine_osiris, god = 1, people = 480, funds = 4000)
    }
    with (mission.governor.town) {
        open_people = 150
        open_funds = 800
        idle_people = 160
        max_unemployment = 12
        idle_funds = 900
        idle_unemployment = 30
        push_unemployment = 60
        lot_funds = 500
        rescue_first = 1
        radius = 40
        link = 30
        link_cost = 2
        max_sealed = 12
        seal_detour = 12
        lane_step = 7
        retry_days = 16
        hamlet_days = 1
        hamlet_people = 200
        hamlet_lots = 3
        hamlet_radius = 10
        hamlet_rebuild_days = 64
        services.add(building = BuildingType.granary, people = 60, funds = 100)
        services.add(building = BuildingType.juggler_school, people = 300, funds = 500)
        services.add(building = BuildingType.personal_mansion, people = 700, funds = 450)
        services.add(building = BuildingType.police_station, people = 900, every = 1500, funds = 600)
        services.add(building = BuildingType.conservatory, people = 800, funds = 800)
        services.add(building = BuildingType.dance_school, people = 1300, funds = 900)
    }
    with (mission.governor.town.monument) {
        people = 600
        funds = 1000
        open_funds = 600
        days = 4
        retry_days = 16
        radius = 30
        crew_radius = 20
        link = 30
        link_cost = 2
        types.set([BuildingType.medium_mastaba])
        crew.add(building = BuildingType.bricklayers_guild, count = 1)
        crew.add(building = BuildingType.work_camp, count = 2)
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
        unemployment = 3
        max_unfilled = 25
        funds = 200
        horizon = 4
        sell_stock = 200
        feed_exports = 1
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
        guard_radius = 12
        guard_funds = 200
        docks = 3
        dock_wait = 24
        dock_room = 4
        home.add(resource = Resource.chickpeas, people = 500)
        home.add(resource = Resource.clay, people = 400, every = 700)
        home.add(resource = Resource.pottery, people = 400, every = 700)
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
        credit = 4500
        tries = 400
    }
    with (mission.governor.supply) {
        people = 600
        food_months = 4
        food_stock = 3000
        funds = 300
        days = 8
        goods_stock = 1200
        goods_funds = 1200
        goods_unmade = 1
        open_funds = 600
        monument_stock = 6000
        monument_pause_below = 200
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
        farms.set([BuildingType.chickpeas_farm])
    }
}
