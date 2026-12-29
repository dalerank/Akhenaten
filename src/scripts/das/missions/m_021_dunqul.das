module m_021_dunqul

require mission_base

// Mission 21 — Dunqul Oasis (Dunqul), "The Kushite Threat". Rank 8 (Chancellor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The map has no invasion, river or disembark points, so raids come in by the map exit.
// - Djedu, Iunet, Nekhen, Saqqara and Dakhla Oasis have no goods here, unlike in the original, so opening their
//   routes adds no trade.
[mission(id = 21)]
struct Dunqul : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Dunqul"
        m.map_file = "data/maps/m_021_dunqul.map"
        m.briefing_speech = "Voice/Mission/221_mission.mp3"
        m.victory_speech = "Voice/Mission/221_victory.mp3"

        m.choice_title = int2(144, 49)
        m.choice.add(id = 23, name = "Thinis", tooltip = int2(144, 50), pos = int2(620, 420))
        m.choice.add(id = 24, name = "Waset", tooltip = int2(144, 51), pos = int2(640, 480))

        m.player_rank = 8
        m.initial_funds.set(12000, 6000, 6000, 6000, 4500)
        m.rescue_loans.set(3000, 2000, 1500, 1000, 800)
        m.debt_interest.set(5, 10, 15, 20, 25)

        m.goals.population = 3500
        m.goals.culture = 20
        m.goals.prosperity = 20
        m.goals.monuments = 6
        m.goals.kingdom = 80
        m.goals.housing_level = 14

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician,
            BuildingType.dentist, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.hunting_lodge,
            BuildingType.work_camp, BuildingType.wood_cutters, BuildingType.stonemasons_guild,
            BuildingType.carpenters_guild, BuildingType.bricklayers_guild, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.jewels_workshop,
            BuildingType.weaver_workshop, BuildingType.papyrus_workshop, BuildingType.bricks_workshop,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.clay_pit, BuildingType.sandstone_quarry,
            BuildingType.granite_quarry, BuildingType.small_obelisk, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_seth,
            BuildingType.shrine_seth, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
            BuildingType.temple_complex_seth
        ])

        m.entry_point = int2(69, 16)
        m.exit_point = int2(132, 121)
        m.predators.add(tile = int2(104, 128))
        m.predators.add(tile = int2(158, 80))
        m.predators.add(tile = int2(52, 45))
        m.predators.add(tile = int2(80, 76))
        m.prey.add(tile = int2(101, 106))
        m.prey.add(tile = int2(65, 80))
        m.prey.add(tile = int2(142, 98))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.ours, idx = 4, pos = int2(795, 1191),
            produces = [Resource.gamemeat, Resource.gems, Resource.timber, Resource.granite, Resource.sandstone],
            buys = [(Resource.clay, NO_LIMIT), (Resource.pottery, NO_LIMIT), (Resource.beer, NO_LIMIT),
                (Resource.reeds, NO_LIMIT), (Resource.papyrus, NO_LIMIT)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(766, 1345), route = 5,
            cost_to_open = 200, sells = [(Resource.barley, 2500), (Resource.beer, 2500)],
            buys = [(Resource.timber, 2500), (Resource.granite, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(891, 68), route = 4,
            cost_to_open = 1500, sells = [(Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.gems, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian_trading, idx = 5, pos = int2(534, 626),
            route = 10, cost_to_open = 805,
            sells = [(Resource.figs, 2500), (Resource.clay, 2500), (Resource.beer, 2500), (Resource.flax, 2500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign_trading, idx = 7, pos = int2(732, 1491), route = 8,
            cost_to_open = 375, sells = [(Resource.luxury_goods, 2500)], buys = [(Resource.linen, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 9, pos = int2(541, 477),
            route = 7, cost_to_open = 870,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.barley, 2500), (Resource.beer, 2500),
                (Resource.luxury_goods, 2500)])
        m.cities.add(name = "On", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(572, 454), route = 2,
            cost_to_open = 960, sells = [(Resource.clay, 2500), (Resource.reeds, 2500), (Resource.limestone, 2500)],
            buys = [(Resource.beer, 2500), (Resource.linen, 2500), (Resource.gems, 2500),
                (Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.foreign_trading, idx = 14, pos = int2(613, 1353),
            route = 6, cost_to_open = 375, sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.papyrus, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Djedu", kind = EmpireCity.egyptian, idx = 3, pos = int2(535, 389), route = 1,
            cost_to_open = 1070)
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian, idx = 6, pos = int2(779, 881), route = 3,
            cost_to_open = 370)
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 11, pos = int2(797, 1011), route = 9,
            cost_to_open = 260)
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 13, pos = int2(523, 539), route = 11,
            cost_to_open = 975)
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 46, pos = int2(335, 1040), route = 14,
            cost_to_open = 500)
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian, idx = 0, pos = int2(372, 654))
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.foreign, idx = 8, pos = int2(621, 1128), route = 13)

        m.routes.add(route = 1, points = [
            (551, 411), (544, 443), (544, 455), (557, 484), (565, 507), (541, 555), (515, 577), (496, 589),
            (509, 601), (525, 603), (550, 643), (547, 654), (551, 729), (553, 740), (553, 797), (545, 821),
            (544, 829), (542, 832), (538, 850), (542, 861), (557, 913), (557, 976), (564, 1007), (577, 1060),
            (621, 1100), (660, 1134), (698, 1149), (812, 1218)
        ])
        m.routes.add(route = 2, points = [
            (587, 474), (602, 502), (640, 539), (652, 558), (704, 666), (762, 724), (769, 749), (776, 762),
            (780, 784), (789, 810), (804, 851), (806, 863), (815, 876), (815, 910), (825, 926), (827, 946),
            (817, 961), (819, 972), (815, 989), (825, 1000), (834, 1014), (850, 1021), (863, 1036), (865, 1051),
            (877, 1064), (878, 1084), (882, 1100), (880, 1118), (886, 1136), (884, 1161), (893, 1178), (871, 1190),
            (858, 1199), (843, 1199), (814, 1210)
        ])
        m.routes.add(route = 3, points = [
            (800, 899), (794, 930), (795, 964), (799, 998), (815, 1034), (827, 1083), (832, 1112), (841, 1121),
            (842, 1133), (840, 1144), (815, 1209)
        ])
        m.routes.add(route = 4, points = [
            (906, 90), (890, 148), (915, 220), (921, 278), (923, 304), (890, 307), (859, 316), (789, 358),
            (768, 361), (697, 498), (681, 536), (692, 565), (732, 617), (829, 702), (851, 759), (854, 826),
            (821, 885), (818, 904), (803, 991), (820, 1005), (840, 1025), (856, 1041), (864, 1062), (871, 1090),
            (872, 1117), (871, 1143), (856, 1159), (836, 1167), (827, 1185), (817, 1210)
        ])
        m.routes.add(route = 5, points = [
            (781, 1358), (786, 1340), (782, 1334), (782, 1327), (784, 1321), (804, 1312), (809, 1306), (811, 1301),
            (814, 1295), (819, 1280), (817, 1257), (817, 1250), (819, 1244), (818, 1225)
        ])
        m.routes.add(route = 6, points = [
            (630, 1374), (663, 1369), (680, 1359), (690, 1351), (694, 1347), (698, 1343), (708, 1341), (709, 1339),
            (716, 1337), (724, 1330), (735, 1322), (749, 1314), (762, 1302), (770, 1295), (779, 1285), (782, 1278),
            (786, 1266), (792, 1251), (798, 1243), (801, 1239), (816, 1224)
        ])
        m.routes.add(route = 7, points = [
            (572, 519), (587, 544), (591, 569), (595, 589), (601, 595), (598, 613), (584, 632), (584, 646),
            (573, 667), (571, 682), (569, 713), (565, 718), (569, 730), (584, 741), (584, 758), (593, 774),
            (597, 789), (596, 795), (607, 863), (610, 956), (613, 983), (621, 1009), (624, 1026), (625, 1052),
            (624, 1073), (624, 1085), (629, 1099), (631, 1118), (635, 1152), (645, 1169), (660, 1186), (688, 1203),
            (715, 1214), (753, 1218), (766, 1220), (785, 1219), (810, 1211)
        ])
        m.routes.add(route = 8, points = [
            (741, 1506), (743, 1491), (750, 1480), (754, 1478), (763, 1456), (769, 1441), (782, 1421), (785, 1412),
            (787, 1404), (790, 1395), (792, 1388), (790, 1381), (788, 1374), (785, 1362), (784, 1336), (784, 1327),
            (784, 1323), (792, 1315), (801, 1310), (812, 1305), (817, 1291), (817, 1285), (819, 1274), (816, 1258),
            (817, 1245), (820, 1232), (819, 1226)
        ])
        m.routes.add(route = 9, points = [
            (816, 1033), (826, 1080), (836, 1115), (842, 1124), (841, 1140), (831, 1163), (814, 1213), (814, 1213)
        ])
        m.routes.add(route = 10, points = [
            (547, 650), (549, 695), (552, 731), (552, 798), (546, 821), (539, 848), (539, 851), (543, 859),
            (548, 879), (552, 900), (554, 907), (556, 917), (557, 942), (557, 962), (558, 978), (560, 994),
            (564, 1006), (570, 1031), (574, 1047), (580, 1061), (584, 1068), (614, 1094), (647, 1124), (661, 1133),
            (682, 1143), (698, 1148), (716, 1159), (736, 1172), (765, 1189), (799, 1215), (810, 1221)
        ])
        m.routes.add(route = 11, points = [
            (539, 557), (517, 576), (497, 589), (509, 602), (462, 622), (426, 642), (410, 674), (412, 698),
            (425, 761), (433, 802), (446, 867), (471, 941), (492, 980), (500, 992), (526, 1047), (560, 1072),
            (610, 1101), (663, 1142), (712, 1164), (818, 1212)
        ])
        m.routes.add(route = 14, points = [
            (371, 1067), (420, 1068), (476, 1062), (513, 1066), (549, 1078), (579, 1090), (598, 1108), (633, 1143),
            (677, 1157), (707, 1167), (742, 1184), (769, 1199), (810, 1217)
        ])
        m.routes.add(route = 13, deviation = 40, points = [(621, 1128), (795, 1191)])

        m.ornaments.add(pos = int2(513, 485), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(599, 439), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(538, 421), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(414, 643), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(470, 501), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(611, 548), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(498, 540), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(560, 583), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(497, 515), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(596, 531), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(719, 915), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(828, 881), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(836, 1089), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(786, 1322), image = "pharaoh_general/empire_bits_00122")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_dunqul"
        t.image_packs.set([Pack.enemy_kushite, Pack.enemy_egyptian])
        t.empire_map = 0
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.kushite

        t.request(0, Resource.gamemeat, amount_range = int2(4, 20), year = 2, month = Month.september,
            recurring = true, months = 7, subtype = EventSubtype.famine, city = "On", ok = 1, refused = 2, late = 3)
        t.reputation(1, 5, delay = 1)
        t.reputation(2, amount_range = int2(-37, -34), delay = 1)
        t.reputation(3, -5, delay = 1)
        t.request(4, Resource.granite, or_resources = [Resource.sandstone, Resource.granite],
            amount_range = int2(10, 24), year_range = int2(1, 3), month = Month.november, recurring = true,
            months = 12, subtype = EventSubtype.construction_project, city = "Men-nefer",
            sender = EventSender.pharaoh, ok = 1, refused = 2, late = 3)
        t.request(5, Resource.weapons, 60, delay = 1, months = 3, city = "Buhen", ok = 9, refused = 9, late = 9)
        t.city_status(6, EventSubtype.lost_trade_route, delay = 1, city = "Buhen", ok = 9)
        t.city_status(7, EventSubtype.lost_trade_route, year = 1, month = Month.february, city = "Kerma", ok = 8)
        t.city_status(8, EventSubtype.city_under_siege, delay = 1, months = 2, city = "Buhen", ok = 5)
        t.city_status(9, EventSubtype.city_fell_to_enemy, delay = 3, city = "Buhen")
        t.city_status(10, EventSubtype.foreign_city_conquered, year = 3, city = "Dakhla Oasis", ok = 13)
        t.invasion(11, EventInvader.beduins, amount_range = int2(5, 10), year = 1, months = 6, point = 8)
        t.invasion(12, EventInvader.beduins, amount_range = int2(10, 16), year_range = int2(3, 5), recurring = true,
            months = 3, point = 4, point_range = int2(1, 8), ok = 1)
        t.city_status(13, EventSubtype.new_trade_route, delay_range = int2(36, 48), city = "Dakhla Oasis")
        t.invasion(14, EventInvader.enemy, amount_range = int2(16, 48), year_range = int2(4, 6), month = Month.may,
            recurring = true, months = 12, point = 3, point_range = int2(3, 6), ok = 15)
        t.reputation(15, amount_range = int2(8, 10), delay = 14,
            cities = ["Djedu", "On", "Iunet", "Byblos", "Buhen", "Selima Oasis", "Men-nefer"])
        t.city_status(16, EventSubtype.new_trade_route, year_range = int2(6, 8), city = "Djedu")
        t.city_status(17, EventSubtype.new_trade_route, year = 5, month = Month.july, city = "Nekhen")
        t.city_status(18, EventSubtype.new_trade_route, year = 10, month = Month.december, recurring = true,
            city = "Iunet")
        t.invasion(19, EventInvader.pharaoh, amount_range = int2(60, 80), by_favour = true, months = 9, point = 3,
            point_range = int2(1, 8))
        t.city_status(20, EventSubtype.new_trade_route, year = 1, month = Month.october, city = "Saqqara")
        t.demand_rises(21, Resource.timber, year = 3, month = Month.october, city = "Saqqara")
    }
}
