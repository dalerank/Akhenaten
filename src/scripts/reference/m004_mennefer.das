[config_table]
function reference_mission(var mission : reference_mission_t) {
    with (mission) {
        seed = 1
        month_cap = 180
        blocked_days = 32
        ticks_per_day = 50
        city_stored.set([Resource.chickpeas, Resource.barley])
        yards_stored.set([Resource.figs, Resource.beer, Resource.pottery, Resource.papyrus, Resource.bricks])
    }
    with (mission.governor) {
        fire_cover_radius = 5
        collapse_cover_radius = 5
        place_radius = 8
        reclear_ruins = 1
        labor_focus.set([
            LaborCategory.food_production, LaborCategory.government, LaborCategory.water_health,
            LaborCategory.entertainment, LaborCategory.industry_commerce, LaborCategory.religion,
            LaborCategory.infrastructure
        ])
        labor_focus_people = 30
        labor_focus_below = 100
        labor_focus_drop = 100
        tax_min = 14
        tax_max = 19
        tax_raise_below = 3000
        tax_lower_above = 5000
    }
    with (mission.governor.care) {
        mood_low = 50
        mood_high = 60
        mood_spare = 80
        tax_floor = 13
        tax_step = 2
        wages_over = 8
        square_radius = 30
        square_funds = 3000
        festival_funds = 2500
        god_low = 35
        god_festival_months = 6
        god_coverage = 35
        temple_funds = 2500
        health_risk = 700
        health_people = 120
        health_credit = 1000
        health_radius = 8
        service_gap = 8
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
        gift_margin = 5
        gift_savings = 200
        gift_size = 2
        gift_salary = 5
        gift_salary_funds = 500
        god_wrath = 10
        crime_risk = 500
        crime_people = 60
        crime_radius = 12
        crime_days = 32
        crime_credit = 1000
        retry_days = 32
    }
    with (mission.governor.site) {
        housing_room = 200
        housing_margin = 500
        retry_days = 16
    }
    with (mission.governor.site.shrines) {
        coverage_next_to = 4
        coverage_falloff = -1
        coverage_range = 4
        covered_from = 3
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
    with (mission.governor.district) {
        inner = 4
        depth = 2
        min_length = 6
        max_length = 14
        max_exits = 2
        min_lots = 145
        extra_lots = 80
        max_extra = 3
        max_districts = 4
        starts = 80
        lot_people = 5
        source_gap = 3
        farm_gap = 3
        works_gap = 8
        gate = 2
        link = 40
        water_slot = 1
        services.add(building = BuildingType.water_supply, people = 0)
        services.add(building = BuildingType.firehouse, people = 20)
        services.add(building = BuildingType.architect_post, people = 60)
        services.add(building = BuildingType.bazaar, people = 120, funds = 100)
        services.add(building = BuildingType.water_supply, people = 100, funds = 200)
        services.add(building = BuildingType.water_supply, people = 125, lots = 80, funds = 300)
        services.add(building = BuildingType.booth, people = 150, funds = 300)
        services.add(building = BuildingType.temple_osiris, god = 1, people = 200, funds = 300)
        services.add(building = BuildingType.shrine_bast, people = 200, funds = 300)
        services.add(building = BuildingType.temple_ptah, god = 1, people = 250, funds = 300)
        services.add(building = BuildingType.physician, people = 210, funds = 600)
        services.add(building = BuildingType.apothecary, on_danger = 1)
        services.add(building = BuildingType.tax_collector, people = 200, funds = 100)
        services.add(building = BuildingType.courthouse, people = 280, lots = 80, funds = 400)
        services.add(building = BuildingType.roadblock, people = 400)
        services.add(building = BuildingType.bazaar, people = 250, lots = 80, funds = 500, after_goals = 1)
        services.add(
            building = BuildingType.bandstand, people = 300, lots = 80, funds = 700, streets = [".#.", ".#.", "###"]
        )
        services.add(building = BuildingType.medium_statue, people = 250, lots = 80, funds = 700)
        services.add(building = BuildingType.medium_statue, people = 320, lots = 80, funds = 700)
        services.add(building = BuildingType.shrine_osiris, god = 1, people = 360, funds = 2500, after_goals = 1)
    }
    with (mission.governor.town) {
        open_people = 900
        open_funds = 800
        idle_people = 160
        max_unemployment = 8
        idle_funds = 0
        idle_unemployment = 30
        push_unemployment = 0
        lot_funds = 300
        rescue_first = 1
        radius = 40
        link = 30
        link_cost = 2
        max_sealed = 12
        seal_detour = 12
        guard_passages = 1
        retry_days = 16
        hamlet_days = 1
        hamlet_people = 200
        hamlet_lots = 3
        hamlet_radius = 10
        hamlet_rebuild_days = 64
        services.add(building = BuildingType.granary, people = 60, funds = 100)
        services.add(building = BuildingType.juggler_school, people = 150, funds = 400)
        services.add(building = BuildingType.village_palace, people = 250, funds = 300)
        services.add(building = BuildingType.brewery_workshop, people = 250, every = 1200, funds = 300)
        services.add(building = BuildingType.conservatory, people = 500, funds = 800)
        services.add(building = BuildingType.scribal_school, people = 900, funds = 800, after_goals = 1)
    }
    with (mission.governor.town.shed) {
        unemployment = 12
        patience = 32
        days = 2
        people = 110
        level = 1
        reach = 3
        neighbours = 3
    }
    with (mission.governor.town.monument) {
        people = 900
        funds = 800
        open_funds = 300
        days = 4
        retry_days = 16
        radius = 30
        crew_radius = 20
        link = 30
        link_cost = 2
        types.set([BuildingType.small_mastaba])
        crew.add(building = BuildingType.bricklayers_guild, count = 1)
        crew.add(building = BuildingType.work_camp, count = 2)
    }
    with (mission.governor.works) {
        people = 100
        unemployment = 3
        max_unfilled = 25
        funds = 200
        horizon = 4
        sell_stock = 100
        wait_empire = 1
        feed_exports = 1
        export_capacity = 1
        goals_first = 0
        days = 4
        retry_days = 16
        import_stock = 200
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
        home.add(resource = Resource.clay, people = 200, every = 1400)
        home.add(resource = Resource.pottery, people = 200, every = 1400)
        goals.add(resource = Resource.papyrus, amount = 100)
        goals.add(resource = Resource.bricks, amount = 100)
    }
    with (mission.governor.works.exports) {
        horizon = 4
        credit = 800
        payback = 12
        settle_months = 2
        months = 4
        waiting = 30
        staffed = 75
        pile = 25
        idle = 8
    }
    with (mission.governor.works.harvest) {
        walk_cost = 3
        reach = 12
        radius = 30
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
        food_stock = 800
        funds = 2000
        days = 8
        goods_stock = 800
        goods_funds = 1200
        goods_unmade = 1
        open_funds = 600
        monument_stock = 4000
        monument_reserve = 200
    }
    with (mission.governor.farming) {
        farm_people = 120
        people_ahead = 300
        max_farms = 24
        camp_farms = 4
        camp_radius = 20
        link = 30
        link_cost = 2
        days = 2
        funds = 100
        farms.set([BuildingType.chickpeas_farm, BuildingType.barley_farm])
        shares.set([3, 1])
    }
}
