module m_052_actium

require mission_base

// Mission 52 — Actium, "Antony and Cleopatra". Rank 10 (Pharaoh).
//
// - ok, refused, late and defeat are the first number of an event row.
// - The invasions of the event rows 12 and 17 never run, the raids with the same ids do their work.
// - The wharf for warships follows the briefing, the original does not allow it.
// - The campaign ends here.
[mission(id = 52)]
struct Actium : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Actium"
        m.map_file = "data/maps/m_052_actium.map"
        m.briefing_speech = "Voice/Mission/C52_mission.mp3"
        m.victory_speech = "Voice/Mission/C52_victory.mp3"
        m.next_mission = -1

        m.player_rank = 10
        m.initial_funds.set(14000, 7000, 7000, 7000, 5250)
        m.rescue_loans.set(4000, 2670, 2000, 1340, 1060)
        m.debt_interest.set(0, 1, 3, 5, 7)
        m.carry_archers = true
        m.carry_infantry = true

        m.goals.population = 1000
        m.goals.prosperity.goal = 15
        m.goals.kingdom = 50
        m.goals.housing_count = 0
        m.goals.housing_level = 5
        m.goals.survival_time = 6
        m.goals.milestone25_year = 2
        m.goals.milestone50_year = 4
        m.goals.milestone75_year = 6

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station, BuildingType.physician,
            BuildingType.dentist, BuildingType.mortuary, BuildingType.well, BuildingType.work_camp,
            BuildingType.wood_cutters, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.bricklayers_guild, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.chariots_workshop, BuildingType.bazaar,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_tower, BuildingType.dock, BuildingType.shipwright,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.low_bridge,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.lettuce_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.gold_mine, BuildingType.gemstone_mine, BuildingType.copper_mine,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_complex_ra, BuildingType.booth,
            BuildingType.juggler_school
        ])

        m.entry_point = int2(129, 61)
        m.exit_point = int2(111, 97)
        m.river_entry_point = int2(25, 94)
        m.river_exit_point = int2(89, 120)
        m.disembark_points.set([(61, 74), (59, 63), (55, 50)])
        m.fishing_points.set([(50, 45), (73, 22)])
        m.invasion_points_land.set([(17, 13), (31, 3)])
        m.invasion_points_sea.set([(52, 56), (38, 66)])
        m.predators.add(tile = int2(78, 98))
        m.prey.add(tile = int2(78, 98))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign, idx = 0, pos = int2(679, 49), cost_to_open = 675)
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 1, pos = int2(853, 275), cost_to_open = 700)
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 2, pos = int2(199, 130), route = 2,
            cost_to_open = 300, by_sea = true)
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 3, pos = int2(22, 341), route = 4,
            cost_to_open = 310, by_sea = true)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 4, pos = int2(551, 497),
            cost_to_open = 290)
        m.cities.add(name = "Athens", kind = EmpireCity.foreign_trading, idx = 5, pos = int2(29, 5), route = 1,
            cost_to_open = 185, by_sea = true,
            sells = [(Resource.pottery, 4000), (Resource.luxury_goods, 2500), (Resource.copper, 2500)],
            buys = [(Resource.grain, 4000)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 7, pos = int2(877, 121), cost_to_open = 700)
        m.cities.add(name = "Alexandria", kind = EmpireCity.pharaoh_trading, idx = 24, pos = int2(404, 390),
            route = 3, cost_to_open = 525, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.chickpeas, 2500), (Resource.fish, 2500),
                (Resource.pottery, 2500)], buys = [(Resource.luxury_goods, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian, idx = 28, pos = int2(568, 581),
            cost_to_open = 475)
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 31, pos = int2(830, 937))
        m.cities.add(name = "Buhen", kind = EmpireCity.foreign, idx = 32, pos = int2(763, 1344),
            cost_to_open = 1560)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 33, pos = int2(904, 66), cost_to_open = 900)
        m.cities.add(name = "Actium", kind = EmpireCity.ours, idx = 34, pos = int2(-2, 59),
            produces = [Resource.fish, Resource.gamemeat, Resource.timber])

        m.routes.add(route = 1, by_sea = true, points = [
            (52, 34), (68, 65), (69, 102), (55, 124), (38, 130), (22, 116)
        ])
        m.routes.add(route = 2, by_sea = true, points = [(195, 143), (174, 131), (119, 123), (73, 120), (45, 116)])
        m.routes.add(route = 3, by_sea = true, points = [
            (409, 418), (385, 415), (352, 442), (313, 435), (275, 428), (170, 403), (71, 345), (72, 250), (55, 178),
            (33, 141), (10, 115)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (7, 110), (18, 159), (24, 221), (25, 313), (38, 327), (42, 343)
        ])

        m.ornaments.add(pos = int2(519, 492), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(503, 495), image_id = 13855)
        m.ornaments.add(pos = int2(569, 576), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(551, 551), image_id = 13858, expanded_image_id = 3)
        m.ornaments.add(pos = int2(518, 496), image_id = 13864, expanded_image_id = 9)

        m.add_region_labels()
        m.move_label("#greece", int2(-10, 66))
        m.remove_label("#canaan")
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_actium"
        t.image_packs.set([Pack.enemy_roman, Pack.enemy_egyptian])
        t.start_year = -35
        t.monuments.set([GoalMonument.none, GoalMonument.none, GoalMonument.none])
        t.alt_predator_type = true
        t.empire_map = 0
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.roman

        t.request(0, Resource.timber, 5, year = 1, month = Month.september, months = 9, city = "Alexandria", ok = 1,
            refused = 2, refused_reason = EventReason.direct_result, late = 3,
            late_reason = EventReason.in_spite_of)
        t.price(1, Resource.grain, -10, delay = 2)
        t.price(2, Resource.grain, 6, delay = 2)
        t.price(3, Resource.grain, -4, delay = 1)
        t.request(4, Resource.copper, 6, year = 2, month = Month.may, months = 12, city = "Kyrene", ok = 5,
            refused = 6, late = 7, late_reason = EventReason.in_spite_of)
        t.city_status(5, EventSubtype.new_trade_route, delay = 2, city = "Kyrene")
        t.demand_falls(6, Resource.timber, delay_range = int2(2, 4), city = "Alexandria", ok = 0)
        t.city_status(7, EventSubtype.new_trade_route, delay_range = int2(3, 5), city = "Kyrene")
        t.request(8, Resource.fish, 5, year = 3, month = Month.march, months = 6, subtype = EventSubtype.famine,
            city = "Kyrene", ok = 9, refused = 10, late = 11)
        t.gift(9, Resource.weapons, 5, delay_range = int2(2, 4), city = "Kyrene", ok = 11)
        t.city_status(10, EventSubtype.lost_trade_route, delay = 2, city = "Alexandria")
        t.reputation(11, 6, delay_range = int2(3, 5))
        t.invasion(12, EventInvader.enemy, 19, year = 4, month = Month.may, months = 4, point = 9,
            point_range = int2(9, 11), target = EventAttack.troops, warships = 5, ok = 17)
        t.request(13, Resource.timber, 16, year = 3, month = Month.august, recurring = true, months = 10,
            city = "Alexandria", ok = 14, refused = 19, late = 16)
        t.gift(14, Resource.weapons, 7, delay = 2, city = "Alexandria")
        t.event(15, EventType.sea_trade_problem, year = 3, month = Month.september)
        t.gift(16, Resource.weapons, 5, delay_range = int2(3, 5), city = "Alexandria")
        t.invasion(17, EventInvader.enemy, 40, delay = 2, months = 1, point = 9, point_range = int2(9, 11),
            target = EventAttack.troops, warships = 4, ok = 18)
        t.city_status(18, EventSubtype.lost_trade_route, tag = 18, delay = 1, city = "Athens")
        t.reputation(19, -4, delay = 2)

        t.raid(12, EventInvader.enemy, 19, year = 4, month = Month.may, months = 4, point_range = int2(9, 11),
            target = EventAttack.troops, warships = 5, next = "i17", next_delay = 2)
        t.raid(17, EventInvader.enemy, 40, months = 1, point_range = int2(9, 11), target = EventAttack.troops,
            warships = 4, fires = 18)
    }
}
