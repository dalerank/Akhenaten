module m_029_sawu

require mission_base

// Mission 29 — Sawu (Mersa Gawasis), "On the Shores of the Red Sea". Rank 10 (Pharaoh).
//
// - The only land point takes every land raid, 9 is the sea point.
// - The original gives Buhen and Kerma no goods, so their new routes are only a message.
// - The two beer requests share one gate: neither comes while the other is open.
// - Tags: 1000 + i chained events, 2000 + i one-time events, 3000 + i * 100 + year yearly requests, 7000 + i Egyptian
//   army; i and the raid ids are event indices of the original scenario.
[mission(id = 29)]
struct Sawu : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Sawu"
        m.map_file = "data/maps/m_029_sawu.map"
        m.briefing_speech = "Voice/Mission/229_mission.mp3"
        m.victory_speech = "Voice/Mission/229_victory.mp3"

        m.choice_title = int2(144, 61)
        m.choice.add(id = 30, name = "Heh", tooltip = int2(144, 62), pos = int2(620, 420))
        m.choice.add(id = 31, name = "Bubastis", tooltip = int2(144, 63), pos = int2(640, 480))

        m.player_rank = 10
        m.initial_funds.set(16000, 8000, 8000, 8000, 6000)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1500)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 8000
        m.goals.culture = 65
        m.goals.prosperity = 65
        m.goals.monuments = 21
        m.goals.kingdom = 75
        m.goals.housing_level = 17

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
            BuildingType.mud_tower, BuildingType.tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.fishing_wharf, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm,
            BuildingType.chickpeas_farm, BuildingType.henna_farm, BuildingType.clay_pit, BuildingType.reed_gatherer,
            BuildingType.stone_quarry, BuildingType.granite_quarry, BuildingType.gold_mine, BuildingType.copper_mine,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_bast, BuildingType.shrine_bast, BuildingType.temple_complex_ra,
            BuildingType.temple_complex_ptah, BuildingType.temple_complex_bast, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library,
            BuildingType.mausoleum, BuildingType.small_mudbrick_pyramid
        ])
        m.burial_provisions.set([
            (Resource.weapons, 12), (Resource.pottery, 4), (Resource.linen, 16), (Resource.papyrus, 16)
        ])

        m.entry_point = int2(44, 128)
        m.exit_point = int2(98, 155)
        m.river_entry_point = int2(103, 19)
        m.river_exit_point = int2(99, 15)
        m.disembark_points.set([(126, 54), (95, 50), (43, 85)])
        m.fishing_points.set([(82, 15), (151, 80), (25, 97)])
        m.invasion_points_land.set([(13, 100)])
        m.invasion_points_sea.set([(74, 16)])
        m.predators.add(tile = int2(64, 86))
        m.predators.add(tile = int2(126, 112))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Sawu", kind = EmpireCity.ours, idx = 13, pos = int2(907, 834),
            produces = [Resource.chickpeas, Resource.fish, Resource.clay, Resource.granite, Resource.copper])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(349, 1037),
            route = 9, cost_to_open = 725, sells = [(Resource.straw, 4000), (Resource.timber, 2500)],
            buys = [(Resource.meat, 2500), (Resource.linen, 2500), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 4000), (Resource.granite, 2500)])
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(586, 555), route = 1,
            cost_to_open = 600,
            sells = [(Resource.meat, 2500), (Resource.straw, 4000), (Resource.pottery, 2500), (Resource.flax, 4000),
                (Resource.papyrus, 2500)], buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(545, 487),
            route = 10, cost_to_open = 700, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 1500), (Resource.reeds, 4000)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 1500),
                (Resource.beer, 2500), (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian_trading, idx = 10, pos = int2(578, 720),
            route = 6, cost_to_open = 430, sells = [(Resource.stone, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.limestone, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 12, pos = int2(1133, 1325),
            route = 4, cost_to_open = 660, by_sea = true, sells = [(Resource.luxury_goods, 2500)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(811, 968), route = 8,
            cost_to_open = 300,
            sells = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.stone, 2500),
                (Resource.limestone, 2500), (Resource.granite, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian_trading, idx = 32, pos = int2(784, 1186),
            route = 14, cost_to_open = 500,
            sells = [(Resource.gamemeat, 2500), (Resource.gems, 2500), (Resource.timber, 2500),
                (Resource.granite, 2500), (Resource.sandstone, 4000)],
            buys = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 0, pos = int2(766, 1345), route = 7,
            cost_to_open = 900, by_sea = true)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 7, pos = int2(732, 1491), route = 5,
            by_sea = true)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 1, pos = int2(891, 68))
        m.cities.add(name = "Iken", kind = EmpireCity.egyptian, idx = 3, pos = int2(735, 1380), route = 3,
            cost_to_open = 1000)
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 5, pos = int2(896, 233))
        m.cities.add(name = "Kebet", kind = EmpireCity.egyptian, idx = 6, pos = int2(829, 900))
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian, idx = 8, pos = int2(644, 1135))

        m.routes.add(route = 1, points = [
            (590, 577), (636, 588), (728, 610), (737, 619), (748, 628), (771, 647), (789, 665), (801, 677),
            (811, 686), (822, 696), (835, 702), (839, 712), (843, 725), (852, 736), (876, 767), (885, 776),
            (905, 797), (910, 816), (893, 835), (898, 857), (930, 861)
        ])
        m.routes.add(route = 3, points = [
            (754, 1394), (776, 1400), (784, 1397), (789, 1382), (809, 1340), (810, 1339), (826, 1317), (849, 1306),
            (865, 1316), (878, 1302), (905, 1233), (894, 1213), (889, 1209), (894, 1196), (891, 1192), (895, 1179),
            (888, 1167), (886, 1136), (879, 1127), (877, 1107), (883, 1099), (875, 1086), (879, 1071), (874, 1056),
            (866, 1051), (864, 1035), (849, 1021), (831, 1011), (823, 998), (817, 966), (817, 956), (830, 941),
            (813, 906), (816, 888), (801, 856), (800, 837), (862, 833), (890, 843), (897, 843), (924, 852)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (1145, 1341), (1171, 1328), (1167, 1311), (1165, 1290), (1160, 1283), (1157, 1263), (1161, 1253),
            (1157, 1248), (1144, 1242), (1115, 1209), (1104, 1198), (1081, 1121), (1091, 1083), (1084, 1071),
            (1072, 1059), (1058, 1037), (1059, 1017), (1045, 985), (1036, 949), (1020, 919), (1007, 906), (993, 899),
            (974, 876), (965, 861), (936, 862)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (734, 1497), (728, 1483), (709, 1481), (694, 1464), (719, 1457), (720, 1447), (726, 1444), (730, 1439),
            (762, 1414), (775, 1400), (783, 1396), (793, 1369), (809, 1339), (824, 1318), (846, 1304), (868, 1321),
            (894, 1261), (907, 1232), (897, 1214), (887, 1208), (890, 1200), (895, 1194), (892, 1179), (882, 1160),
            (886, 1135), (876, 1111), (883, 1099), (874, 1090), (878, 1073), (871, 1056), (862, 1047), (862, 1033),
            (848, 1019), (829, 1009), (817, 968), (817, 957), (828, 943), (817, 910), (813, 907), (815, 887),
            (811, 872), (801, 854), (798, 838), (862, 831), (877, 840), (904, 843), (935, 850)
        ])
        m.routes.add(route = 6, points = [
            (606, 743), (623, 747), (644, 757), (658, 763), (681, 781), (698, 794), (702, 806), (710, 819),
            (729, 824), (738, 829), (747, 833), (756, 833), (767, 834), (794, 837), (796, 837), (809, 834),
            (813, 833), (833, 833), (840, 834), (850, 834), (859, 838), (865, 843), (872, 846), (884, 848),
            (892, 849), (914, 857), (925, 858), (926, 858)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (796, 1354), (806, 1343), (812, 1336), (816, 1330), (833, 1314), (847, 1304), (862, 1319), (874, 1307),
            (882, 1294), (891, 1262), (900, 1250), (901, 1242), (907, 1228), (900, 1216), (889, 1210), (888, 1202),
            (898, 1196), (890, 1191), (896, 1179), (881, 1160), (886, 1134), (878, 1107), (884, 1100), (874, 1088),
            (879, 1070), (866, 1051), (864, 1049), (848, 1019), (832, 1010), (824, 993), (817, 962), (830, 943),
            (823, 923), (812, 907), (817, 887), (802, 858), (797, 834), (856, 833), (879, 839), (898, 842),
            (933, 851)
        ])
        m.routes.add(route = 8, points = [
            (837, 980), (845, 958), (849, 945), (849, 912), (876, 898), (893, 892), (922, 880), (929, 863)
        ])
        m.routes.add(route = 9, points = [
            (367, 1055), (409, 1049), (416, 1056), (451, 1068), (484, 1076), (510, 1099), (542, 1117), (591, 1131),
            (640, 1144), (659, 1146), (684, 1123), (692, 1080), (689, 1054), (691, 1035), (703, 1027), (717, 1022),
            (728, 1019), (736, 1012), (763, 1004), (779, 998), (804, 991), (812, 989), (837, 980), (848, 952),
            (848, 928), (848, 914), (854, 907), (920, 882), (921, 877), (924, 871)
        ])
        m.routes.add(route = 10, by_sea = true, points = [
            (571, 503), (591, 510), (617, 511), (637, 507), (654, 511), (672, 522), (692, 521), (698, 542),
            (712, 555), (730, 574), (732, 596), (744, 611), (762, 624), (785, 640), (814, 669), (827, 686),
            (850, 698), (865, 718), (868, 743), (885, 762), (907, 785), (918, 799), (925, 817), (932, 831),
            (937, 855)
        ])
        m.routes.add(route = 14, points = [
            (805, 1201), (811, 1175), (818, 1147), (807, 1133), (809, 1127), (816, 1111), (816, 1098), (814, 1089),
            (813, 1056), (816, 1049), (817, 1033), (810, 1017), (808, 983), (810, 983), (838, 981), (843, 961),
            (849, 943), (849, 920), (857, 907), (894, 886), (900, 887), (929, 863)
        ])

        m.ornaments.add(pos = int2(539, 424), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(421, 650), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(492, 517), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(615, 710), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(633, 706), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(593, 455), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(510, 485), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(595, 519), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(504, 554), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(566, 590), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(623, 733), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(519, 535), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(574, 503), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(552, 558), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(815, 890), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(685, 885), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(841, 1086), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(846, 965), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(843, 980), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(385, 1036), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(778, 1325), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(816, 1191), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(880, 900), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(862, 900), image = "pharaoh_general/empire_bits_00121")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(680, 997))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_mersa_gawasis"
        t.image_packs.set([Pack.enemy_canaanite, Pack.enemy_egyptian])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.canaanite

        t.scenario_events.add(tag = 7032, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, months = 6, point = 5,
            point_range = int2(1, 8), ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7033, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, point = 3, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7034, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, point = 8)

        t.chained_group("shared_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.reputation_increase, amount = 10, months = 2)
        t.chained.add(tag = 1002, event = EventType.reputation_decrease, amount = 1, months = 2)
        t.chained.add(tag = 1007, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1008, event = EventType.reputation_decrease, amount = 15, months = 2)
        t.chained.add(tag = 1013, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Buhen")
        t.chained.add(tag = 1019, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Kerma")

        t.chained_group("kerma_chain_leaves_wired")
        t.chained.add(tag = 1010, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Iken", ok = 1001)
        t.chained.add(tag = 1011, event = EventType.reputation_increase, amount = 5, months = 2, ok = 1010)
        t.chained.add(tag = 1009, event = EventType.request, resource = Resource.weapons, amount = 17, months = 12,
            city = "Iken", sender = EventSender.city, ok = 1010, ok_reason = EventReason.direct_result,
            refused = 1008, late = 1011)
        t.chained.add(tag = 1005, event = EventType.reputation_decrease, amount = 18, months = 2, ok = 1009,
            ok_reason = EventReason.direct_result)
        t.chained.add(tag = 1003, event = EventType.city_status_change, amount = 10, months = 2,
            subtype = EventSubtype.city_fell_to_enemy, city = "Kerma", ok = 1005)

        t.gates.add(name = "troops_recurring", resource = Resource.troops)
        t.gates.add(name = "henna_recurring", resource = Resource.henna)
        t.gates.add(name = "beer_recurring", resource = Resource.beer)

        t.calendar.add(tag = 2000, event = EventType.request, year = 1, month = Month.february,
            resource = Resource.weapons, amount = 2, months = 9, city = "Kebet", sender = EventSender.city,
            ok = 1001, refused = 1003, late = 1002, done = "event0_weapons_done")
        t.calendar.add(tag = 2012, event = EventType.request, year = 2, month = Month.march,
            resource = Resource.pottery, amount = 22, months = 12, city = "Iken", sender = EventSender.city,
            ok = 1013, refused = 1008, late = 1013, done = "event12_pottery_done")
        t.calendar.add(tag = 2004, event = EventType.gold_mine_collapse, year = 2, month = Month.september,
            amount = 11, done = "event4_gold_mine_done")
        t.calendar.add(tag = 2015, event = EventType.clay_pit_flood, year = 3, month = Month.april, amount = 7,
            done = "event15_clay_pit_done")
        t.calendar.add(tag = 2006, event = EventType.request, year = 3, month = Month.june,
            resource = Resource.linen, amount = 11, months = 10, city = "Itjtawy", sender = EventSender.city,
            ok = 1007, refused = 1008, late = 1002, done = "event6_linen_done")
        t.calendar.add(tag = 4600, event = EventType.request, year = 4, month = Month.january, every_year = true,
            resource = Resource.troops, amount = 16, months = 18, subtype = EventSubtype.city_asks_for_troops,
            city = "Iken", sender = EventSender.city, ok = 1001, refused = 1003, late = 1002, defeat = 1008,
            gate = "troops_recurring", done = "event16_troops_last_year")
        t.calendar.add(tag = 4800, event = EventType.request, year = 7, month = Month.october, every_year = true,
            resource = Resource.henna, amount = 24, months = 18, subtype = EventSubtype.distant_battle,
            city = "Iken", sender = EventSender.city, ok = 1019, refused = 1008, late = 1008, defeat = 1008,
            gate = "henna_recurring", done = "event18_henna_last_year")
        t.calendar.add(tag = 5100, event = EventType.request, year = 9, month = Month.january, every_year = true,
            resource = Resource.beer, amount = 21, months = 18, subtype = EventSubtype.festival, city = "Jericho",
            sender = EventSender.city, ok = 1007, refused = 1008, late = 1002, gate = "beer_recurring",
            done = "event21_beer_last_year")
        t.calendar.add(tag = 5200, event = EventType.request, year = 11, month = Month.may, every_year = true,
            resource = Resource.beer, amount = 15, months = 12, city = "Jericho", sender = EventSender.city,
            ok = 1007, refused = 1008, late = 1002, gate = "beer_recurring", done = "event22_beer_last_year")

        t.raids.add(key = "i23", id = 23, year = 4, month = Month.november, invader = EventInvader.beduins,
            size = 9, months = 8, point = 3)
        t.raids.add(key = "i24", id = 24, year = 12, month = Month.january, size = 5, months = 12, point = 9,
            target = EventAttack.troops, warships = 2)
        t.raids.add(key = "i25", id = 25, year = 20, month = Month.january, invader = EventInvader.beduins,
            size = 8, months = 8, point_range = int2(1, 2))
        t.raids.add(key = "i26", id = 26, year = 23, month = Month.december, size = 8, months = 12, point = 9,
            target = EventAttack.food, warships = 2)
        t.raids.add(key = "i27", id = 27, year = 30, month = Month.january, invader = EventInvader.beduins,
            size = 9, months = 8, point_range = int2(1, 2), recurring = true)
        t.raids.add(key = "i28", id = 28, year = 45, month = Month.may, size = 9, months = 12, point = 9,
            target = EventAttack.troops, warships = 2, recurring = true)
    }
}
