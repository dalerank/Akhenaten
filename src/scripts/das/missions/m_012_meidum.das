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

        t.invasion(0, EventInvader.pharaoh, 25, tag = 7071, by_favour = true, months = 9, point = 1, ok = 1,
            ok_reason = EventReason.specific)
        t.invasion(1, EventInvader.pharaoh, 60, tag = 7072, point = 2)

        t.chained_group("shared_kr_leaves_wired")
        t.chained.reputation(1027, 8)
        t.chained.reputation(1028, -5)
        t.chained.reputation(1029, 2)
        t.chained.reputation(1030, -2)
        t.chained_group("clay_chain_leaves_wired")
        t.chained.event(1005, EventType.contaminated_water)
        t.chained.demand_rises(1008, Resource.clay, city = "Abu")
        t.chained.demand_falls(1009, Resource.clay, city = "Abu")
        t.chained.request(1010, Resource.clay, 6, months = 6, city = "Abu", sender = EventSender.city, ok = 1008,
            late = 1030)
        t.chained.demand_falls(1011, Resource.clay, city = "Abu", ok = 1005)
        t.chained_group("timber_chain_leaves_wired")
        t.chained.demand_rises(1020, Resource.timber, city = "Behdet")
        t.chained.demand_falls(1021, Resource.timber, city = "Behdet")
        t.chained.request(1022, Resource.timber, 11, months = 2, city = "Behdet", sender = EventSender.city,
            late = 1030)
        t.chained.wages(1023, 10)
        t.chained.demand_rises(1024, Resource.timber, city = "Behdet")
        t.chained.demand_falls(1025, Resource.timber, city = "Behdet", ok = 1023)
        t.chained_group("grain_chain_leaves_wired")
        t.chained.demand_rises(1042, Resource.grain, city = "Serabit Khadim")
        t.chained.demand_falls(1043, Resource.grain, city = "Serabit Khadim")
        t.chained.price(1044, Resource.grain, -8)
        t.chained.wages(1045, 6)
        t.chained_group("papyrus_chain_leaves_wired")
        t.chained.demand_rises(1054, Resource.papyrus, city = "Nekhen")
        t.chained.demand_rises(1055, Resource.papyrus, city = "Nekhen")
        t.chained.price(1056, Resource.papyrus, -22)
        t.chained.request(1057, Resource.papyrus, 23, months = 12, city = "Nekhen", sender = EventSender.city,
            ok = 1055)
        t.chained_group("gift_leaves_wired")
        t.chained.gift(1050, Resource.luxury_goods, 25)
        t.chained.gift(1061, Resource.luxury_goods, 28)
        t.chained.gift(1064, Resource.deben, 21)

        t.gate("pottery_recurring", Resource.pottery)
        t.gate("grain_recurring", Resource.grain)
        t.gate("timber_recurring", Resource.timber)

        t.calendar.request(2000, Resource.timber, 10, year = 3, month = Month.may, or_later = true, months = 6,
            ok = 1027, refused = 1030, late = 1029, done = "event0_timber_done")
        t.calendar.request(2001, Resource.reeds, 8, year = 5, month = Month.august, or_later = true, months = 4,
            city = "Serabit Khadim", sender = EventSender.city, ok = 1027, refused = 1028, late = 1029,
            done = "event1_reeds_done")
        t.calendar.request(3200, Resource.pottery, 4, year = 11, month = Month.october, every_year = true,
            months = 5, city = "Men-nefer", sender = EventSender.city, ok = 1027, refused = 1028, late = 1029,
            gate = "pottery_recurring", done = "event2_pottery_last_year")
        t.calendar.request(2003, Resource.stone, 10, year = 13, month = Month.april, or_later = true, months = 6,
            ok = 1027, refused = 1028, late = 1029, done = "event3_stone_done")
        t.calendar.request(2004, Resource.papyrus, 13, year = 12, month = Month.december, or_later = true,
            months = 12, ok = 1027, refused = 1028, late = 1030, done = "event4_papyrus_done")
        t.calendar.request(2006, Resource.pottery, 10, year = 13, month = Month.september, or_later = true,
            months = 6, done = "event6_pottery_bare_done")
        t.calendar.request(3700, Resource.pottery, 7, year = 8, month = Month.february, every_year = true,
            months = 2, city = "Abu", sender = EventSender.city, ok = 1008, refused = 1009, late = 1009,
            gate = "pottery_recurring", done = "event7_pottery_last_year")
        t.calendar.request(4200, Resource.grain, 10, year = 13, month = Month.june, every_year = true, months = 4,
            ok = 1027, refused = 1028, late = 1029, gate = "grain_recurring", done = "event12_grain_last_year")
        t.calendar.request(2013, Resource.papyrus, 13, year = 15, month = Month.november, or_later = true,
            months = 4, ok = 1027, refused = 1028, late = 1029, done = "event13_papyrus_done")
        t.calendar.wages(2014, -5, year = 5, month = Month.april, or_later = true,
            done = "event14_wage_decrease_done")
        t.calendar.price(4500, Resource.stone, 9, year = 14, month = Month.may, every_year = true,
            done = "event15_price_stone_last_year")
        t.calendar.event(2016, EventType.failed_flood, year = 16, month = Month.october, or_later = true,
            done = "event16_failed_flood_done")
        t.calendar.event(4700, EventType.clay_pit_flood, year = 18, month = Month.may, every_year = true,
            amount = 9, done = "event17_clay_pit_flood_last_year")
        t.calendar.wages(4800, 6, year = 15, month = Month.august, every_year = true,
            done = "event18_wage_increase_last_year")
        t.calendar.request(4900, Resource.timber, 10, year = 16, month = Month.august, every_year = true,
            months = 5, city = "Behdet", sender = EventSender.city, ok = 1020, refused = 1021, late = 1030,
            gate = "timber_recurring", done = "event19_timber_last_year")
        t.calendar.request(2026, Resource.grain, 22, year = 18, month = Month.april, or_later = true, months = 2,
            subtype = EventSubtype.festival, ok = 1027, refused = 1028, late = 1029, done = "event26_grain_done")
        t.calendar.request(6100, Resource.grain, 12, year = 23, month = Month.may, every_year = true, months = 6,
            city = "Saqqara", sender = EventSender.city, ok = 1029, refused = 1030, late = 1030,
            gate = "grain_recurring", done = "event31_grain_last_year")
        t.calendar.request(2032, Resource.pottery, 11, year = 23, month = Month.may, or_later = true, months = 5,
            city = "Abu", ok = 1027, refused = 1028, late = 1030, done = "event32_pottery_done")
        t.calendar.request(2033, Resource.stone, 29, year = 29, month = Month.september, or_later = true,
            months = 12, ok = 1027, refused = 1028, late = 1030, done = "event33_stone_done")
        t.calendar.event(6400, EventType.clay_pit_flood, year = 33, month = Month.january, every_year = true,
            amount = 5, done = "event34_clay_pit_flood2_last_year")
        t.calendar.request(2035, Resource.pottery, 10, year = 39, month = Month.june, or_later = true, months = 8,
            city = "Serabit Khadim", ok = 1027, refused = 1028, late = 1030, done = "event35_pottery_done")
        t.calendar.event(2036, EventType.failed_flood, year = 33, month = Month.september, or_later = true,
            done = "event36_failed_flood_done")
        t.calendar.price(6700, Resource.clay, -15, year = 41, month = Month.january, every_year = true,
            done = "event37_price_decrease_clay_last_year")
        t.calendar.request(6800, Resource.grain, 12, year = 44, month = Month.april, every_year = true, months = 8,
            subtype = EventSubtype.festival, city = "Saqqara", sender = EventSender.city, ok = 1029, refused = 1030,
            gate = "grain_recurring", done = "event38_grain_last_year")
        t.calendar.event(6900, EventType.perfect_flood, year = 48, month = Month.september, every_year = true,
            done = "event39_perfect_flood_last_year")
        t.calendar.request(7000, Resource.pottery, 10, year = 52, month = Month.may, every_year = true, months = 8,
            ok = 1027, refused = 1028, late = 1030, gate = "pottery_recurring", done = "event40_pottery_last_year")
        t.calendar.request(7100, Resource.grain, 15, year = 56, month = Month.december, every_year = true,
            months = 6, city = "Serabit Khadim", sender = EventSender.city, ok = 1042, refused = 1043,
            gate = "grain_recurring", done = "event41_grain_last_year")
        t.calendar.event(7700, EventType.sea_trade_problem, year = 61, month = Month.june, every_year = true,
            done = "event47_sea_trade_problem_last_year")
        t.calendar.request(2048, Resource.papyrus, 29, year = 63, month = Month.march, or_later = true, months = 12,
            ok = 1027, refused = 1028, late = 1030, done = "event48_papyrus_done")
        t.calendar.request(2049, Resource.stone, 10, year = 69, month = Month.august, or_later = true, months = 2,
            subtype = EventSubtype.construction_project, ok = 1050, refused = 1028, late = 1029,
            done = "event49_stone_gift_done")
        t.calendar.price(2051, Resource.clay, 31, year = 72, month = Month.september, or_later = true,
            done = "event51_price_increase_clay_done")
        t.calendar.request(2052, Resource.clay, 30, year = 74, month = Month.august, or_later = true, months = 10,
            ok = 1027, refused = 1028, late = 1030, done = "event52_clay_done")
        t.calendar.request(2053, Resource.papyrus, 35, year = 78, month = Month.march, or_later = true, months = 10,
            city = "Nekhen", sender = EventSender.city, ok = 1054, refused = 1056, done = "event53_papyrus_done")
        t.calendar.request(8900, Resource.timber, 29, year = 82, month = Month.february, every_year = true,
            months = 2, ok = 1027, refused = 1028, late = 1030, gate = "timber_recurring",
            done = "event59_timber_last_year")
        t.calendar.request(9000, Resource.grain, 33, year = 85, month = Month.october, every_year = true,
            months = 2, subtype = EventSubtype.festival, ok = 1061, refused = 1030, late = 1029,
            gate = "grain_recurring", done = "event60_grain_last_year")
        t.calendar.request(2062, Resource.pottery, 16, year = 90, month = Month.september, or_later = true,
            months = 10, city = "Nekhen", ok = 1027, refused = 1028, late = 1030, done = "event62_pottery_done")
        t.calendar.request(9300, Resource.stone, 12, year = 95, month = Month.august, every_year = true,
            months = 12, subtype = EventSubtype.construction_project, ok = 1064, refused = 1028, late = 1030,
            done = "event63_stone_last_year")

        t.raid(70, EventInvader.enemy, 17, year = 7, month = Month.july, recurring = true, months = 12, point = 1)
    }
}
