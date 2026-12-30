[config_table]
function reference_mission(var mission : reference_mission_t) {
    with (mission) {
        seed = 1
        month_cap = 60
        blocked_days = 32
        ticks_per_day = 50
        city_stored.set([Resource.gamemeat, Resource.chickpeas])
        yards_stored.set([Resource.copper, Resource.gems, Resource.pottery])
    }
    with (mission.governor) {
        fire_cover_radius = 5
        collapse_cover_radius = 5
        place_radius = 8
        labor_focus.set([LaborCategory.industry_commerce])
        labor_focus_people = 50
        labor_focus_below = 100
        labor_focus_drop = 100
        defend_min_morale = 30
        retarget_distance = 3
    }
    with (mission.governor.army) {
        lead_months = 12
        strength = 150
        funds = 300
        radius = 12
        reach = 12
        days = 4
        retry_days = 16
        clearance = 3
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
        wages_over = 10
        request_funds = 500
        request_margin = 2
        request_radius = 16
        request_shortage = 30
        gift_margin = 5
        gift_savings = 220
        gift_size = 2
        gift_salary = 8
        gift_salary_funds = 800
        health_risk = 100
        health_radius = 8
        health_days = 8
        malaria_months = 12
        malaria_months_near = 4
        malaria_people = 60
        malaria_reach = 5
        malaria_grace_days = 64
        malaria_healers = 2
        retry_days = 32
    }
    with (mission.governor.site) {
        housing_room = 300
        housing_margin = 100
        food_reach = 12
        food_months = 2
        food_days = 16
        food_people = 300
        retry_days = 16
        food_sources.set([BuildingType.hunting_lodge])
        prey_per_lodge = 3
        road_reach = 40
    }
    with (mission.governor.income) {
        funds = 8000
        people = 400
        days = 16
        sources.set([BuildingType.gold_mine])
    }
    with (mission.governor.district) {
        inner = 4
        depth = 2
        min_length = 6
        max_length = 14
        max_exits = 2
        min_lots = 145
        extra_lots = 50
        max_extra = 2
        max_districts = 3
        starts = 80
        lot_people = 8
        source_gap = 3
        farm_gap = 3
        gate = 2
        link = 40
        water_slot = 1
        services.add(building = BuildingType.water_supply, people = 0)
        services.add(building = BuildingType.water_supply, people = 0)
        services.add(building = BuildingType.firehouse, people = 20)
        services.add(building = BuildingType.architect_post, people = 60)
        services.add(building = BuildingType.bazaar, people = 100)
        services.add(building = BuildingType.water_supply, people = 100)
        services.add(building = BuildingType.booth, people = 150)
        services.add(building = BuildingType.temple_osiris, god = 1, people = 150)
        services.add(building = BuildingType.booth, people = 200, streets = ["##", "#."])
        services.add(building = BuildingType.bazaar, people = 250)
        services.add(building = BuildingType.booth, people = 250, streets = ["##", "#."])
        services.add(building = BuildingType.physician, people = 150)
        services.add(building = BuildingType.temple_osiris, god = 1, people = 350)
        services.add(building = BuildingType.bazaar, people = 350)
        services.add(building = BuildingType.water_supply, people = 250, lots = 80)
        services.add(building = BuildingType.bandstand, people = 400, streets = [".#.", ".#.", "###"])
        services.add(building = BuildingType.roadblock, people = 300)
        services.add(building = BuildingType.firehouse, people = 400, lots = 80)
        services.add(building = BuildingType.police_station, people = 500)
        services.add(building = BuildingType.bazaar, people = 450, lots = 80)
        services.add(building = BuildingType.physician, people = 600, lots = 80)
    }
    with (mission.governor.town) {
        open_people = 300
        open_funds = 500
        idle_people = 160
        max_unemployment = 20
        idle_funds = 1500
        idle_unemployment = 25
        push_unemployment = 40
        lot_funds = 250
        rescue_first = 1
        radius = 40
        link = 30
        link_cost = 2
        max_sealed = 12
        seal_detour = 12
        retry_days = 16
        hamlet_days = 4
        hamlet_lots = 3
        hamlet_radius = 10
        hamlet_rebuild_days = 64
        services.add(building = BuildingType.village_palace, people = 0)
        services.add(building = BuildingType.tax_collector, people = 60)
        services.add(building = BuildingType.granary, people = 60)
        services.add(building = BuildingType.juggler_school, people = 150)
        services.add(building = BuildingType.tax_collector, people = 600, every = 600)
        services.add(building = BuildingType.conservatory, people = 400)
        services.add(building = BuildingType.personal_mansion, people = 300)
    }
    with (mission.governor.beauty) {
        radius = 30
        people = 300
        funds = 600
        houses = 20
        margin = 2
        by_road = 1
        prosperity_over = 10
        days = 2
        strip = 8
        decor.set([BuildingType.gardens, BuildingType.plaza])
        types.set([BuildingType.large_statue, BuildingType.medium_statue, BuildingType.small_statue])
    }
    with (mission.governor.works) {
        people = 60
        max_unfilled = 120
        funds = 100
        horizon = 4
        days = 2
        retry_days = 16
        home_stock = 400
        home_plenty = 1200
        radius = 40
        source_radius = 100
        guard_radius = 9
        guard_funds = 100
        home.add(resource = Resource.clay, people = 400, every = 400)
        home.add(resource = Resource.pottery, people = 400, every = 400)
    }
    with (mission.governor.supply) {
        people = 50
        food_months = 12
        food_stock = 800
        funds = 200
        days = 8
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
}
