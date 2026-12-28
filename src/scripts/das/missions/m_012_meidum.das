module m_012_meidum

require mission_base

// Mission 12 — Meidum, "A Royal Necropolis". Rank 4 (Royal Judge).
//
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 3000 + i * 100 + year yearly ones; i is
//   the event index of the original scenario.
// - The pottery, grain and timber requests of every year never stack (gates).
// - Nothing starts the rows 1005, 1010, 1011, 1022 to 1025, 1044, 1045, 1055 and 1057: the links to them never worked.
// - Left out from the original: events dated year 98 and later, an orphan route on the empire map and two follow-up events
//   nothing points at.
[mission(id = 12)]
struct Meidum : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Meidum"
        m.map_file = "data/maps/m_012_meidum.map"
        m.briefing_speech = "Voice/Mission/212_mission.mp3"
        m.victory_speech = "Voice/Mission/212_victory.mp3"

        m.choice_title = int2(144, 31)
        m.choice.add(id = 13, name = "Buhen", tooltip = int2(144, 32), pos = int2(620, 420))
        m.choice.add(id = 14, name = "Dahshur", tooltip = int2(144, 33), pos = int2(640, 480))

        m.player_rank = 4
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1600)
        m.debt_interest.set(4, 6, 8, 10, 12)

        m.goals.population = 3000
        m.goals.culture = 25
        m.goals.prosperity = 25
        m.goals.monuments = 39
        m.goals.kingdom = 40
        m.goals.housing_level = 11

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
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.fort_charioteers,
            BuildingType.fort_archers, BuildingType.fort_infantry, BuildingType.warship_wharf,
            BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.grain_farm, BuildingType.figs_farm, BuildingType.stone_quarry,
            BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.wood_cutters, BuildingType.low_bridge,
            BuildingType.ferry, BuildingType.small_stepped_pyramid, BuildingType.stepped_pyramid_complex,
            BuildingType.small_mastaba, BuildingType.medium_mastaba, BuildingType.library,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])

        m.entry_point = int2(111, 141)
        m.exit_point = int2(32, 54)
        m.river_entry_point = int2(130, 122)
        m.river_exit_point = int2(78, 8)
        m.invasion_points_land.set([(114, 79)])
        m.invasion_points_sea.set([(31, 7)])
        m.predators.add(tile = int2(90, 11))
        m.predators.add(tile = int2(129, 109))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Meidum", kind = EmpireCity.ours, idx = 5, pos = int2(572, 592),
            produces = [Resource.grain, Resource.clay, Resource.timber, Resource.reeds, Resource.stone],
            buys = [(Resource.barley, NO_LIMIT), (Resource.beer, NO_LIMIT), (Resource.linen, NO_LIMIT),
                (Resource.limestone, NO_LIMIT)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 4,
            cost_to_open = 1050, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.straw, 2500), (Resource.flax, 2500), (Resource.linen, 2500),
                (Resource.gems, 2500), (Resource.granite, 2500), (Resource.sandstone, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.reeds, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(836, 1069), route = 9,
            cost_to_open = 700, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500),
                (Resource.reeds, 2500), (Resource.papyrus, 2500), (Resource.granite, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.linen, 2500), (Resource.gems, 2500),
                (Resource.luxury_goods, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(797, 1011), route = 6,
            cost_to_open = 650, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.flax, 2500),
                (Resource.linen, 2500)], buys = [(Resource.papyrus, 2500)])
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(523, 539), route = 5,
            cost_to_open = 200, sells = [(Resource.luxury_goods, 2500), (Resource.stone, 2500)],
            buys = [(Resource.clay, 2500), (Resource.bricks, 2500), (Resource.pottery, 2500),
                (Resource.timber, 2500), (Resource.reeds, 2500), (Resource.papyrus, 2500),
                (Resource.limestone, 2500)])
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.egyptian_trading, idx = 11, pos = int2(801, 552),
            route = 2, cost_to_open = 350,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 2500), (Resource.copper, 2500)],
            buys = [(Resource.grain, 2500), (Resource.clay, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 6, pos = int2(539, 472), route = 1)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 2, pos = int2(891, 68))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 3, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 4, pos = int2(22, 341))
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.foreign, idx = 10, pos = int2(614, 1363))

        m.routes.add(route = 1, points = [(569, 516), (591, 613)])
        m.routes.add(route = 2, points = [
            (820, 571), (760, 563), (741, 553), (725, 524), (724, 513), (704, 495), (686, 506), (684, 542),
            (694, 563), (711, 570), (597, 614)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (892, 1179), (881, 1157), (886, 1137), (877, 1111), (877, 1095), (879, 1068), (863, 1036), (841, 1016),
            (812, 987), (815, 963), (828, 944), (824, 927), (814, 911), (775, 934), (758, 914), (732, 907),
            (718, 887), (700, 882), (673, 852), (654, 842), (643, 826), (631, 821), (612, 814), (597, 797),
            (595, 776), (584, 762), (582, 739), (568, 727), (566, 713), (571, 688), (576, 664), (587, 641),
            (587, 624)
        ])
        m.routes.add(route = 5, points = [(543, 562), (566, 576), (564, 589), (591, 617)])
        m.routes.add(route = 6, by_sea = true, points = [
            (816, 1026), (834, 1013), (826, 997), (814, 984), (819, 969), (821, 957), (828, 941), (823, 924),
            (810, 908), (790, 922), (771, 931), (758, 914), (758, 915), (744, 918), (732, 908), (722, 898),
            (717, 887), (702, 875), (690, 869), (676, 860), (667, 852), (650, 838), (650, 828), (630, 824),
            (613, 813), (599, 797), (594, 769), (585, 757), (583, 738), (569, 726), (568, 710), (571, 667),
            (583, 644), (587, 617)
        ])
        m.routes.add(route = 9, by_sea = true, points = [
            (859, 1088), (876, 1076), (870, 1056), (865, 1048), (861, 1027), (846, 1024), (850, 1021), (836, 1013),
            (812, 987), (819, 969), (817, 962), (829, 943), (822, 920), (814, 907), (801, 921), (793, 921),
            (773, 936), (759, 923), (759, 915), (748, 917), (718, 900), (722, 889), (703, 884), (678, 863),
            (674, 853), (663, 849), (654, 842), (654, 833), (639, 822), (627, 822), (620, 817), (611, 813),
            (596, 795), (597, 778), (584, 762), (586, 741), (565, 725), (568, 704), (571, 666), (587, 627),
            (593, 617)
        ])

        m.ornaments.add(pos = int2(514, 491), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(502, 536), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(724, 926), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(841, 1095), image = "pharaoh_general/empire_bits_00119")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_meidum"
        t.image_packs.set([Pack.enemy_libian, Pack.enemy_egyptian, Pack.mastaba, Pack.stepped_pyramid])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.libian

        t.scenario_events.add(tag = 7071, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 25, months = 9, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7072, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 60, point = 2)

        t.chained_group("shared_kr_leaves_wired")
        t.chained.add(tag = 1027, event = EventType.reputation_increase, amount = 8, months = 2)
        t.chained.add(tag = 1028, event = EventType.reputation_decrease, amount = 5, months = 2)
        t.chained.add(tag = 1029, event = EventType.reputation_increase, amount = 2, months = 2)
        t.chained.add(tag = 1030, event = EventType.reputation_decrease, amount = 2, months = 2)
        t.chained_group("clay_chain_leaves_wired")
        t.chained.add(tag = 1005, event = EventType.contaminated_water, amount = 9, months = 2)
        t.chained.add(tag = 1008, event = EventType.demand_increase, resource = Resource.clay, amount = 6,
            months = 2)
        t.chained.add(tag = 1009, event = EventType.demand_decrease, resource = Resource.clay, amount = 7,
            months = 2)
        t.chained.add(tag = 1010, event = EventType.request, resource = Resource.clay, amount = 6, months = 6,
            ok = 1008, late = 1030)
        t.chained.add(tag = 1011, event = EventType.demand_decrease, resource = Resource.clay, amount = 8,
            months = 2, ok = 1005)
        t.chained_group("timber_chain_leaves_wired")
        t.chained.add(tag = 1020, event = EventType.demand_increase, resource = Resource.timber, amount = 9,
            months = 2)
        t.chained.add(tag = 1021, event = EventType.demand_decrease, resource = Resource.timber, amount = 8,
            months = 2)
        t.chained.add(tag = 1022, event = EventType.request, resource = Resource.timber, amount = 11, months = 2,
            late = 1030)
        t.chained.add(tag = 1023, event = EventType.wage_increase, amount = 10, months = 2)
        t.chained.add(tag = 1024, event = EventType.demand_increase, resource = Resource.timber, amount = 8,
            months = 2)
        t.chained.add(tag = 1025, event = EventType.demand_decrease, resource = Resource.timber, amount = 5,
            months = 2, ok = 1023)
        t.chained_group("grain_chain_leaves_wired")
        t.chained.add(tag = 1042, event = EventType.demand_increase, resource = Resource.grain, amount = 7,
            months = 2)
        t.chained.add(tag = 1043, event = EventType.demand_decrease, resource = Resource.grain, amount = 5,
            months = 2)
        t.chained.add(tag = 1044, event = EventType.price_decrease, resource = Resource.grain, amount = 8,
            months = 2)
        t.chained.add(tag = 1045, event = EventType.wage_increase, amount = 6, months = 2)
        t.chained_group("papyrus_chain_leaves_wired")
        t.chained.add(tag = 1054, event = EventType.demand_increase, resource = Resource.papyrus, amount = 6,
            months = 2)
        t.chained.add(tag = 1055, event = EventType.demand_increase, resource = Resource.papyrus, amount = 8,
            months = 2)
        t.chained.add(tag = 1056, event = EventType.price_decrease, resource = Resource.papyrus, amount = 22,
            months = 2)
        t.chained.add(tag = 1057, event = EventType.request, resource = Resource.papyrus, amount = 23, months = 12,
            ok = 1055)
        t.chained_group("gift_leaves_wired")
        t.chained.add(tag = 1050, event = EventType.gift_from_pharaoh, resource = Resource.luxury_goods,
            amount = 25, months = 2)
        t.chained.add(tag = 1061, event = EventType.gift_from_pharaoh, resource = Resource.luxury_goods,
            amount = 28, months = 2)
        t.chained.add(tag = 1064, event = EventType.gift_from_pharaoh, resource = Resource.oil, amount = 21,
            months = 2)

        t.gates.add(name = "pottery_recurring", resource = Resource.pottery)
        t.gates.add(name = "grain_recurring", resource = Resource.grain)
        t.gates.add(name = "timber_recurring", resource = Resource.timber)

        t.calendar.add(tag = 2000, event = EventType.request, year = 3, month = Month.may, or_later = true,
            resource = Resource.timber, amount = 10, months = 6, ok = 1027, refused = 1030, late = 1029,
            done = "event0_timber_done")
        t.calendar.add(tag = 2001, event = EventType.request, year = 5, month = Month.august, or_later = true,
            resource = Resource.reeds, amount = 8, months = 4, ok = 1027, refused = 1028, late = 1029,
            done = "event1_reeds_done")
        t.calendar.add(tag = 3200, event = EventType.request, year = 11, month = Month.october, every_year = true,
            resource = Resource.pottery, amount = 4, months = 5, ok = 1027, refused = 1028, late = 1029,
            gate = "pottery_recurring", done = "event2_pottery_last_year")
        t.calendar.add(tag = 2003, event = EventType.request, year = 13, month = Month.april, or_later = true,
            resource = Resource.stone, amount = 10, months = 6, ok = 1027, refused = 1028, late = 1029,
            done = "event3_stone_done")
        t.calendar.add(tag = 2004, event = EventType.request, year = 12, month = Month.december, or_later = true,
            resource = Resource.papyrus, amount = 13, months = 12, ok = 1027, refused = 1028, late = 1030,
            done = "event4_papyrus_done")
        t.calendar.add(tag = 2006, event = EventType.request, year = 13, month = Month.september, or_later = true,
            resource = Resource.pottery, amount = 10, months = 6, done = "event6_pottery_bare_done")
        t.calendar.add(tag = 3700, event = EventType.request, year = 8, month = Month.february, every_year = true,
            resource = Resource.pottery, amount = 7, months = 2, ok = 1008, refused = 1009, late = 1009,
            gate = "pottery_recurring", done = "event7_pottery_last_year")
        t.calendar.add(tag = 4200, event = EventType.request, year = 13, month = Month.june, every_year = true,
            resource = Resource.grain, amount = 10, months = 4, ok = 1027, refused = 1028, late = 1029,
            gate = "grain_recurring", done = "event12_grain_last_year")
        t.calendar.add(tag = 2013, event = EventType.request, year = 15, month = Month.november, or_later = true,
            resource = Resource.papyrus, amount = 13, months = 4, ok = 1027, refused = 1028, late = 1029,
            done = "event13_papyrus_done")
        t.calendar.add(tag = 2014, event = EventType.wage_decrease, year = 5, month = Month.april, or_later = true,
            amount = 5, done = "event14_wage_decrease_done")
        t.calendar.add(tag = 4500, event = EventType.price_increase, year = 14, month = Month.may,
            every_year = true, resource = Resource.stone, amount = 9,
            subtype = EventSubtype.msg_distant_battle_lost, done = "event15_price_stone_last_year")
        t.calendar.add(tag = 2016, event = EventType.failed_flood, year = 16, month = Month.october,
            or_later = true, amount = 8, subtype = EventSubtype.city_under_siege,
            done = "event16_failed_flood_done")
        t.calendar.add(tag = 4700, event = EventType.clay_pit_flood, year = 18, month = Month.may,
            every_year = true, amount = 9, done = "event17_clay_pit_flood_last_year")
        t.calendar.add(tag = 4800, event = EventType.wage_increase, year = 15, month = Month.august,
            every_year = true, amount = 6, done = "event18_wage_increase_last_year")
        t.calendar.add(tag = 4900, event = EventType.request, year = 16, month = Month.august, every_year = true,
            resource = Resource.timber, amount = 10, months = 5, ok = 1020, refused = 1021, late = 1030,
            gate = "timber_recurring", done = "event19_timber_last_year")
        t.calendar.add(tag = 2026, event = EventType.request, year = 18, month = Month.april, or_later = true,
            resource = Resource.grain, amount = 22, months = 2, subtype = EventSubtype.festival, ok = 1027,
            refused = 1028, late = 1029, done = "event26_grain_done")
        t.calendar.add(tag = 6100, event = EventType.request, year = 23, month = Month.may, every_year = true,
            resource = Resource.grain, amount = 12, months = 6, ok = 1029, refused = 1030, late = 1030,
            gate = "grain_recurring", done = "event31_grain_last_year")
        t.calendar.add(tag = 2032, event = EventType.request, year = 23, month = Month.may, or_later = true,
            resource = Resource.pottery, amount = 11, months = 5, ok = 1027, refused = 1028, late = 1030,
            done = "event32_pottery_done")
        t.calendar.add(tag = 2033, event = EventType.request, year = 29, month = Month.september, or_later = true,
            resource = Resource.stone, amount = 29, months = 12, ok = 1027, refused = 1028, late = 1030,
            done = "event33_stone_done")
        t.calendar.add(tag = 6400, event = EventType.clay_pit_flood, year = 33, month = Month.january,
            every_year = true, amount = 5, subtype = EventSubtype.msg_distant_battle_lost,
            done = "event34_clay_pit_flood2_last_year")
        t.calendar.add(tag = 2035, event = EventType.request, year = 39, month = Month.june, or_later = true,
            resource = Resource.pottery, amount = 10, months = 8, ok = 1027, refused = 1028, late = 1030,
            done = "event35_pottery_done")
        t.calendar.add(tag = 2036, event = EventType.failed_flood, year = 33, month = Month.september,
            or_later = true, amount = 9, done = "event36_failed_flood_done")
        t.calendar.add(tag = 6700, event = EventType.price_decrease, year = 41, month = Month.january,
            every_year = true, resource = Resource.clay, amount = 15,
            done = "event37_price_decrease_clay_last_year")
        t.calendar.add(tag = 6800, event = EventType.request, year = 44, month = Month.april, every_year = true,
            resource = Resource.grain, amount = 12, months = 8, subtype = EventSubtype.festival, ok = 1029,
            refused = 1030, gate = "grain_recurring", done = "event38_grain_last_year")
        t.calendar.add(tag = 6900, event = EventType.perfect_flood, year = 48, month = Month.september,
            every_year = true, amount = 5, done = "event39_perfect_flood_last_year")
        t.calendar.add(tag = 7000, event = EventType.request, year = 52, month = Month.may, every_year = true,
            resource = Resource.pottery, amount = 10, months = 8, ok = 1027, refused = 1028, late = 1030,
            gate = "pottery_recurring", done = "event40_pottery_last_year")
        t.calendar.add(tag = 7100, event = EventType.request, year = 56, month = Month.december, every_year = true,
            resource = Resource.grain, amount = 15, months = 6, ok = 1042, refused = 1043, gate = "grain_recurring",
            done = "event41_grain_last_year")
        t.calendar.add(tag = 7700, event = EventType.sea_trade_problem, year = 61, month = Month.june,
            every_year = true, amount = 5, subtype = EventSubtype.msg_acknowledgement,
            done = "event47_sea_trade_problem_last_year")
        t.calendar.add(tag = 2048, event = EventType.request, year = 63, month = Month.march, or_later = true,
            resource = Resource.papyrus, amount = 29, months = 12, ok = 1027, refused = 1028, late = 1030,
            done = "event48_papyrus_done")
        t.calendar.add(tag = 2049, event = EventType.request, year = 69, month = Month.august, or_later = true,
            resource = Resource.stone, amount = 10, months = 2, subtype = EventSubtype.construction_project,
            ok = 1050, refused = 1028, late = 1029, done = "event49_stone_gift_done")
        t.calendar.add(tag = 2051, event = EventType.price_increase, year = 72, month = Month.september,
            or_later = true, resource = Resource.clay, amount = 31, subtype = EventSubtype.city_under_siege,
            done = "event51_price_increase_clay_done")
        t.calendar.add(tag = 2052, event = EventType.request, year = 74, month = Month.august, or_later = true,
            resource = Resource.clay, amount = 30, months = 10, ok = 1027, refused = 1028, late = 1030,
            done = "event52_clay_done")
        t.calendar.add(tag = 2053, event = EventType.request, year = 78, month = Month.march, or_later = true,
            resource = Resource.papyrus, amount = 35, months = 10, ok = 1054, refused = 1056,
            done = "event53_papyrus_done")
        t.calendar.add(tag = 8900, event = EventType.request, year = 82, month = Month.february, every_year = true,
            resource = Resource.timber, amount = 29, months = 2, ok = 1027, refused = 1028, late = 1030,
            gate = "timber_recurring", done = "event59_timber_last_year")
        t.calendar.add(tag = 9000, event = EventType.request, year = 85, month = Month.october, every_year = true,
            resource = Resource.grain, amount = 33, months = 2, subtype = EventSubtype.festival, ok = 1061,
            refused = 1030, late = 1029, gate = "grain_recurring", done = "event60_grain_last_year")
        t.calendar.add(tag = 2062, event = EventType.request, year = 90, month = Month.september, or_later = true,
            resource = Resource.pottery, amount = 16, months = 10, ok = 1027, refused = 1028, late = 1030,
            done = "event62_pottery_done")
        t.calendar.add(tag = 9300, event = EventType.request, year = 95, month = Month.august, every_year = true,
            resource = Resource.stone, amount = 12, months = 12, subtype = EventSubtype.construction_project,
            ok = 1064, refused = 1028, late = 1030, done = "event63_stone_last_year")

        t.raids.add(key = "i70", id = 70, year = 7, month = Month.july, size = 17, months = 12, point = 1,
            recurring = true)
    }
}
