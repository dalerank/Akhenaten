module m_030_heh

require mission_base

// Mission 30 — Heh (Semna), "The Gauntlet". Rank 10 (Pharaoh).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - Land points 1 to 8 go to the two points of the map in turn, 9 and 10 are sea points.
// - The original gives Men-nefer, Itjtawy, Baki and Sawu no goods; goods are filled in (Baki sells sandstone, as the
//   briefing says).
[mission(id = 30)]
struct Heh : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Heh"
        m.map_file = "data/maps/m_030_heh.map"
        m.briefing_speech = "Voice/Mission/230_mission.mp3"
        m.victory_speech = "Voice/Mission/230_victory.mp3"

        m.choice_title = int2(144, 64)
        m.choice.add(id = 32, name = "Khmun", tooltip = int2(144, 65), pos = int2(620, 420))
        m.choice.add(id = 33, name = "Sauty", tooltip = int2(144, 66), pos = int2(640, 480))

        m.player_rank = 10
        m.initial_funds.set(11000, 5500, 5500, 5500, 4125)
        m.rescue_loans.set(0, 0, 0, 0, 0)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 6000
        m.goals.culture = 50
        m.goals.prosperity = 45
        m.goals.monuments = 15
        m.goals.kingdom = 60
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
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm,
            BuildingType.pomegranates_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm,
            BuildingType.stone_quarry, BuildingType.sandstone_quarry, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.gemstone_mine, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_seth,
            BuildingType.shrine_seth, BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra,
            BuildingType.temple_complex_seth, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library, BuildingType.mausoleum
        ])
        m.burial_provisions.set([
            (Resource.weapons, 16), (Resource.pottery, 8), (Resource.beer, 8), (Resource.gems, 16)
        ])

        m.entry_point = int2(45, 24)
        m.exit_point = int2(44, 25)
        m.river_entry_point = int2(68, 3)
        m.river_exit_point = int2(75, 7)
        m.disembark_points.set([(80, 84), (54, 67), (61, 46)])
        m.invasion_points_land.set([(80, 123), (112, 71)])
        m.invasion_points_sea.set([(127, 84), (95, 4)])
        m.predators.add(tile = int2(12, 72))
        m.predators.add(tile = int2(100, 33))
        m.predators.add(tile = int2(100, 40))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Heh", kind = EmpireCity.ours, idx = 3, pos = int2(689, 1416),
            produces = [Resource.chickpeas, Resource.pomegranates, Resource.gems, Resource.luxury_goods],
            buys = [(Resource.weapons, NO_LIMIT), (Resource.pottery, NO_LIMIT), (Resource.beer, NO_LIMIT),
                (Resource.linen, NO_LIMIT), (Resource.timber, NO_LIMIT), (Resource.papyrus, NO_LIMIT),
                (Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(766, 1345), route = 5,
            cost_to_open = 150, by_sea = true, sells = [(Resource.barley, 2500), (Resource.beer, 2500)],
            buys = [(Resource.timber, 2500), (Resource.granite, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 1, pos = int2(891, 68), route = 1,
            cost_to_open = 1000, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, NO_LIMIT), (Resource.copper, 1500)],
            buys = [(Resource.gems, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(349, 1037),
            route = 2, cost_to_open = 500, sells = [(Resource.bricks, 1500), (Resource.timber, 1500)],
            buys = [(Resource.meat, 1500), (Resource.linen, 1500), (Resource.luxury_goods, 1500),
                (Resource.papyrus, 1500), (Resource.granite, 1500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 10, pos = int2(1133, 1325),
            route = 4, cost_to_open = 500, sells = [(Resource.luxury_goods, 1500)])
        m.cities.add(name = "Iken", kind = EmpireCity.egyptian, idx = 4, pos = int2(735, 1380), by_sea = true)
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian, idx = 5, pos = int2(584, 555), route = 6,
            cost_to_open = 1400, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 2500)],
            buys = [(Resource.chickpeas, 2500), (Resource.pomegranates, 2500), (Resource.gems, 2500),
                (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Kebet", kind = EmpireCity.egyptian, idx = 6, pos = int2(829, 900), by_sea = true)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 7, pos = int2(545, 487), route = 15,
            cost_to_open = 1000, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 8, pos = int2(578, 720), route = 9,
            by_sea = true)
        m.cities.add(name = "Sawu", kind = EmpireCity.egyptian, idx = 11, pos = int2(907, 834), route = 3,
            cost_to_open = 1250, by_sea = true, sells = [(Resource.luxury_goods, 1500), (Resource.copper, 1500)],
            buys = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.weapons, 1500)])
        m.cities.add(name = "Toshka", kind = EmpireCity.egyptian, idx = 12, pos = int2(789, 1298), by_sea = true)
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 13, pos = int2(811, 968), route = 8)
        m.cities.add(name = "Baki", kind = EmpireCity.foreign, idx = 31, pos = int2(914, 1215), route = 7,
            cost_to_open = 500, by_sea = true, sells = [(Resource.sandstone, 2500)])

        m.routes.add(route = 1, by_sea = true, points = [
            (909, 87), (868, 104), (831, 203), (803, 296), (696, 354), (640, 358), (592, 402), (556, 476),
            (583, 526), (586, 546), (592, 562), (596, 600), (568, 711), (571, 731), (588, 763), (599, 798),
            (778, 936), (816, 909), (829, 941), (816, 963), (832, 1011), (843, 1022), (858, 1031), (865, 1046),
            (876, 1067), (893, 1195), (905, 1232), (900, 1250), (857, 1328), (848, 1306), (819, 1323), (774, 1405),
            (715, 1446), (663, 1399)
        ])
        m.routes.add(route = 2, points = [(364, 1055), (664, 1400), (713, 1446), (702, 1444)])
        m.routes.add(route = 3, by_sea = true, points = [
            (924, 851), (883, 842), (856, 833), (801, 841), (802, 860), (816, 908), (829, 942), (815, 968),
            (833, 1013), (861, 1035), (877, 1067), (896, 1201), (905, 1236), (864, 1318), (848, 1307), (817, 1326),
            (779, 1397), (743, 1431), (715, 1446), (725, 1424)
        ])
        m.routes.add(route = 4, points = [(1153, 1342), (1014, 1480), (844, 1469), (715, 1447), (714, 1447)])
        m.routes.add(route = 5, by_sea = true, points = [
            (789, 1364), (782, 1398), (745, 1430), (715, 1448), (710, 1453)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (589, 576), (601, 608), (582, 644), (567, 711), (595, 798), (776, 936), (816, 908), (829, 945),
            (817, 967), (833, 1012), (862, 1037), (864, 1051), (879, 1068), (905, 1233), (865, 1320), (849, 1307),
            (818, 1324), (781, 1398), (746, 1430), (714, 1448), (716, 1448)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (926, 1229), (906, 1232), (865, 1319), (850, 1306), (816, 1327), (781, 1398), (715, 1447), (714, 1448)
        ])
        m.routes.add(route = 8, by_sea = true, points = [(689, 1416), (811, 968)])
        m.routes.add(route = 9, by_sea = true, points = [
            (593, 741), (595, 776), (600, 804), (661, 840), (775, 925), (821, 900), (832, 928), (837, 944),
            (827, 986), (840, 1010), (867, 1041), (879, 1080), (905, 1234), (868, 1315), (839, 1308), (819, 1326),
            (781, 1392), (714, 1452)
        ])
        m.routes.add(route = 12, by_sea = true, points = [
            (885, 1281), (879, 1302), (863, 1319), (862, 1319), (849, 1305), (827, 1320), (811, 1338), (803, 1345),
            (792, 1359), (789, 1373), (784, 1387), (781, 1394), (775, 1403), (767, 1412), (762, 1417), (755, 1424),
            (750, 1425), (740, 1431), (735, 1435), (727, 1441), (722, 1444), (716, 1445), (715, 1446)
        ])
        m.routes.add(route = 13, by_sea = true, points = [
            (715, 1446), (781, 1397), (823, 1322), (849, 1307), (865, 1321), (905, 1229), (878, 1067), (836, 1012),
            (817, 963), (830, 946), (817, 910), (817, 910)
        ])
        m.routes.add(route = 14, points = [
            (716, 1446), (670, 1240), (645, 1037), (620, 853), (617, 824), (604, 811), (595, 803), (593, 800),
            (597, 794), (597, 795)
        ])
        m.routes.add(route = 15, by_sea = true, points = [
            (716, 1445), (781, 1392), (834, 1312), (851, 1307), (864, 1320), (908, 1236), (874, 1061), (835, 1013),
            (817, 964), (830, 941), (814, 907), (778, 936), (595, 795), (566, 711), (581, 641), (602, 609),
            (585, 526), (585, 526)
        ])
        m.routes.add(route = 25, by_sea = true, points = [
            (903, 1221), (901, 1246), (887, 1278), (880, 1294), (874, 1311), (858, 1319), (851, 1311), (841, 1306),
            (828, 1316), (812, 1335), (801, 1350), (794, 1364), (786, 1379), (780, 1396), (763, 1413), (743, 1430),
            (710, 1453)
        ])
        m.routes.add(route = 26, by_sea = true, points = [
            (901, 1568), (889, 1577), (870, 1582), (869, 1583), (861, 1586), (855, 1590), (835, 1587), (815, 1583),
            (811, 1580), (794, 1576), (785, 1566), (778, 1562), (765, 1556), (759, 1550), (752, 1539), (743, 1532),
            (736, 1526), (732, 1524), (728, 1521), (713, 1505), (715, 1502), (731, 1503), (732, 1485), (717, 1479),
            (712, 1481), (701, 1473), (714, 1453)
        ])
        m.routes.add(route = 27, points = [
            (920, 1594), (859, 1594), (797, 1587), (798, 1558), (797, 1538), (796, 1519), (793, 1508), (790, 1498),
            (784, 1486), (772, 1478), (739, 1483), (734, 1472), (722, 1457)
        ])

        m.ornaments.add(pos = int2(534, 426), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(418, 650), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(485, 514), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(547, 566), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(615, 712), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(634, 714), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(511, 485), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(590, 457), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(600, 512), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(499, 557), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(569, 598), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(614, 739), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(511, 533), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(577, 495), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(847, 976), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(825, 1194), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(781, 1324), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(380, 1041), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(881, 901), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(861, 901), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(819, 883), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(670, 889), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(842, 1089), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(842, 961), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(725, 1386), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(877, 843), image = "pharaoh_general/empire_bits_00125")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(691, 997))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_semna"
        t.image_packs.set([Pack.enemy_nubian, Pack.enemy_egyptian])
        t.empire_map = 20
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        self.events_0_to_19(t)
        self.events_20_to_37(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.price(0, Resource.gems, amount_range = int2(-4, -1), year = 0, month = Month.august, ok = 1,
            ok_reason = EventReason.no_cause)
        t.request(1, Resource.troops, 16, delay = 12, months = 9, subtype = EventSubtype.city_asks_for_troops,
            city = "Men-nefer", ok = 3, refused = 4, late = 4, defeat = 4)
        t.city_status(2, EventSubtype.new_trade_route, delay = 9, city = "Men-nefer")
        t.reputation(3, 2, delay = 3, ok = 2)
        t.reputation(4, amount_range = int2(-4, -1), delay = 3, ok = 1)
        t.price(5, Resource.timber, -10, year = 2, ok = 6, ok_reason = EventReason.no_cause)
        t.request(6, Resource.troops, 24, delay_range = int2(6, 12), months = 9,
            subtype = EventSubtype.city_asks_for_troops, city = "Itjtawy", ok = 7, refused = 8, late = 8, defeat = 8)
        t.reputation(7, amount_range = int2(2, 5), delay = 3, ok = 9)
        t.reputation(8, amount_range = int2(-4, -2), delay = 3, ok = 6)
        t.city_status(9, EventSubtype.new_trade_route, delay = 9, city = "Itjtawy")
        t.request(10, Resource.troops, amount_range = int2(24, 32), year = 3, month = Month.may, months = 9,
            subtype = EventSubtype.city_asks_for_troops, city = "Menat Khufu", ok = 12, refused = 11, late = 11,
            defeat = 11)
        t.reputation(11, amount_range = int2(-9, -4), delay = 3)
        t.gift(12, Resource.chickpeas, 32, delay = 3, city = "Menat Khufu")
        t.request(13, Resource.troops, 40, delay = 2, months = 12, subtype = EventSubtype.distant_battle,
            city = "Baki", ok = 16, refused = 15, late = 15, defeat = 15)
        t.price(14, Resource.timber, 10, year = 5, month = Month.november, ok = 13)
        t.reputation(15, amount_range = int2(-9, -4), delay = 3, ok = 13)
        t.city_status(16, EventSubtype.foreign_city_conquered, delay = 3, city = "Baki", ok = 17)
        t.city_status(17, EventSubtype.new_trade_route, delay = 3, city = "Baki", ok = 19)
        t.invasion(18, EventInvader.enemy, 16, year = 6, month = Month.december, months = 6, point = 10, warships = 2)
        t.city_status(19, EventSubtype.new_trade_route, delay_range = int2(24, 36), city = "Sawu")
    }

    function events_20_to_37(var t : mission_timeline_t) {
        t.invasion(20, EventInvader.enemy, amount_range = int2(36, 48), year = 8, month = Month.may, months = 9,
            point = 9, warships = 6)
        t.invasion(21, EventInvader.enemy, 40, year = 10, months = 9, point = 9, warships = 4)
        t.invasion(22, EventInvader.enemy, 40, year = 12, month = Month.july, months = 9, point = 1,
            point_range = int2(1, 3), ok = 23, ok_reason = EventReason.specific)
        t.invasion(23, EventInvader.enemy, 20, point = 9, warships = 2)
        t.invasion(24, EventInvader.enemy, 60, year = 16, months = 9, point = 9, warships = 6)
        t.invasion(25, EventInvader.enemy, 40, year = 19, month = Month.july, months = 12, point = 2,
            point_range = int2(1, 8))
        t.gift(26, Resource.sandstone, 32, year = 12, month = Month.october, city = "Baki")
        t.invasion(27, EventInvader.enemy, amount_range = int2(16, 32), year_range = int2(21, 25), months = 3,
            point = 8)
        t.invasion(28, EventInvader.enemy, amount_range = int2(16, 24), year_range = int2(8, 15), recurring = true,
            months = 6, point = 6, point_range = int2(1, 8))
        t.invasion(29, EventInvader.enemy, 72, year = 40, months = 12, point = 3, point_range = int2(1, 8))
        t.invasion(30, EventInvader.enemy, 72, year = 50, month = Month.august, months = 12, point = 9, warships = 6)
        t.invasion(31, EventInvader.enemy, 72, year = 60, month = Month.november, months = 12, point = 9,
            warships = 7)
        t.request(32, Resource.chickpeas, amount_range = int2(12, 16), year_range = int2(9, 14), month = Month.july,
            months = 12, subtype = EventSubtype.famine, cities = ["Buhen", "Itjtawy"], ok = 33, refused = 34,
            late = 34)
        t.reputation(33, 10, delay = 6)
        t.reputation(34, amount_range = int2(-7, -4), delay = 6)
        t.invasion(35, EventInvader.egypt, 60, by_favour = true, months = 9, point = 4, point_range = int2(4, 5),
            ok = 36, ok_reason = EventReason.specific)
        t.invasion(36, EventInvader.egypt, 60, point = 6)
        t.demand_rises(37, Resource.timber, year = 5, city = "Byblos")
    }
}
