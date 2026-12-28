module m_022_dakhla

require mission_base

// Mission 22 — Dakhla Oasis (Dakhla), "The Caravan Trail". Rank 8 (Chancellor).
//
// - The briefing asks for ebony; there is no such resource, the luxury goods requests stand in for it.
// - A chained event fires only once, so the answers to the requests bring new events each time (on_request_cleared).
// - The luxury request of year 65 has no late outcome in the original data; none is applied.
// - The scenario enemy is Nubian, but no Nubian army is sent. The map has no invasion, river or disembark points.
// - Tags: 1000 + i the timber chain, 2000 + i calendar events, 3000 + i * 100 + year yearly events, 9000 + n luxury
//   requests after a refusal, 50000 to 56000 + n outcomes, 7000 + i Pharaoh's army; i is the event index of the
//   original scenario.
[mission(id = 22)]
struct Dakhla : MissionBase {
    kr_seq : int = 0
    lux_follow_seq : int = 0

    function config(var m : mission_config_t) {
        m.title = "Dakhla"
        m.map_file = "data/maps/m_022_dakhla.map"
        m.briefing_speech = "Voice/Mission/222_mission.mp3"
        m.victory_speech = "Voice/Mission/222_victory.mp3"

        m.choice_title = int2(144, 49)
        m.choice.add(id = 23, name = "Thinis", tooltip = int2(144, 50), pos = int2(620, 420))
        m.choice.add(id = 24, name = "Waset", tooltip = int2(144, 51), pos = int2(640, 480))

        m.player_rank = 8
        m.initial_funds.set(12000, 6000, 6000, 6000, 4500)
        m.rescue_loans.set(5000, 3300, 2500, 1700, 1300)
        m.debt_interest.set(0, 4, 8, 12, 16)

        m.goals.population = 5000
        m.goals.culture = 50
        m.goals.prosperity = 45
        m.goals.monuments = 6
        m.goals.kingdom = 65
        m.goals.housing_level = 11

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
            BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_bast,
            BuildingType.shrine_bast, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
            BuildingType.temple_complex_bast
        ])

        m.entry_point = int2(84, 166)
        m.exit_point = int2(92, 8)
        m.predators.add(tile = int2(41, 107))
        m.predators.add(tile = int2(85, 103))
        m.predators.add(tile = int2(63, 66))
        m.prey.add(tile = int2(86, 45))
        m.prey.add(tile = int2(64, 87))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.ours, idx = 2, pos = int2(349, 1037),
            produces = [Resource.grain, Resource.gamemeat, Resource.clay, Resource.barley, Resource.timber],
            buys = [(Resource.meat, NO_LIMIT), (Resource.linen, NO_LIMIT), (Resource.luxury_goods, NO_LIMIT),
                (Resource.papyrus, NO_LIMIT), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 10, pos = int2(797, 1011),
            route = 9, cost_to_open = 600,
            sells = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.flax, 2500),
                (Resource.linen, 2500)], buys = [(Resource.papyrus, 2500)])
        m.cities.add(name = "On", kind = EmpireCity.egyptian_trading, idx = 11, pos = int2(572, 454), route = 2,
            cost_to_open = 1070,
            sells = [(Resource.meat, 2500), (Resource.clay, 2500), (Resource.reeds, 4000),
                (Resource.limestone, 2500)],
            buys = [(Resource.beer, 1500), (Resource.linen, 2500), (Resource.gems, 1500),
                (Resource.luxury_goods, 1500), (Resource.timber, 1500), (Resource.granite, 2500)])
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(523, 539),
            route = 8, cost_to_open = 1250, sells = [(Resource.luxury_goods, 4000), (Resource.stone, 2500)],
            buys = [(Resource.clay, 4000), (Resource.bricks, 2500), (Resource.pottery, 4000),
                (Resource.timber, 2500), (Resource.reeds, 2500), (Resource.papyrus, 1500),
                (Resource.limestone, 2500)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.foreign_trading, idx = 13, pos = int2(616, 1353),
            route = 6, cost_to_open = 645, sells = [(Resource.luxury_goods, 1500), (Resource.timber, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 1500), (Resource.beer, 4000), (Resource.linen, 2500),
                (Resource.papyrus, 4000), (Resource.copper, 4000)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 0, pos = int2(766, 1345), route = 5)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 1, pos = int2(891, 68), route = 4)
        m.cities.add(name = "Djedu", kind = EmpireCity.egyptian, idx = 3, pos = int2(535, 389), route = 1)
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian, idx = 4, pos = int2(795, 1191), route = 11,
            cost_to_open = 650)
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian, idx = 5, pos = int2(534, 626), route = 10)
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian, idx = 6, pos = int2(783, 892), route = 3)
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian, idx = 7, pos = int2(623, 1121), route = 12)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 8, pos = int2(545, 487), route = 7)

        m.routes.add(route = 1, points = [
            (552, 405), (548, 464), (546, 513), (555, 560), (568, 608), (551, 670), (550, 706), (591, 817),
            (669, 881), (729, 926), (769, 941), (708, 959), (682, 1002), (657, 1037), (632, 1110), (511, 1072),
            (413, 1057), (371, 1060)
        ])
        m.routes.add(route = 2, points = [
            (586, 471), (589, 484), (583, 493), (578, 527), (586, 577), (587, 599), (575, 653), (554, 701),
            (576, 768), (610, 817), (664, 847), (726, 891), (755, 920), (779, 928), (690, 960), (621, 988),
            (557, 1003), (498, 1013), (458, 1020), (393, 1038), (367, 1055), (367, 1057)
        ])
        m.routes.add(route = 3, points = [
            (795, 916), (699, 936), (648, 962), (584, 989), (502, 1019), (426, 1043), (375, 1062)
        ])
        m.routes.add(route = 4, points = [
            (904, 89), (886, 144), (876, 201), (869, 254), (857, 303), (825, 330), (778, 360), (699, 495),
            (685, 512), (679, 546), (686, 562), (702, 571), (718, 584), (720, 599), (751, 632), (795, 672),
            (762, 727), (764, 747), (773, 757), (779, 784), (787, 808), (794, 832), (800, 846), (801, 861),
            (809, 870), (815, 891), (801, 895), (779, 892), (752, 908), (706, 927), (615, 957), (601, 960),
            (574, 963), (553, 969), (535, 978), (515, 985), (482, 997), (447, 1009), (431, 1025), (401, 1037),
            (388, 1043), (368, 1056)
        ])
        m.routes.add(route = 5, points = [
            (775, 1363), (793, 1309), (805, 1253), (806, 1208), (793, 1146), (758, 1111), (726, 1087), (700, 1079),
            (660, 1075), (630, 1074), (595, 1074), (581, 1073), (500, 1059), (470, 1055), (426, 1064), (388, 1071),
            (376, 1069)
        ])
        m.routes.add(route = 6, points = [
            (627, 1361), (605, 1283), (597, 1224), (576, 1167), (565, 1152), (540, 1133), (512, 1110), (483, 1096),
            (441, 1066), (375, 1062), (373, 1068)
        ])
        m.routes.add(route = 7, points = [
            (577, 529), (591, 556), (592, 574), (573, 582), (558, 599), (543, 618), (528, 629), (506, 637),
            (499, 642), (499, 662), (479, 676), (461, 692), (443, 705), (430, 721), (422, 730), (406, 739),
            (385, 742), (373, 754), (369, 766), (366, 780), (370, 795), (376, 812), (376, 838), (375, 858),
            (380, 883), (374, 904), (362, 923), (349, 939), (344, 964), (341, 975), (336, 989), (326, 1008),
            (327, 1021), (334, 1039), (341, 1047), (368, 1056)
        ])
        m.routes.add(route = 8, points = [
            (535, 566), (553, 610), (560, 646), (552, 694), (554, 748), (566, 774), (567, 778), (670, 880),
            (738, 898), (797, 904), (802, 910), (718, 965), (652, 1002), (619, 1047), (583, 1067), (516, 1052),
            (494, 1039), (433, 1038), (413, 1048), (374, 1067)
        ])
        m.routes.add(route = 9, points = [
            (809, 1034), (802, 1043), (791, 1052), (787, 1058), (777, 1065), (770, 1075), (761, 1086), (745, 1097),
            (741, 1105), (736, 1109), (722, 1117), (702, 1123), (671, 1121), (657, 1117), (645, 1116), (633, 1116),
            (618, 1118), (603, 1117), (582, 1113), (562, 1107), (540, 1102), (507, 1093), (482, 1085), (470, 1083),
            (455, 1083), (433, 1083), (409, 1083), (394, 1082), (371, 1079), (359, 1071), (359, 1057)
        ])
        m.routes.add(route = 10, points = [
            (554, 654), (580, 778), (642, 815), (657, 836), (686, 869), (710, 898), (725, 920), (734, 924),
            (768, 924), (784, 925), (702, 962), (666, 969), (631, 983), (616, 1004), (597, 1028), (580, 1070),
            (572, 1058), (514, 1043), (493, 1043), (469, 1043), (442, 1045), (402, 1057), (384, 1058), (382, 1058)
        ])
        m.routes.add(route = 11, points = [
            (810, 1203), (795, 1190), (788, 1182), (787, 1176), (756, 1157), (744, 1149), (720, 1137), (707, 1135),
            (686, 1132), (683, 1130), (661, 1125), (648, 1122), (642, 1122), (629, 1123), (612, 1122), (605, 1122),
            (586, 1122), (578, 1124), (564, 1126), (547, 1126), (527, 1125), (510, 1125), (497, 1126), (474, 1126),
            (469, 1126), (447, 1126), (431, 1126), (421, 1125), (397, 1117), (391, 1110), (370, 1098), (363, 1092),
            (346, 1075), (345, 1065), (363, 1057)
        ])
        m.routes.add(route = 12, deviation = 40, points = [(623, 1121), (349, 1037)])

        m.ornaments.add(pos = int2(417, 649), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(535, 422), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(783, 1326), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(819, 886), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(529, 494), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(604, 450), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(688, 887), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(844, 1088), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(499, 545), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(572, 596), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(601, 549), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(504, 516), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(479, 501), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(621, 568), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_dakhla"
        t.image_packs.set([Pack.enemy_nubian, Pack.enemy_egyptian])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        t.invasion(0, EventInvader.pharaoh, 90, tag = 7056, by_favour = true, months = 9, point = 4,
            point_range = int2(1, 8))

        t.chained.reputation(1000, 6)
        t.chained.reputation(1001, -7)
        t.chained.reputation(1055, -4)
        t.chained.reputation(1014, 17)
        t.chained.reputation(1015, -14)
        t.chained.reputation(4601, 18)
        t.chained.reputation(4602, -27)
        t.chained.request(9000, Resource.luxury_goods, 11, months = 12, city = "Selima Oasis",
            sender = EventSender.city)
        t.chained.demand_falls(51000, Resource.luxury_goods, city = "Selima Oasis")
        t.chained.demand_rises(52000, Resource.luxury_goods, city = "Selima Oasis")
        t.chained.demand_falls(53000, Resource.luxury_goods, city = "Selima Oasis")
        t.chained.price(54000, Resource.luxury_goods, -45)
        t.chained.wages(55000, 5)
        t.chained.wages(56000, -4)

        t.chained_group("timber23_leaves_wired")
        t.chained.gift(1024, Resource.meat, 14, city = "Dunqul Oasis", ok = 1025, refused = 1026,
            refused_reason = EventReason.direct_result, late = 1026)
        t.chained.city_status(1025, EventSubtype.new_trade_route, city = "Dunqul Oasis")
        t.chained.gift(1026, Resource.gems, 5, city = "Dunqul Oasis", ok = 1025, refused = 1027,
            refused_reason = EventReason.direct_result, late = 1027)
        t.chained.gift(1027, Resource.deben, 812, city = "Dunqul Oasis", ok = 1025, refused = 1025, late = 1025)
        t.chained.reputation(1028, -28, ok = 1057)
        t.chained.request(1057, Resource.bricks, 17, months = 10, city = "Dunqul Oasis", sender = EventSender.city,
            ok = 1024, refused = 1028, late = 1025)

        t.gate("grain_recurring", Resource.grain)
        t.gate("bricks_recurring", Resource.bricks)
        t.gate("luxury_recurring", Resource.luxury_goods)
        t.gate("pottery_recurring", Resource.pottery)

        t.calendar.request(2002, Resource.grain, 4, year = 7, month = Month.march, months = 10, city = "Byblos",
            sender = EventSender.city, done = "event2_done")
        t.calendar.request(2003, Resource.timber, 4, year = 10, month = Month.november, months = 10,
            city = "Men-nefer", sender = EventSender.pharaoh, done = "event3_done")
        t.calendar.request(2005, Resource.beer, 8, year = 16, month = Month.october, months = 8,
            subtype = EventSubtype.festival, city = "Djedu", sender = EventSender.city, done = "event5_done")
        t.calendar.request(2006, Resource.grain, 9, year = 12, month = Month.august, months = 10,
            subtype = EventSubtype.famine, city = "Men-nefer", sender = EventSender.city, done = "event6_done")
        t.calendar.request(2007, Resource.luxury_goods, 5, year = 14, month = Month.february, months = 6,
            city = "Djedu", sender = EventSender.city, done = "event7_done")
        t.calendar.request(2011, Resource.luxury_goods, 6, year = 20, month = Month.january, months = 8,
            city = "Byblos", sender = EventSender.city, done = "event11_done")
        t.calendar.request(2022, Resource.beer, 5, year = 30, month = Month.december, months = 8,
            city = "Henen-nesw", sender = EventSender.city, done = "event22_done")
        t.calendar.request(2036, Resource.grain, 23, year = 55, month = Month.october, months = 8,
            subtype = EventSubtype.festival, city = "On", sender = EventSender.city, done = "event36_done")
        t.calendar.request(2037, Resource.beer, 14, year = 57, month = Month.april, months = 8, city = "Djedu",
            sender = EventSender.pharaoh, done = "event37_done")
        t.calendar.request(2052, Resource.grain, 7, year = 25, month = Month.may, months = 6, city = "Djedu",
            sender = EventSender.city, done = "event52_done")
        t.calendar.request(2053, Resource.grain, 5, year = 35, month = Month.august, months = 8,
            subtype = EventSubtype.famine, city = "Selima Oasis", sender = EventSender.city, done = "event53_done")
        t.calendar.request(2054, Resource.grain, 9, year = 47, month = Month.december, months = 10,
            subtype = EventSubtype.famine, city = "Selima Oasis", sender = EventSender.city, done = "event54_done")
        t.calendar.wages(2004, -2, year = 11, month = Month.may, done = "event4_wage_done")
        t.calendar.request(2009, Resource.grain, 11, year = 18, month = Month.august, months = 6, city = "Saqqara",
            sender = EventSender.city, done = "event9_done")
        t.calendar.price(2012, Resource.stone, 21, year = 21, month = Month.september, done = "event12_price_done")
        t.calendar.request(2023, Resource.timber, 18, year = 3, month = Month.april, months = 10,
            city = "Dunqul Oasis", sender = EventSender.city, ok = 1024, refused = 1028, late = 1025,
            done = "event23_timber_done")
        t.calendar.event(2029, EventType.contaminated_water, year = 34, month = Month.september,
            done = "event29_water_done")
        t.calendar.demand_rises(2030, Resource.timber, year = 35, month = Month.march, city = "Saqqara",
            done = "event30_demand_done")
        t.calendar.wages(2038, 4, year = 60, month = Month.february, done = "event38_wage_done")
        t.calendar.request(2045, Resource.pottery, 15, year = 71, month = Month.november, months = 10,
            city = "Men-nefer", sender = EventSender.pharaoh, done = "event45_done")
        t.calendar.request(2050, Resource.grain, 27, year = 84, month = Month.october, months = 10,
            subtype = EventSubtype.festival, city = "Saqqara", sender = EventSender.city, done = "event50_done")
        t.calendar.request(7900, Resource.grain, 6, year = 4, month = Month.january, every_year = true, months = 5,
            subtype = EventSubtype.famine, city = "Men-nefer", sender = EventSender.city, gate = "grain_recurring",
            done = "event49_grain_last_year")
        t.calendar.request(4600, Resource.bricks, 25, year = 25, month = Month.june, every_year = true, months = 12,
            subtype = EventSubtype.construction_project, city = "Saqqara", sender = EventSender.city,
            gate = "bricks_recurring", done = "event16_bricks_last_year")
        t.calendar.request(4300, Resource.luxury_goods, 18, year = 23, month = Month.may, every_year = true,
            months = 12, city = "Djedu", sender = EventSender.pharaoh, gate = "luxury_recurring",
            done = "event13_luxury_last_year")
        t.calendar.request(6100, Resource.luxury_goods, 14, year = 36, month = Month.august, every_year = true,
            months = 12, city = "Men-nefer", sender = EventSender.city, gate = "luxury_recurring",
            done = "event31_luxury_last_year")
        t.calendar.request(6900, Resource.luxury_goods, 25, year = 65, month = Month.september, every_year = true,
            months = 10, city = "Selima Oasis", sender = EventSender.city, gate = "luxury_recurring",
            done = "event39_luxury_last_year")
        t.calendar.request(7800, Resource.pottery, 47, year = 80, month = Month.august, every_year = true,
            months = 2, city = "Selima Oasis", sender = EventSender.pharaoh, gate = "pottery_recurring",
            done = "event48_pottery_last_year")
        t.calendar.request(8100, Resource.grain, 24, year = 88, month = Month.september, every_year = true,
            months = 6, city = "Iunet", sender = EventSender.city, gate = "grain_recurring",
            done = "event51_grain_last_year")
        t.calendar.event(3800, EventType.land_trade_problem, year = 17, month = Month.september, every_year = true,
            done = "event8_trade_last_year")
        t.calendar.event(5100, EventType.land_trade_problem, year = 28, month = Month.august, every_year = true,
            done = "event21_trade_last_year")
        t.calendar.event(6200, EventType.land_trade_problem, year = 42, month = Month.february, every_year = true,
            done = "event32_trade_last_year")
        t.calendar.event(7600, EventType.land_trade_problem, year = 72, month = Month.august, every_year = true,
            done = "event46_trade_last_year")
        t.calendar.event(6300, EventType.clay_pit_flood, year = 25, month = Month.july, every_year = true,
            amount = 5, done = "event33_flood_last_year")
        t.calendar.event(6400, EventType.clay_pit_flood, year = 34, month = Month.june, every_year = true,
            amount = 9, done = "event34_flood_last_year")
        t.calendar.event(6500, EventType.clay_pit_flood, year = 53, month = Month.july, every_year = true,
            amount = 6, done = "event35_flood_last_year")
        t.calendar.event(7700, EventType.clay_pit_flood, year = 81, month = Month.june, every_year = true,
            amount = 9, done = "event47_flood_last_year")
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        let request = tag / 100 * 100
        if (tag == 2023) {
            return
        } elif (request == 9000) {
            self.luxury_after_refusal(outcome)
        } elif (request == 6900) {
            self.luxury_of_year_65(outcome)
        } elif (request == 4600) {
            self.answer(outcome, 4601, 4602, 1055)
            if (outcome == RequestOutcome.ok) {
                self.follow(55000, 55000)
            }
        } elif (request == 4300 || request == 6100 || request == 7800 || request == 8100 || tag == 2045
            || tag == 2050) {
            self.answer(outcome, 1014, 1015, 1055)
        } elif (tag == 2009 && outcome == RequestOutcome.late) {
            self.follow(56000, 56000)
        } elif (request == 2000 || request == 7900) {
            self.answer(outcome, 1000, 1001, 1055)
        }
    }

    function luxury_of_year_65(outcome : RequestOutcome) {
        if (outcome == RequestOutcome.ok) {
            self.follow(52000, 52000)
        } elif (outcome == RequestOutcome.refused) {
            self.follow(51000, 51000)
            lux_follow_seq += 1
            self.run_chained(9000, 9000 + lux_follow_seq)
        }
    }

    function luxury_after_refusal(outcome : RequestOutcome) {
        if (outcome == RequestOutcome.ok) {
            self.follow(52000, 52000)
        } elif (outcome == RequestOutcome.refused) {
            self.follow(53000, 53000)
            self.follow(54000, 54000)
        } else {
            self.follow(1055, 50000)
        }
    }

    function answer(outcome : RequestOutcome; ok, refused, late : int) {
        self.follow(outcome == RequestOutcome.ok ? ok : outcome == RequestOutcome.refused ? refused : late, 50000)
    }

    function follow(tag, first : int) {
        kr_seq += 1
        self.run_chained(tag, first + kr_seq)
    }

    function run_chained(tag, with_tag : int) {
        for (i in 0..plan.first_grouped()) {
            if (plan.chained[i].tag == tag) {
                self.run_event(plan.chained[i], with_tag)
            }
        }
    }
}
