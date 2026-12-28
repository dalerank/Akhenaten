module m_052_actium

require mission_base

// Mission 52 — Actium, "Antony and Cleopatra". Rank 10 (Pharaoh).
//
// - The numbers in ok, refused, late and defeat are indices of scenario_events, point is the trade route of a city.
// - The invasions in scenario_events (12 and 17) never run, the raids with the same ids do their work.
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

        t.scenario_events.add(event = EventType.request, year = 1, month = Month.september,
            resource = Resource.timber, amount = 5, months = 9, point = 3, city = 7, ok = 1, refused = 2,
            refused_reason = EventReason.direct_result, late = 3, late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.price_decrease, trigger = EventTriggerType.only_via_event, year = 2,
            month = Month.january, resource = Resource.grain, amount = 10, months = 12, point = 1, city = 7)
        t.scenario_events.add(event = EventType.price_increase, trigger = EventTriggerType.only_via_event, year = 2,
            month = Month.january, resource = Resource.grain, amount = 6, months = 12, point = 1, city = 4)
        t.scenario_events.add(event = EventType.price_decrease, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1, city = 8)
        t.scenario_events.add(event = EventType.request, year = 2, month = Month.may, resource = Resource.copper,
            amount = 6, months = 12, point = 4, city = 4, ok = 5, refused = 6, late = 7,
            late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 4,
            subtype = EventSubtype.new_trade_route, city = 5)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.timber, amount = 8, months = 12, point = 3,
            city = 7, ok = 0)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 4,
            subtype = EventSubtype.new_trade_route, city = 6)
        t.scenario_events.add(event = EventType.request, year = 3, month = Month.march, resource = Resource.fish,
            amount = 5, months = 6, point = 4, subtype = EventSubtype.famine, city = 4, ok = 9, refused = 10,
            late = 11)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.weapons, amount = 5, months = 12, point = 4,
            subtype = EventSubtype.msg_distant_battle_lost, city = 4, ok = 11)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 3,
            subtype = EventSubtype.lost_trade_route, city = 7)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.january, resource = Resource.grain, amount = 6, months = 12, point = 4,
            subtype = EventSubtype.msg_battle_won, city = 4)
        t.scenario_events.add(event = EventType.invasion, year = 4, month = Month.may, invader = EventInvader.enemy,
            amount = 19, months = 4, point = 9, point_range = int2(9, 11), target = EventAttack.troops,
            warships = 5, city = 4, ok = 17)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 3,
            month = Month.august, resource = Resource.timber, amount = 16, months = 10, point = 3, city = 8,
            ok = 14, refused = 19, late = 16)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.weapons, amount = 7, months = 12, point = 3,
            city = 4)
        t.scenario_events.add(event = EventType.sea_trade_problem, year = 3, month = Month.september,
            resource = Resource.grain, amount = 8, months = 12, point = 1, point_range = int2(1, 2), city = 5)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.weapons, amount = 5, months = 12, point = 3,
            city = 7)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.only_via_event, year = 2,
            month = Month.june, invader = EventInvader.enemy, amount = 40, months = 1, point = 9,
            point_range = int2(9, 11), target = EventAttack.troops, warships = 4, city = 5, ok = 18)
        t.scenario_events.add(tag = 18, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.grain,
            amount = 8, months = 12, point = 1, subtype = EventSubtype.lost_trade_route, city = 8)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 8)

        t.raids.add(key = "i12", id = 12, year = 4, month = Month.may, size = 19, months = 4,
            point_range = int2(9, 11), target = EventAttack.troops, warships = 5, next = "i17", next_delay = 2)
        t.raids.add(key = "i17", id = 17, size = 40, months = 1, point_range = int2(9, 11),
            target = EventAttack.troops, warships = 4, fires = 18)
    }
}
