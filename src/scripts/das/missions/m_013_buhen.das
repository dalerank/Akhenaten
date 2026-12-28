module m_013_buhen

require mission_base

// Mission 13 — Buhen, "Expansion to Nubia". Rank 5 (Royal Mayor).
//
// - The map has no invasion points, so raids come in by the map exit.
// - Sending the troops starts a distant battle; refusing or arriving late skips it.
// - In the original event 37 leads to a second troops request, 38. Here nothing leads to it, so it never comes.
// - Clay pits flood every January, eight events of the original at once; each hits one working pit.
// - Tags: 1000 + i chained events and requests, 2000 + i calendar events, 3300 + year the beer request,
//   4000 + year * 10 + n clay pit floods, 7000 + i Pharaoh's army; i and the raid ids are event indices of the original
//   scenario.
[mission(id = 13)]
struct Buhen : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Buhen"
        m.map_file = "data/maps/m_013_buhen.map"
        m.briefing_speech = "Voice/Mission/213_mission.mp3"
        m.victory_speech = "Voice/Mission/213_victory.mp3"
        m.next_mission = 15

        m.player_rank = 5
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(10000, 6700, 5000, 3300, 2700)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 3000
        m.goals.culture = 25
        m.goals.prosperity = 25
        m.goals.monuments = 6
        m.goals.kingdom = 75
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
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright,
            BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.grain_farm, BuildingType.figs_farm, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.clay_pit, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.small_obelisk, BuildingType.library, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])

        m.entry_point = int2(22, 33)
        m.exit_point = int2(43, 12)
        m.river_entry_point = int2(56, 3)
        m.river_exit_point = int2(57, 3)
        m.disembark_points.set([(-1, -1), (-1, -1), (71, 49)])
        m.prey.add(tile = int2(76, 29))
        m.prey.add(tile = int2(93, 53))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Buhen", kind = EmpireCity.ours, idx = 2, pos = int2(766, 1345),
            produces = [Resource.chickpeas, Resource.gamemeat, Resource.barley, Resource.limestone],
            buys = [(Resource.timber, NO_LIMIT), (Resource.granite, NO_LIMIT), (Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(860, 1161), route = 3,
            cost_to_open = 600,
            sells = [(Resource.grain, 2500), (Resource.straw, 2500), (Resource.flax, 1500), (Resource.linen, 2500),
                (Resource.gems, 1500), (Resource.granite, 1500)],
            buys = [(Resource.pottery, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian_trading, idx = 13, pos = int2(609, 1358),
            route = 2, cost_to_open = 300, sells = [(Resource.luxury_goods, 1500), (Resource.timber, 2500)],
            buys = [(Resource.pottery, 1500), (Resource.beer, 1500), (Resource.linen, 1500),
                (Resource.papyrus, 1500), (Resource.copper, 2500)])
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(564, 582), route = 4,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.clay, 2500), (Resource.pottery, 1500),
                (Resource.timber, 1500), (Resource.reeds, 2500), (Resource.papyrus, 1500)],
            buys = [(Resource.barley, 1500), (Resource.beer, 4000), (Resource.linen, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 9, pos = int2(545, 487),
            route = 1, cost_to_open = 800, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 4000)],
            buys = [(Resource.bricks, 1500), (Resource.barley, 1500), (Resource.beer, 2500)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 5, pos = int2(679, 49), route = 5,
            cost_to_open = 1580, by_sea = true, sells = [(Resource.fish, 1500), (Resource.copper, 1500)],
            buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(801, 552),
            route = 6, cost_to_open = 1250,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 1500), (Resource.copper, 1500)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian, idx = 1, pos = int2(836, 1069))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 3, pos = int2(891, 68))
        m.cities.add(name = "Dahshur", kind = EmpireCity.egyptian, idx = 4, pos = int2(591, 550), route = 7)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 6, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 7, pos = int2(22, 341))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 11, pos = int2(797, 1011))
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 12, pos = int2(523, 539))

        m.routes.add(route = 1, by_sea = true, points = [
            (582, 536), (591, 551), (598, 606), (575, 664), (568, 726), (598, 799), (776, 934), (815, 913),
            (830, 943), (813, 987), (857, 1033), (867, 1052), (880, 1093), (899, 1244), (878, 1300), (865, 1322),
            (845, 1305), (801, 1352)
        ])
        m.routes.add(route = 2, points = [(621, 1379), (661, 1364), (690, 1357), (746, 1359), (769, 1362)])
        m.routes.add(route = 3, points = [
            (793, 1357), (784, 1346), (798, 1328), (805, 1297), (834, 1255), (846, 1232), (868, 1186)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (795, 1350), (846, 1300), (865, 1320), (879, 1303), (881, 1279), (899, 1246), (908, 1232), (895, 1208),
            (892, 1182), (883, 1099), (877, 1063), (863, 1036), (817, 995), (827, 941), (806, 914), (793, 921),
            (778, 930), (775, 936), (603, 792), (576, 729), (575, 701), (583, 658), (588, 634), (584, 598)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (706, 66), (749, 81), (769, 95), (807, 123), (850, 154), (856, 165), (858, 191), (848, 240), (842, 278),
            (820, 303), (771, 329), (703, 351), (676, 357), (654, 354), (605, 332), (586, 334), (571, 365),
            (561, 380), (564, 390), (558, 404), (556, 420), (567, 437), (560, 484), (591, 549), (598, 590),
            (576, 667), (569, 700), (568, 710), (571, 728), (603, 798), (775, 934), (814, 911), (827, 945),
            (824, 987), (867, 1050), (881, 1093), (898, 1186), (901, 1246), (875, 1305), (863, 1321), (846, 1304),
            (819, 1324), (802, 1365)
        ])
        m.routes.add(route = 6, points = [
            (816, 565), (760, 549), (739, 532), (719, 502), (709, 495), (693, 491), (683, 499), (673, 525),
            (682, 573), (751, 734), (788, 858), (798, 882), (801, 984), (844, 1126), (844, 1142), (840, 1164),
            (833, 1181), (795, 1271), (786, 1298), (789, 1352)
        ])
        m.routes.add(route = 7, deviation = 60, points = [(766, 1345), (591, 550)])

        m.ornaments.add(pos = int2(840, 1094), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(706, 914), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(521, 498), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(501, 536), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(556, 566), image = "pharaoh_general/empire_bits_00116")

        m.add_region_labels()
        m.move_label("#lower_egypt", int2(408, 458))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_buhen"
        t.image_packs.set([
            Pack.enemy_nubian, Pack.enemy_egyptian, Pack.obelisk_extra, Pack.obelisk_x3_a, Pack.obelisk_x3_b,
            Pack.obelisk_x3_c, Pack.obelisk_x3_d
        ])
        t.empire_map = 13
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        t.scenario_events.add(tag = 7048, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 22,
            amount_range = int2(20, 30), months = 9, point = 1, ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7049, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 21,
            amount_range = int2(20, 30), point = 2, ok = 2, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7050, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 28,
            amount_range = int2(20, 30), point = 3)

        t.chained.add(tag = 1022, event = EventType.clay_pit_flood, amount = 8)
        t.chained.add(tag = 1023, event = EventType.clay_pit_flood, amount = 8)
        t.chained.add(tag = 1024, event = EventType.clay_pit_flood, amount = 9)
        t.chained.add(tag = 1025, event = EventType.clay_pit_flood, amount = 5)
        t.chained.add(tag = 1026, event = EventType.clay_pit_flood, amount = 8)
        t.chained.add(tag = 1027, event = EventType.clay_pit_flood, amount = 6)
        t.chained.add(tag = 1028, event = EventType.clay_pit_flood, amount = 9)
        t.chained.add(tag = 1029, event = EventType.clay_pit_flood, amount = 5)

        t.chained_group("shared_kr_leaves_wired")
        t.chained.add(tag = 1030, event = EventType.reputation_increase, amount = 6, months = 2)
        t.chained.add(tag = 1031, event = EventType.reputation_decrease, amount = 4, months = 2)
        t.chained.add(tag = 1032, event = EventType.reputation_decrease, amount = 8, months = 2)

        t.chained_group("granite_gift_leaves_wired")
        t.chained.add(tag = 1039, event = EventType.reputation_increase, amount = 9, months = 2)
        t.chained.add(tag = 1040, event = EventType.gift_from_pharaoh, resource = Resource.granite, amount = 6,
            months = 2)
        t.chained.add(tag = 1035, event = EventType.gift_from_pharaoh, resource = Resource.granite, amount = 12,
            months = 2, ok = 1039)

        t.chained_group("troops_chain_leaves_wired")
        t.chained.add(tag = 1033, event = EventType.message, amount = 5, months = 2,
            subtype = EventSubtype.msg_city_saved, city = "Enkomi", ok = 1037)
        t.chained.add(tag = 1034, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.city_fell_to_enemy, city = "Dahshur", ok = 1041)
        t.chained.add(tag = 1036, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.city_fell_to_enemy, city = "Enkomi", ok = 1047)
        t.chained.add(tag = 1037, event = EventType.reputation_increase, amount = 30, months = 2)
        t.chained.add(tag = 1041, event = EventType.reputation_decrease, amount = 35, months = 2, ok = 1043)
        t.chained.add(tag = 1043, event = EventType.price_increase, resource = Resource.copper, amount = 201,
            months = 2, ok = 1044)
        t.chained.add(tag = 1044, event = EventType.price_increase, resource = Resource.gems, amount = 80,
            months = 2, ok = 1045)
        t.chained.add(tag = 1045, event = EventType.demand_decrease, resource = Resource.copper, amount = 9,
            months = 2, ok = 1046)
        t.chained.add(tag = 1046, event = EventType.demand_decrease, resource = Resource.gems, amount = 7,
            months = 2)
        t.chained.add(tag = 1047, event = EventType.reputation_decrease, amount = 15, months = 2, ok = 1043)
        t.chained.add(tag = 1038, event = EventType.request, resource = Resource.troops, amount = 400, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Kyrene", sender = EventSender.city, ok = 1033,
            refused = 1034, late = 1034, defeat = 1036)

        t.gates.add(name = "beer_recurring", resource = Resource.beer)

        t.calendar.add(tag = 2002, event = EventType.request, year = 1, month = Month.july, or_later = true,
            resource = Resource.limestone, amount = 8, months = 24, subtype = EventSubtype.construction_project,
            sender = EventSender.city, ok = 1030, refused = 1032, late = 1031, done = "event2_limestone_done")
        t.calendar.add(tag = 3300, event = EventType.request, year = 2, month = Month.october, every_year = true,
            resource = Resource.beer, amount = 9, months = 24, sender = EventSender.pharaoh, ok = 1030,
            refused = 1032, late = 1031, gate = "beer_recurring", done = "event3_beer_last_year")
        t.calendar.add(tag = 2004, event = EventType.request, year = 3, month = Month.march, or_later = true,
            resource = Resource.limestone, amount = 16, months = 20, subtype = EventSubtype.construction_project,
            sender = EventSender.city, ok = 1030, refused = 1032, late = 1031, done = "event4_limestone_done")
        t.calendar.add(tag = 2005, event = EventType.request, year = 4, month = Month.november, or_later = true,
            resource = Resource.limestone, amount = 25, months = 24, subtype = EventSubtype.construction_project,
            sender = EventSender.city, ok = 1030, refused = 1032, late = 1031, done = "event5_limestone_done")
        t.calendar.add(tag = 2006, event = EventType.request, year = 4, month = Month.august, or_later = true,
            resource = Resource.troops, amount = 60, months = 12, subtype = EventSubtype.city_asks_for_troops,
            city = "Kyrene", sender = EventSender.city, ok = 1033, refused = 1034, late = 1034, defeat = 1036,
            done = "event6_troops_done")
        t.calendar.add(tag = 2007, event = EventType.demand_increase, year = 5, month = Month.february,
            or_later = true, resource = Resource.granite, amount = 6, done = "event7_granite_demand_done")
        t.calendar.add(tag = 2008, event = EventType.request, year = 6, month = Month.february, or_later = true,
            resource = Resource.oil, amount = 2000, months = 6, subtype = EventSubtype.construction_project,
            sender = EventSender.city, ok = 1030, refused = 1032, late = 1031, done = "event8_oil_done")
        t.calendar.add(tag = 2010, event = EventType.request, year = 7, month = Month.march, or_later = true,
            resource = Resource.limestone, amount = 32, months = 24, subtype = EventSubtype.construction_project,
            sender = EventSender.city, ok = 1030, refused = 1032, late = 1031, done = "event10_limestone_done")
        t.calendar.add(tag = 2011, event = EventType.request, year = 7, month = Month.may, or_later = true,
            resource = Resource.beer, amount = 13, months = 8, subtype = EventSubtype.festival,
            sender = EventSender.city, ok = 1035, refused = 1032, late = 1040, done = "event11_beer_done")
        t.calendar.add(tag = 2012, event = EventType.request, year = 9, month = Month.december, or_later = true,
            resource = Resource.limestone, amount = 20, months = 12, subtype = EventSubtype.construction_project,
            sender = EventSender.city, ok = 1030, refused = 1032, late = 1031, done = "event12_limestone_done")
        t.calendar.add(tag = 2013, event = EventType.demand_increase, year = 10, month = Month.january,
            or_later = true, resource = Resource.granite, amount = 5, done = "event13_granite_demand_done")
        t.calendar.add(tag = 2015, event = EventType.request, year = 11, month = Month.august, or_later = true,
            resource = Resource.limestone, amount = 11, months = 18, subtype = EventSubtype.construction_project,
            sender = EventSender.city, ok = 1030, refused = 1032, late = 1031, done = "event15_limestone_done")
        t.calendar.add(tag = 4000, year = 1, month = Month.january, every_year = true,
            done = "clay_pit_flood_last_year")

        t.raids.add(key = "i9", id = 9, year = 6, month = Month.june, size = 8, months = 24, point = 1,
            target = EventAttack.best_buildings)
        t.raids.add(key = "i14", id = 14, year = 10, month = Month.july, size = 16, months = 24, point = 2,
            target = EventAttack.best_buildings)
        t.raids.add(key = "i16", id = 16, year = 12, month = Month.september, size = 16, months = 24, point = 3)
        t.raids.add(key = "i17", id = 17, year = 13, month = Month.april, size = 24, months = 24, point = 2)
        t.raids.add(key = "i18", id = 18, year = 15, month = Month.june, size = 24, months = 24, point = 1,
            target = EventAttack.vaults)
        t.raids.add(key = "i19", id = 19, year = 17, month = Month.february, size = 32, months = 24, point = 3,
            target = EventAttack.food)
        t.raids.add(key = "i20", id = 20, year = 18, month = Month.february, size = 32, months = 24, point = 2,
            target = EventAttack.best_buildings)
        t.raids.add(key = "i21", id = 21, year = 20, month = Month.september, size = 36, months = 18,
            point_range = int2(1, 3))
    }

    function on_due(tag : int) {
        let year = tag - 4000
        for (i in 0..plan.first_grouped()) {
            self.run_event(plan.chained[i], 4000 + year * 10 + i)
        }
    }
}
