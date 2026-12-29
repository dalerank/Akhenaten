module m_029_sawu

require mission_base

// Mission 29 — Sawu (Mersa Gawasis), "On the Shores of the Red Sea". Rank 10 (Pharaoh).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The only land point takes every land raid, 9 is the sea point.
// - Iken, Buhen and Kerma have no goods here, unlike in the original, so their new routes are only a message.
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

        t.request(0, Resource.weapons, amount_range = int2(1, 4), year = 1, month = Month.february, months = 9,
            city = "Iken", ok = 1, refused = 3, late = 2)
        t.reputation(1, 10, delay = 1)
        t.reputation(2, -1, delay = 1)
        t.city_status(3, EventSubtype.city_fell_to_enemy, delay = 3, city = "Iken", ok = 5,
            ok_reason = EventReason.direct_result)
        t.event(4, EventType.gold_mine_collapse, year = 2, month = Month.september, amount_range = int2(10, 20))
        t.reputation(5, amount_range = int2(-19, -14), delay = 1, city = "Iken", ok = 9,
            ok_reason = EventReason.direct_result)
        t.request(6, Resource.linen, or_resources = [Resource.papyrus], amount_range = int2(10, 15), year = 3,
            month = Month.june, months = 10, city = "Dakhla Oasis", ok = 7, refused = 8, late = 2)
        t.reputation(7, 5, delay = 1)
        t.reputation(8, -15, delay = 1)
        t.request(9, Resource.weapons, amount_range = int2(15, 20), delay = 18, months = 12, city = "Iken", ok = 10,
            ok_reason = EventReason.direct_result, refused = 8, late = 11)
        t.city_status(10, EventSubtype.foreign_city_conquered, delay_range = int2(4, 6), city = "Iken", ok = 1,
            ok_reason = EventReason.direct_result)
        t.reputation(11, 5, delay = 12, ok = 10, ok_reason = EventReason.no_cause)
        t.request(12, Resource.pottery, amount_range = int2(20, 24), year = 2, month = Month.march, months = 12,
            city = "Buhen", ok = 13, ok_reason = EventReason.direct_result, refused = 8, late = 13)
        t.city_status(13, EventSubtype.new_trade_route, delay = 3, city = "Buhen")
        t.message(14, EventSubtype.msg_acknowledgement, delay = 12, city = "Buhen", ok = 13)
        t.event(15, EventType.clay_pit_flood, year = 3, month = Month.april, amount_range = int2(5, 10))
        t.request(16, Resource.troops, 16, year = 4, recurring = true, months = 18,
            subtype = EventSubtype.city_asks_for_troops, city = "Iken", ok = 1, refused = 3, late = 2, defeat = 8)
        t.city_status(17, EventSubtype.new_trade_route, year = 7, month = Month.august, recurring = true,
            city = "Iken")
        t.request(18, Resource.troops, 24, year = 7, month = Month.october, recurring = true, months = 18,
            subtype = EventSubtype.distant_battle, city = "Kerma", ok = 19, refused = 8, late = 8, defeat = 8)
        t.city_status(19, EventSubtype.new_trade_route, delay = 9, city = "Kerma")
        t.message(20, EventSubtype.msg_battle_won, delay = 9, city = "Kerma", ok = 19)
        t.request(21, Resource.beer, amount_range = int2(20, 32), year = 9, recurring = true, months = 18,
            subtype = EventSubtype.festival, city = "Men-nefer", ok = 7, refused = 8, late = 2)
        t.request(22, Resource.linen, or_resources = [Resource.papyrus, Resource.beer], amount_range = int2(10, 20),
            year = 11, month = Month.may, recurring = true, months = 12,
            cities = ["Itjtawy", "", "Iken", "Pwenet", "Kerma", "Menat Khufu", "Buhen", "Waset", "Dakhla Oasis"],
            ok = 7, refused = 8, late = 2)
        t.invasion(23, EventInvader.beduins, amount_range = int2(8, 10), year = 4, month = Month.november, months = 8,
            point = 3)
        t.invasion(24, EventInvader.enemy, 5, year = 12, months = 12, point = 9, target = EventAttack.troops,
            warships = 2)
        t.invasion(25, EventInvader.beduins, amount_range = int2(8, 12), year = 20, months = 8, point = 1,
            point_range = int2(1, 2))
        t.invasion(26, EventInvader.enemy, amount_range = int2(8, 12), year = 23, month = Month.december, months = 12,
            point = 9, target = EventAttack.food, warships = 2)
        t.invasion(27, EventInvader.beduins, amount_range = int2(8, 12), year = 30, recurring = true, months = 8,
            point = 1, point_range = int2(1, 2))
        t.invasion(28, EventInvader.enemy, amount_range = int2(8, 12), year = 45, month = Month.may, recurring = true,
            months = 12, point = 9, target = EventAttack.troops, warships = 2)
        t.message(29, EventSubtype.msg_acknowledgement, delay = 2, city = "Dakhla Oasis", ok = 7)
        t.message(30, EventSubtype.msg_acknowledgement, delay = 2, city = "Dakhla Oasis", ok = 2)
        t.message(31, EventSubtype.msg_acknowledgement, delay = 3, city = "Iken", ok = 1)
        t.invasion(32, EventInvader.egypt, 40, by_favour = true, months = 6, point = 5, point_range = int2(1, 8),
            ok = 33, ok_reason = EventReason.specific)
        t.invasion(33, EventInvader.egypt, 40, point = 3, ok = 34, ok_reason = EventReason.specific)
        t.invasion(34, EventInvader.egypt, 40, point = 8)
    }
}
