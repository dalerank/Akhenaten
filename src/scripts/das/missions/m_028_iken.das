module m_028_iken

require mission_base

let LINEN_REQUEST = 2030

// Mission 28 — Iken (Mirgissa), "Into Nubia". Rank 10 (Pharaoh).
//
// - A refused oil request brings an Egyptian raid; the copper request brings the series of Kushite raids 18, 19, 21,
//   22, 23 whatever its outcome (on_request_cleared).
// - Land points 1 to 8 go to the two points of the map in turn, 9 is the sea point.
// - The original gives Byblos no goods; timber and luxury goods are filled in so that its route is playable.
// - Route events name the city of the route: the city named in the original event is often wrong.
// - Tags: 1000 + i chained events, 2000 + i calendar events, 7000 + i Egyptian army; i and the raid ids are event
//   indices of the original scenario. The yearly linen request always has the tag 2030, without the year (run_event).
[mission(id = 28)]
struct Iken : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Iken"
        m.map_file = "data/maps/m_028_iken.map"
        m.briefing_speech = "Voice/Mission/228_mission.mp3"
        m.victory_speech = "Voice/Mission/228_victory.mp3"

        m.choice_title = int2(144, 61)
        m.choice.add(id = 30, name = "Heh", tooltip = int2(144, 62), pos = int2(620, 420))
        m.choice.add(id = 31, name = "Bubastis", tooltip = int2(144, 63), pos = int2(640, 480))

        m.player_rank = 10
        m.initial_funds.set(14000, 7000, 7000, 7000, 5250)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1600)
        m.debt_interest.set(0, 0, 0, 0, 0)

        m.goals.population = 6000
        m.goals.culture = 45
        m.goals.prosperity = 40
        m.goals.monuments = 11
        m.goals.kingdom = 80
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace,
            BuildingType.hunting_lodge, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.granite_quarry, BuildingType.gold_mine, BuildingType.copper_mine,
            BuildingType.large_obelisk, BuildingType.temple_osiris, BuildingType.shrine_osiris,
            BuildingType.temple_seth, BuildingType.shrine_seth, BuildingType.temple_bast, BuildingType.shrine_bast,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_seth, BuildingType.temple_complex_bast,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school, BuildingType.library
        ])

        m.entry_point = int2(70, 43)
        m.exit_point = int2(71, 42)
        m.river_entry_point = int2(98, 17)
        m.river_exit_point = int2(103, 12)
        m.disembark_points.set([(98, 23), (177, 100), (123, 67)])
        m.invasion_points_land.set([(221, 187), (152, 100)])
        m.invasion_points_sea.set([(109, 148), (183, 15)])
        m.predators.add(tile = int2(93, 187))
        m.predators.add(tile = int2(152, 165))
        m.predators.add(tile = int2(154, 50))
        m.prey.add(tile = int2(125, 20))
        m.prey.add(tile = int2(205, 101))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Iken", kind = EmpireCity.ours, idx = 4, pos = int2(735, 1380),
            produces = [Resource.figs, Resource.gamemeat, Resource.barley, Resource.flax],
            buys = [(Resource.weapons, NO_LIMIT), (Resource.timber, NO_LIMIT), (Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(780, 1332), route = 7,
            cost_to_open = 100, by_sea = true, sells = [(Resource.barley, 2500), (Resource.beer, 2500)],
            buys = [(Resource.timber, 2500), (Resource.granite, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(349, 1037),
            route = 9, cost_to_open = 685, sells = [(Resource.bricks, 2500), (Resource.timber, 2500)],
            buys = [(Resource.meat, 2500), (Resource.linen, 2500), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 2500), (Resource.granite, 1500)])
        m.cities.add(name = "Farafra Oasis", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(327, 831),
            route = 1, cost_to_open = 815, sells = [(Resource.clay, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Kebet", kind = EmpireCity.egyptian_trading, idx = 5, pos = int2(829, 900), route = 10,
            cost_to_open = 675, by_sea = true,
            sells = [(Resource.clay, 1500), (Resource.pottery, 1500), (Resource.granite, 4000),
                (Resource.copper, 1500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(545, 487),
            route = 6, cost_to_open = 1335, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 1, pos = int2(891, 68), route = 2,
            cost_to_open = 2000, sells = [(Resource.timber, 2500)],
            buys = [(Resource.linen, 2500), (Resource.luxury_goods, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 6, pos = int2(732, 1491), route = 5,
            cost_to_open = 150, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.linen, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian, idx = 7, pos = int2(635, 1130), route = 11)
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 9, pos = int2(578, 720), route = 4)
        m.cities.add(name = "Sawu", kind = EmpireCity.egyptian_trading, idx = 11, pos = int2(907, 834), route = 3,
            cost_to_open = 890, by_sea = true, sells = [(Resource.luxury_goods, 1500), (Resource.copper, 1500)],
            buys = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.weapons, 1500)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(811, 968), route = 8,
            cost_to_open = 570, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 2500)],
            buys = [(Resource.figs, 2500), (Resource.barley, 2500), (Resource.flax, 2500),
                (Resource.gamemeat, 2500)])

        m.routes.add(route = 1, points = [
            (344, 849), (342, 882), (355, 930), (351, 998), (385, 1086), (433, 1087), (438, 1071), (455, 1071),
            (474, 1079), (511, 1073), (553, 1081), (646, 1136), (656, 1217), (646, 1225), (645, 1257), (664, 1299),
            (674, 1305), (690, 1358), (718, 1376), (762, 1405)
        ])
        m.routes.add(route = 2, points = [
            (905, 92), (875, 236), (850, 318), (701, 497), (682, 523), (682, 549), (726, 609), (829, 704),
            (881, 773), (905, 816), (925, 850), (878, 882), (861, 899), (843, 920), (834, 959), (828, 998),
            (807, 1021), (753, 1063), (737, 1076), (719, 1083), (696, 1089), (679, 1099), (663, 1110), (658, 1124),
            (652, 1149), (660, 1174), (674, 1214), (683, 1229), (698, 1265), (705, 1279), (718, 1299), (733, 1333),
            (742, 1352), (746, 1362), (757, 1388), (761, 1420)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (920, 849), (914, 839), (889, 844), (865, 833), (853, 832), (802, 843), (801, 861), (816, 886),
            (812, 908), (823, 926), (828, 945), (816, 967), (832, 1016), (850, 1024), (860, 1036), (866, 1047),
            (878, 1076), (879, 1095), (881, 1120), (888, 1140), (883, 1159), (894, 1180), (893, 1195), (888, 1208),
            (904, 1227), (903, 1243), (874, 1309), (866, 1321), (841, 1303), (838, 1308), (815, 1330), (821, 1341),
            (794, 1373), (764, 1405)
        ])
        m.routes.add(route = 4, points = [(735, 1380), (578, 720)])
        m.routes.add(route = 5, points = [
            (747, 1506), (732, 1488), (730, 1483), (724, 1481), (719, 1483), (711, 1481), (706, 1476), (699, 1475),
            (704, 1467), (692, 1464), (706, 1459), (713, 1459), (718, 1456), (720, 1448), (728, 1441), (733, 1436),
            (757, 1412)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (576, 514), (587, 528), (589, 546), (592, 568), (594, 587), (600, 612), (584, 632), (583, 648),
            (569, 678), (570, 714), (567, 720), (577, 736), (596, 777), (597, 798), (615, 815), (645, 827),
            (663, 847), (702, 884), (720, 895), (746, 917), (759, 917), (774, 933), (788, 929), (798, 920),
            (814, 907), (829, 944), (817, 966), (832, 1014), (851, 1026), (870, 1053), (879, 1080), (881, 1104),
            (886, 1140), (881, 1167), (897, 1182), (893, 1198), (890, 1210), (905, 1224), (904, 1239), (881, 1295),
            (870, 1312), (861, 1321), (842, 1306), (814, 1328), (799, 1369), (757, 1406)
        ])
        m.routes.add(route = 7, by_sea = true, points = [(804, 1357), (766, 1405)])
        m.routes.add(route = 8, by_sea = true, points = [
            (823, 981), (836, 1015), (852, 1023), (866, 1040), (867, 1055), (878, 1066), (883, 1129), (883, 1165),
            (896, 1181), (890, 1214), (905, 1226), (897, 1257), (878, 1304), (855, 1322), (846, 1306), (814, 1325),
            (801, 1357), (765, 1406)
        ])
        m.routes.add(route = 9, points = [
            (369, 1059), (384, 1087), (434, 1086), (438, 1074), (455, 1073), (481, 1080), (518, 1071), (554, 1077),
            (647, 1132), (653, 1219), (646, 1226), (646, 1266), (665, 1303), (676, 1313), (692, 1361), (756, 1401)
        ])
        m.routes.add(route = 10, by_sea = true, points = [
            (836, 924), (826, 930), (829, 946), (817, 963), (831, 1011), (853, 1026), (864, 1044), (880, 1088),
            (880, 1100), (880, 1126), (886, 1138), (881, 1163), (897, 1178), (889, 1214), (905, 1226), (904, 1245),
            (875, 1305), (863, 1319), (848, 1307), (822, 1320), (797, 1371), (762, 1408)
        ])
        m.routes.add(route = 11, points = [(735, 1380), (635, 1130)])

        m.ornaments.add(pos = int2(539, 426), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(423, 651), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(487, 506), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(614, 714), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(631, 715), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(588, 459), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(515, 488), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(607, 526), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(499, 552), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(569, 595), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(615, 739), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(513, 525), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(581, 512), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(839, 984), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(793, 1309), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(812, 1194), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(382, 1031), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(881, 904), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(861, 903), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(817, 885), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(682, 882), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(838, 1091), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(848, 967), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(562, 563), image = "pharaoh_general/empire_bits_00123")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(688, 995))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_mirgissa"
        t.image_packs.set([
            Pack.enemy_kushite, Pack.enemy_egyptian, Pack.obelisk_extra, Pack.obelisk_x5_a, Pack.obelisk_x5_b,
            Pack.obelisk_x5_c, Pack.obelisk_x5_d, Pack.obelisk_x5_e, Pack.obelisk_x5_f
        ])
        t.empire_map = 13
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.kushite

        t.scenario_events.add(tag = 7027, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, months = 6, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7028, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7029, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, point = 8,
            target = EventAttack.food)

        t.chained_group("shared_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.gift_from_pharaoh, resource = Resource.copper, amount = 8,
            months = 2, subtype = EventSubtype.distant_battle)
        t.chained.add(tag = 1002, event = EventType.price_increase, resource = Resource.granite, amount = 55,
            months = 2)
        t.chained.add(tag = 1031, event = EventType.reputation_decrease, amount = 3, months = 2)
        t.chained.add(tag = 1032, event = EventType.reputation_decrease, amount = 10, months = 2)
        t.chained.add(tag = 1009, event = EventType.gift_from_pharaoh, resource = Resource.copper, amount = 16,
            months = 2, subtype = EventSubtype.distant_battle)
        t.chained.add(tag = 1033, event = EventType.gift_from_pharaoh, resource = Resource.copper, amount = 8,
            months = 2, ok = 1004)
        t.chained.add(tag = 1004, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Sawu", ok = 1035)
        t.chained.add(tag = 1035, event = EventType.demand_increase, resource = Resource.copper, amount = 9,
            months = 2, city = "Sawu")
        t.chained.add(tag = 1013, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Waset")
        t.chained.add(tag = 1015, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Waset")
        t.chained.add(tag = 1014, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.city_under_siege, city = "Sawu", ok = 1010)
        t.chained.add(tag = 1010, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.lost_trade_route, city = "Sawu", ok = 1011, ok_reason = EventReason.cyclical)
        t.chained.add(tag = 1011, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Sawu")
        t.chained.add(tag = 1017, event = EventType.reputation_decrease, amount = 35, months = 2)
        t.chained.add(tag = 1020, event = EventType.reputation_increase, amount = 15, months = 2,
            ok_reason = EventReason.incidentally)
        t.chained.add(tag = 1025, event = EventType.reputation_increase, amount = 25, months = 2, ok = 1024)
        t.chained.add(tag = 1024, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Kerma")

        t.gates.add(name = "linen_recurring", resource = Resource.linen)

        t.calendar.add(tag = 2000, event = EventType.request, year = 0, month = Month.march,
            resource = Resource.gamemeat, amount = 6, months = 12, city = "Farafra Oasis",
            sender = EventSender.city, ok = 1001, refused = 1002, late = 1001, done = "event0_gamemeat_done")
        t.calendar.add(tag = 2034, event = EventType.demand_decrease, year = 0, month = Month.october,
            resource = Resource.copper, amount = 5, city = "Kebet", done = "event34_demand_done")
        t.calendar.add(tag = 2016, event = EventType.request, year = 1, month = Month.february,
            resource = Resource.copper, amount = 200, months = 1, subtype = EventSubtype.city_generic_trouble,
            city = "Kharga Oasis", sender = EventSender.city, ok = 1017, refused = 1020, late = 1017,
            done = "event16_copper_done")
        t.calendar.add(tag = 2003, event = EventType.request, year = 1, month = Month.september,
            resource = Resource.oil, amount = 1168, months = 6, subtype = EventSubtype.construction_project,
            city = "Farafra Oasis", sender = EventSender.city, ok = 1001, late = 1001, done = "event3_oil_done")
        t.calendar.add(tag = 2008, event = EventType.request, year = 2, month = Month.april,
            resource = Resource.barley, amount = 7, months = 12, city = "Kerma", sender = EventSender.city,
            ok = 1009, refused = 1032, late = 1031, done = "event8_barley_done")
        t.calendar.add(tag = LINEN_REQUEST, event = EventType.request, year = 2, month = Month.september,
            every_year = true, resource = Resource.linen, amount = 10, months = 9, city = "Kebet",
            sender = EventSender.city, ok = 1033, refused = 1032, late = 1031, gate = "linen_recurring")
        t.calendar.add(tag = 2026, event = EventType.city_status_change, year = 3, month = Month.january,
            amount = 90, subtype = EventSubtype.new_trade_route, city = "Byblos", done = "event26_newtrade_done")
        t.calendar.add(tag = 2012, event = EventType.request, year = 7, month = Month.august,
            resource = Resource.weapons, amount = 15, months = 14, city = "Farafra Oasis",
            sender = EventSender.city, ok = 1013, refused = 1014, refused_reason = EventReason.direct_result,
            late = 1015, done = "event12_weapons_done")

        t.raids.add(key = "i6", id = 6, year = 2, month = Month.september, invader = EventInvader.beduins,
            size = 12, months = 6, point = 3)
        t.raids.add(key = "i7", id = 7, year = 10, month = Month.august, size = 12, months = 4, point = 9,
            warships = 2)
        t.raids.add(key = "i36", id = 36, year = 12, month = Month.october, invader = EventInvader.beduins,
            size = 64, months = 6, point_range = int2(1, 8))
        t.raids.add(key = "i37", id = 37, year = 15, month = Month.april, invader = EventInvader.beduins, size = 64,
            months = 6, point_range = int2(1, 8))
        t.raids.add(key = "i38", id = 38, year = 20, month = Month.november, invader = EventInvader.beduins,
            size = 64, months = 4, point_range = int2(1, 8))
        t.raids.add(key = "i39", id = 39, year = 23, month = Month.august, invader = EventInvader.beduins,
            size = 96, months = 6, point_range = int2(1, 8))
        t.raids.add(key = "i40", id = 40, year = 27, month = Month.january, invader = EventInvader.beduins,
            size = 96, months = 4, point_range = int2(1, 8))
        t.raids.add(key = "i5", id = 5, invader = EventInvader.egypt, size = 64, months = 6, point = 4,
            target = EventAttack.best_buildings)
        t.raids.add(key = "i18", id = 18, size = 32, months = 9, point = 9, warships = 5, next = "i19",
            next_delay = 3)
        t.raids.add(key = "i19", id = 19, size = 64, months = 12, point_range = int2(1, 3),
            target = EventAttack.food, next = "i21", next_delay = 3)
        t.raids.add(key = "i21", id = 21, size = 72, months = 12, point = 3, target = EventAttack.troops,
            next = "i22", next_delay = 9)
        t.raids.add(key = "i22", id = 22, size = 24, months = 9, point = 9, target = EventAttack.food, warships = 6,
            next = "i23", next_delay = 2)
        t.raids.add(key = "i23", id = 23, size = 96, months = 4, point = 3, fires = 1025)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 2003 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i5", 6)
        } elif (tag == 2016) {
            self.schedule_raid("i18", 6, outcome == RequestOutcome.refused ? 1020 : 1017)
        }
    }

    function run_event(row : mission_event_t; tag : int) {
        super.run_event(row, row.tag == LINEN_REQUEST ? LINEN_REQUEST : tag)
    }
}
