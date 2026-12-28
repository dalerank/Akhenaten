module m_017_on

require mission_base

// Mission 17 — On (Heliopolis), "Ivory from the East". Rank 6 (Royal Governor).
//
// - The scenario enemy is Kushite, but no Kushite army is sent.
// - Tags: 1000 + i chained events and requests, 2000 + i calendar events, 2002 + n clay pit floods,
//   3000 + i * 100 + year yearly events, 7000 + i Pharaoh's army; i is the event index of the original scenario.
[mission(id = 17)]
struct On : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "On"
        m.map_file = "data/maps/m_017_on.map"
        m.briefing_speech = "Voice/Mission/217_mission.mp3"
        m.victory_speech = "Voice/Mission/217_victory.mp3"
        m.next_mission = 18

        m.player_rank = 6
        m.initial_funds.set(12000, 6000, 6000, 6000, 4500)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1600)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 4000
        m.goals.culture = 40
        m.goals.prosperity = 35
        m.goals.monuments = 18
        m.goals.kingdom = 60
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.village_palace, BuildingType.hunting_lodge, BuildingType.work_camp,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.bricks_workshop, BuildingType.jewels_workshop,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.papyrus_workshop,
            BuildingType.weaver_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_bast, BuildingType.shrine_bast, BuildingType.grain_farm, BuildingType.barley_farm,
            BuildingType.figs_farm, BuildingType.flax_farm, BuildingType.cattle_ranch, BuildingType.reed_gatherer,
            BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.sandstone_quarry,
            BuildingType.clay_pit, BuildingType.low_bridge, BuildingType.ferry, BuildingType.small_mastaba,
            BuildingType.medium_mastaba, BuildingType.library, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])
        m.burial_provisions.set([
            (Resource.linen, 8), (Resource.luxury_goods, 8), (Resource.timber, 8), (Resource.limestone, 32),
            (Resource.granite, 32)
        ])

        m.entry_point = int2(127, 82)
        m.exit_point = int2(96, 26)
        m.river_entry_point = int2(107, 102)
        m.river_exit_point = int2(37, 32)
        m.disembark_points.set([(49, 82), (-1, -1), (65, 79)])
        m.invasion_points_land.set([(112, 106)])
        m.invasion_points_sea.set([(97, 103)])
        m.predators.add(tile = int2(84, 108))
        m.predators.add(tile = int2(72, 52))
        m.predators.add(tile = int2(69, 11))
        m.prey.add(tile = int2(72, 116))
        m.prey.add(tile = int2(96, 107))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "On", kind = EmpireCity.ours, idx = 11, pos = int2(572, 444),
            produces = [Resource.grain, Resource.meat, Resource.gamemeat, Resource.clay, Resource.flax,
                Resource.reeds, Resource.limestone, Resource.sandstone],
            buys = [(Resource.beer, NO_LIMIT), (Resource.linen, NO_LIMIT), (Resource.gems, NO_LIMIT),
                (Resource.luxury_goods, NO_LIMIT), (Resource.timber, NO_LIMIT), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(783, 892), route = 1,
            cost_to_open = 1500, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.limestone, 2500), (Resource.granite, 2500), (Resource.copper, 2500)],
            buys = [(Resource.straw, NO_LIMIT)])
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(523, 539),
            route = 2, cost_to_open = 400, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.stone, 2500)],
            buys = [(Resource.clay, 2500), (Resource.bricks, 2500), (Resource.pottery, 2500),
                (Resource.timber, 2500), (Resource.reeds, 2500), (Resource.papyrus, 2500),
                (Resource.limestone, 2500)])
        m.cities.add(name = "Dahshur", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(560, 541), route = 3,
            cost_to_open = 200, by_sea = true,
            sells = [(Resource.straw, 4000), (Resource.barley, 2500), (Resource.beer, 2500),
                (Resource.stone, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.gems, NO_LIMIT), (Resource.limestone, 2500),
                (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(568, 606), route = 4,
            cost_to_open = 450, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.timber, 2500), (Resource.reeds, 2500), (Resource.papyrus, 2500), (Resource.stone, 2500)],
            buys = [(Resource.barley, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.limestone, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 8, pos = int2(537, 474), route = 7,
            cost_to_open = 0)
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign, idx = 0, pos = int2(372, 654))
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 1, pos = int2(766, 1345))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 2, pos = int2(891, 68))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 5, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 6, pos = int2(22, 341))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 10, pos = int2(797, 1011))
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian, idx = 13, pos = int2(613, 1353))

        m.routes.add(route = 1, by_sea = true, points = [
            (798, 909), (786, 931), (769, 933), (759, 921), (756, 914), (747, 919), (732, 908), (717, 895),
            (717, 888), (700, 883), (690, 871), (674, 862), (667, 851), (652, 839), (651, 831), (638, 823),
            (628, 822), (622, 815), (610, 814), (595, 794), (595, 776), (584, 754), (579, 736), (571, 729),
            (565, 718), (570, 711), (570, 680), (571, 662), (583, 648), (584, 638), (599, 610), (598, 598),
            (590, 579), (592, 564), (587, 545), (585, 527), (575, 517), (572, 506), (569, 495), (570, 483),
            (585, 461)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (548, 563), (559, 586), (571, 603), (569, 622), (570, 646), (561, 665), (571, 672), (579, 657),
            (585, 642), (585, 631), (597, 614), (599, 599), (591, 581), (590, 558), (586, 542), (586, 528),
            (571, 509), (566, 493), (566, 478), (586, 460)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (588, 467), (577, 477), (571, 489), (575, 515), (588, 541)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (584, 470), (570, 490), (581, 526), (592, 554), (593, 591), (589, 611)
        ])
        m.routes.add(route = 7, deviation = 40, points = [(537, 474), (572, 444)])

        m.ornaments.add(pos = int2(509, 488), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(486, 533), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(594, 526), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(564, 580), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(718, 917), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(843, 1094), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(783, 1328), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(615, 539), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_heliopolis"
        t.image_packs.set([Pack.enemy_kushite, Pack.enemy_egyptian, Pack.mastaba, Pack.temple_bast])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.kushite

        t.scenario_events.add(tag = 7015, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 20, months = 9, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7016, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 20, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7017, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 20, point = 3, ok = 3,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7018, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 20, point = 4, ok = 4,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7019, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 20, point = 5,
            target = EventAttack.food)

        t.chained.add(tag = 2002, event = EventType.clay_pit_flood, amount = 8)

        t.chained_group("limestone_leaves_wired")
        t.chained.add(tag = 1009, event = EventType.reputation_increase, amount = 26, months = 2)
        t.chained.add(tag = 1007, event = EventType.reputation_decrease, amount = 18, months = 2, ok = 1010,
            ok_reason = EventReason.direct_result)
        t.chained.add(tag = 1008, event = EventType.reputation_decrease, amount = 9, months = 2)
        t.chained.add(tag = 1010, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.lost_trade_route, city = "Kyrene")

        t.chained_group("gamemeat_leaves_wired")
        t.chained.add(tag = 1012, event = EventType.reputation_increase, amount = 7, months = 2)
        t.chained.add(tag = 1013, event = EventType.reputation_decrease, amount = 3, months = 2)
        t.chained.add(tag = 1014, event = EventType.reputation_decrease, amount = 25, months = 2)
        t.chained.add(tag = 1011, event = EventType.request, resource = Resource.gamemeat, amount = 9, months = 9,
            subtype = EventSubtype.festival, sender = EventSender.pharaoh, ok = 1012, refused = 1014, late = 1013)

        t.calendar.add(tag = 2000, event = EventType.demand_increase, year = 3, month = Month.march,
            or_later = true, resource = Resource.limestone, amount = 6, city = "Dahshur",
            done = "event0_demand_done")
        t.calendar.add(tag = 3100, event = EventType.perfect_flood, year = 4, month = Month.august,
            every_year = true, amount = 5, months = 2, ok = 1011, done = "event1_perfect_flood_last_year")
        t.calendar.add(tag = 2002, year = 7, month = Month.october, or_later = true, done = "event2_clay_done")
        t.calendar.add(tag = 2003, event = EventType.demand_increase, year = 8, month = Month.january,
            or_later = true, resource = Resource.limestone, amount = 9, city = "Iunet", done = "event3_demand_done")
        t.calendar.add(tag = 2004, event = EventType.wage_increase, year = 9, month = Month.january,
            or_later = true, amount = 7, done = "event4_wage_done")
        t.calendar.add(tag = 3500, event = EventType.request, year = 3, month = Month.june, every_year = true,
            or_later = true, resource = Resource.limestone, amount = 25, months = 36,
            subtype = EventSubtype.construction_project, sender = EventSender.city, ok = 1009, refused = 1007,
            late = 1008, gate = "limestone_recurring", done = "event5_limestone_last_year")
    }

    function on_due(tag : int) {
        let flood & = unsafe(plan.chained[0])
        let pits = city_count_total_buildings(int(BuildingType.clay_pit))
        for (i in 0..(pits * flood.amount + 99) / 100) {
            self.run_event(flood, tag + i)
        }
    }
}
