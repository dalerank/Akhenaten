[config_table]
function reference_mission(var mission : reference_mission_t) {
    with (mission) {
        seed = 1
        month_cap = 30
        blocked_days = 32
        ticks_per_day = 50
        city_stored.set([Resource.figs])
        yards_stored.set([Resource.pottery, Resource.clay])
    }
    with (mission.governor) {
        fire_cover_radius = 5
        collapse_cover_radius = 5
        place_radius = 8
    }
    with (mission.governor.site) {
        housing_room = 300
        housing_margin = 100
    }
    with (mission.governor.district) {
        inner = 4
        depth = 2
        min_length = 6
        max_length = 14
        max_exits = 2
        min_lots = 145
        extra_lots = 50
        max_extra = 1
        max_districts = 2
        starts = 80
        lot_people = 8
        source_gap = 3
        farm_gap = 3
        gate = 2
        link = 40
        services.add(building = BuildingType.water_supply, people = 0)
        services.add(building = BuildingType.firehouse, people = 20)
        services.add(building = BuildingType.architect_post, people = 60)
        services.add(building = BuildingType.booth, people = 150)
        services.add(building = BuildingType.booth, people = 200, streets = ["##", "#."])
        services.add(building = BuildingType.booth, people = 250, streets = ["##", "#."])
        services.add(building = BuildingType.temple_osiris, god = 1, people = 200)
        services.add(building = BuildingType.bazaar, people = 250)
        services.add(building = BuildingType.bazaar, people = 350)
        services.add(building = BuildingType.bazaar, people = 450)
        services.add(building = BuildingType.temple_osiris, god = 1, people = 400)
        services.add(building = BuildingType.water_supply, people = 250, lots = 80)
        services.add(building = BuildingType.roadblock, people = 300)
        services.add(building = BuildingType.firehouse, people = 400, lots = 80)
    }
    with (mission.governor.town) {
        open_people = 400
        open_funds = 300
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
        retry_days = 16
        hamlet_days = 4
        hamlet_lots = 3
        hamlet_radius = 10
        hamlet_rebuild_days = 64
        services.add(building = BuildingType.granary, people = 60)
        services.add(building = BuildingType.juggler_school, people = 150)
    }
    with (mission.governor.beauty) {
        radius = 30
        people = 300
        funds = 300
        houses = 20
        margin = 2
        by_road = 1
        days = 2
        strip = 8
        decor.set([BuildingType.gardens, BuildingType.plaza])
        types.set([BuildingType.large_statue, BuildingType.medium_statue, BuildingType.small_statue])
    }
    with (mission.governor.works) {
        people = 100
        max_unfilled = 60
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
        home.add(resource = Resource.clay, people = 100, every = 150)
        home.add(resource = Resource.pottery, people = 100, every = 150)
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
    with (mission.governor.farming) {
        farm_people = 60
        people_ahead = 300
        max_farms = 12
        camp_farms = 4
        camp_radius = 20
        link = 30
        link_cost = 2
        days = 2
        funds = 100
        farms.set([BuildingType.figs_farm])
    }
}
