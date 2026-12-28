module m_027_itjtawy

require mission_base

// Mission 27 — Itjtawy, "A New Capital is Founded". Rank 10 (Pharaoh).
//
// - The next mission is a choice between Iken (28) and Sawu (29), so there is no next_mission.
// - The map has no invasion points: raids and the Egyptian army enter at the map exit. No Canaanite army is sent.
// - The original gives Kerma no goods, so its new route is only a message.
// - The longer request chains of the original are reduced to their effect on the kingdom rating.
// - Tags: 1000 + i chained events, 2000 + i one-time events, 3000 + i * 100 + year yearly events, 7000 + i Egyptian
//   army; i and the raid ids are event indices of the original scenario.
[mission(id = 27)]
struct Itjtawy : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Itjtawy"
        m.map_file = "data/maps/m_027_itjtawy.map"
        m.briefing_speech = "Voice/Mission/227_mission.mp3"
        m.victory_speech = "Voice/Mission/227_victory.mp3"

        m.choice_title = int2(144, 58)
        m.choice.add(id = 28, name = "Iken", tooltip = int2(144, 59), pos = int2(620, 420))
        m.choice.add(id = 29, name = "Sawu", tooltip = int2(144, 60), pos = int2(640, 480))

        m.player_rank = 10
        m.initial_funds.set(16000, 8000, 8000, 8000, 6000)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1500)
        m.debt_interest.set(4, 6, 8, 10, 12)

        m.goals.population = 7500
        m.goals.culture = 60
        m.goals.prosperity = 60
        m.goals.monuments = 33
        m.goals.kingdom = 85
        m.goals.housing_count = 6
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
            BuildingType.mud_tower, BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.grain_farm, BuildingType.barley_farm,
            BuildingType.flax_farm, BuildingType.lettuce_farm, BuildingType.pomegranates_farm,
            BuildingType.cattle_ranch, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.clay_pit, BuildingType.sphinx,
            BuildingType.small_mudbrick_pyramid, BuildingType.medium_mudbrick_pyramid, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_seth,
            BuildingType.shrine_seth, BuildingType.temple_bast, BuildingType.shrine_bast,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_ptah, BuildingType.temple_complex_seth,
            BuildingType.temple_complex_bast, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library
        ])
        m.burial_provisions.set([
            (Resource.grain, 10), (Resource.pottery, 25), (Resource.beer, 12), (Resource.luxury_goods, 12),
            (Resource.papyrus, 15)
        ])

        m.entry_point = int2(125, 212)
        m.exit_point = int2(23, 90)
        m.river_entry_point = int2(164, 173)
        m.river_exit_point = int2(49, 64)
        m.disembark_points.set([(-1, -1), (-1, -1), (90, 99)])
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Itjtawy", kind = EmpireCity.ours, idx = 3, pos = int2(568, 557),
            produces = [Resource.grain, Resource.meat, Resource.lettuce, Resource.pomegranates, Resource.clay,
                Resource.flax, Resource.reeds, Resource.limestone], buys = [(Resource.beer, NO_LIMIT)])
        m.cities.add(name = "Buhen", kind = EmpireCity.foreign_trading, idx = 0, pos = int2(766, 1345), route = 7,
            cost_to_open = 850, by_sea = true, sells = [(Resource.barley, 4000), (Resource.beer, 1500)],
            buys = [(Resource.timber, 2500), (Resource.granite, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 1, pos = int2(891, 68), route = 2,
            cost_to_open = 900,
            sells = [(Resource.luxury_goods, 4000), (Resource.timber, 4000), (Resource.copper, 1500)],
            buys = [(Resource.gems, 4000), (Resource.luxury_goods, 4000)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(349, 1037),
            route = 9, cost_to_open = 1250, sells = [(Resource.bricks, 1500), (Resource.timber, 2500)],
            buys = [(Resource.meat, 4000), (Resource.linen, 4000), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(545, 487),
            route = 6, cost_to_open = 300,
            sells = [(Resource.pomegranates, NO_LIMIT), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(578, 720),
            route = 4, cost_to_open = 350, sells = [(Resource.stone, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.limestone, 1500), (Resource.granite, 1500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 4, pos = int2(732, 1491), route = 5,
            by_sea = true)
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.foreign, idx = 5, pos = int2(642, 1136), route = 11,
            cost_to_open = 680)
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 9, pos = int2(811, 968), route = 1,
            cost_to_open = 850)
        m.cities.add(name = "Kebet", kind = EmpireCity.egyptian, idx = 27, pos = int2(834, 904), route = 3)

        m.routes.add(route = 1, points = [
            (820, 981), (814, 963), (827, 946), (816, 912), (794, 919), (774, 935), (761, 921), (758, 914),
            (739, 915), (718, 899), (718, 891), (699, 886), (675, 858), (677, 848), (650, 841), (634, 822),
            (619, 818), (591, 795), (575, 756), (563, 732), (562, 714), (562, 699), (568, 630), (575, 612),
            (585, 589), (589, 591)
        ])
        m.routes.add(route = 2, points = [
            (901, 89), (882, 120), (882, 149), (870, 202), (862, 259), (856, 304), (837, 324), (807, 344),
            (749, 366), (701, 392), (666, 383), (657, 393), (646, 411), (627, 427), (599, 441), (592, 455),
            (581, 460), (574, 465), (570, 485), (568, 517), (588, 529), (581, 544), (591, 545), (589, 565),
            (590, 587)
        ])
        m.routes.add(route = 3, points = [
            (852, 918), (812, 909), (771, 935), (759, 915), (734, 916), (715, 896), (716, 891), (700, 887),
            (679, 860), (675, 851), (661, 845), (653, 828), (637, 822), (596, 796), (598, 775), (585, 760),
            (591, 732), (569, 719), (575, 660), (587, 642), (587, 624), (604, 604), (590, 585)
        ])
        m.routes.add(route = 4, points = [
            (599, 739), (569, 722), (573, 713), (577, 666), (588, 624), (602, 609), (588, 585)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (748, 1513), (735, 1489), (728, 1482), (715, 1482), (704, 1478), (698, 1460), (715, 1458), (724, 1443),
            (771, 1405), (786, 1391), (787, 1378), (780, 1367), (843, 1305), (870, 1319), (892, 1267), (901, 1255),
            (902, 1222), (897, 1215), (889, 1208), (895, 1197), (894, 1182), (884, 1160), (884, 1135), (877, 1120),
            (877, 1056), (857, 1027), (822, 1001), (824, 952), (815, 910), (767, 938), (698, 881), (621, 818),
            (600, 780), (586, 756), (591, 731), (572, 719), (581, 661), (589, 642), (586, 625), (594, 588)
        ])
        m.routes.add(route = 6, points = [(564, 505), (585, 527), (589, 546), (595, 592)])
        m.routes.add(route = 7, by_sea = true, points = [
            (785, 1369), (842, 1310), (872, 1317), (903, 1258), (906, 1234), (905, 1223), (896, 1214), (889, 1209),
            (896, 1198), (897, 1181), (889, 1172), (881, 1158), (885, 1144), (885, 1133), (875, 1093), (876, 1062),
            (860, 1032), (847, 1018), (832, 1013), (823, 988), (834, 941), (810, 916), (775, 932), (737, 911),
            (687, 866), (604, 801), (583, 779), (570, 720), (573, 665), (592, 631), (595, 585)
        ])
        m.routes.add(route = 9, points = [
            (368, 1054), (436, 1078), (508, 1095), (578, 1119), (651, 1138), (764, 1094), (808, 1043), (818, 989),
            (853, 922), (811, 910), (773, 940), (759, 917), (746, 912), (719, 898), (719, 889), (694, 889),
            (675, 862), (675, 849), (650, 844), (624, 818), (595, 798), (594, 739), (572, 695), (575, 666),
            (587, 635), (601, 607), (596, 589)
        ])
        m.routes.add(route = 11, points = [
            (656, 1153), (721, 1125), (778, 1098), (820, 1043), (825, 980), (816, 916), (765, 931), (758, 915),
            (739, 919), (721, 896), (715, 892), (693, 882), (678, 855), (659, 850), (651, 844), (651, 829),
            (618, 817), (571, 763), (559, 724), (562, 657), (574, 629), (571, 611), (599, 590)
        ])

        m.ornaments.add(pos = int2(536, 428), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(427, 645), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(595, 456), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(517, 487), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(611, 537), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(500, 550), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(562, 561), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(610, 739), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(512, 522), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(585, 521), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(615, 711), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(631, 715), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(890, 906), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(381, 1035), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(808, 1196), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(778, 1327), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(871, 906), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(820, 883), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(679, 889), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(839, 1089), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(848, 965), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(845, 980), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(485, 507), image = "pharaoh_general/empire_bits_00123")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(687, 956))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_itjtawy"
        t.image_packs.set([Pack.enemy_canaanite, Pack.enemy_egyptian])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.canaanite

        t.scenario_events.add(tag = 7118, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 50, months = 6, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7119, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 50, point = 2)

        t.chained.add(tag = 1005, event = EventType.reputation_decrease, amount = 10)
        t.chained.add(tag = 1023, event = EventType.city_status_change, amount = 5,
            subtype = EventSubtype.lost_trade_route, city = "Menat Khufu")
        t.chained.add(tag = 1077, event = EventType.reputation_decrease, amount = 7)

        t.chained_group("i0_leaves_wired")
        t.chained.add(tag = 1006, event = EventType.reputation_increase, amount = 6, months = 2)
        t.chained.add(tag = 1001, event = EventType.reputation_decrease, amount = 3, months = 2)
        t.chained.add(tag = 1091, event = EventType.reputation_decrease, amount = 3, months = 2)

        t.chained_group("i17_leaves_wired")
        t.chained.add(tag = 1047, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1018, event = EventType.reputation_decrease, amount = 3, months = 2)

        t.chained_group("i48_leaves_wired")
        t.chained.add(tag = 1057, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Kerma")
        t.chained.add(tag = 1051, event = EventType.reputation_decrease, amount = 2, months = 2)

        t.chained_group("i67_leaves_wired")
        t.chained.add(tag = 1068, event = EventType.reputation_increase, amount = 1, months = 2)
        t.chained.add(tag = 1069, event = EventType.reputation_decrease, amount = 3, months = 2)
        t.chained.add(tag = 1114, event = EventType.gift_from_pharaoh, amount = 168, months = 2)

        t.chained_group("i70_leaves_wired")
        t.chained.add(tag = 1071, event = EventType.reputation_increase, amount = 7, months = 2, ok = 1072)
        t.chained.add(tag = 1072, event = EventType.gift_from_pharaoh, amount = 1514, months = 2)
        t.chained.add(tag = 1073, event = EventType.reputation_decrease, amount = 5, months = 2)
        t.chained.add(tag = 1115, event = EventType.reputation_decrease, amount = 3, months = 2, ok = 1116)
        t.chained.add(tag = 1116, event = EventType.gift_from_pharaoh, amount = 135, months = 2)

        t.chained_group("i43_leaves_wired")
        t.chained.add(tag = 1044, event = EventType.reputation_increase, amount = 3, months = 2, ok = 1046)
        t.chained.add(tag = 1046, event = EventType.gift_from_pharaoh, amount = 1385, months = 2)
        t.chained.add(tag = 1045, event = EventType.reputation_decrease, amount = 3, months = 2)
        t.chained.add(tag = 1108, event = EventType.reputation_decrease, amount = 3, months = 2)

        t.gates.add(name = "linen_recurring", resource = Resource.linen)

        t.calendar.add(tag = 2000, event = EventType.request, year = 2, month = Month.august,
            resource = Resource.meat, amount = 9, months = 8, subtype = EventSubtype.famine, city = "Men-nefer",
            ok = 1006, refused = 1001, late = 1091, done = "event0_meat_done")
        t.calendar.add(tag = 2067, event = EventType.request, year = 2, month = Month.november,
            resource = Resource.meat, amount = 2, months = 6, city = "Kerma", ok = 1068, refused = 1069,
            late = 1114, done = "event67_meat_done")
        t.calendar.add(tag = 2048, event = EventType.request, year = 2, month = Month.march,
            resource = Resource.pottery, amount = 7, months = 8, city = "Kerma", ok = 1057, refused = 1051,
            late = 1051, done = "event48_pottery_done")
        t.calendar.add(tag = 2017, event = EventType.request, year = 5, month = Month.may,
            resource = Resource.bricks, amount = 13, months = 10, subtype = EventSubtype.construction_project,
            city = "Men-nefer", ok = 1047, refused = 1018, late = 1018, done = "event17_bricks_done")
        t.calendar.add(tag = 2070, event = EventType.request, year = 6, month = Month.may,
            resource = Resource.limestone, amount = 6, months = 10, subtype = EventSubtype.construction_project,
            city = "Men-nefer", ok = 1071, refused = 1073, late = 1115, done = "event70_limestone_done")
        t.calendar.add(tag = 7300, event = EventType.request, year = 14, month = Month.march, every_year = true,
            resource = Resource.linen, amount = 15, months = 6, subtype = EventSubtype.festival,
            city = "Menat Khufu", ok = 1044, refused = 1045, late = 1108, gate = "linen_recurring",
            done = "event43_linen_last_year")
        t.calendar.add(tag = 10800, event = EventType.land_trade_problem, year = 8, month = Month.april,
            every_year = true, amount = 8, done = "event78_trade_last_year")
        t.calendar.add(tag = 10900, event = EventType.land_trade_problem, year = 28, month = Month.may,
            every_year = true, amount = 9, done = "event79_trade_last_year")
        t.calendar.add(tag = 11000, event = EventType.land_trade_problem, year = 45, month = Month.april,
            every_year = true, amount = 8, done = "event80_trade_last_year")
        t.calendar.add(tag = 11200, event = EventType.land_trade_problem, year = 63, month = Month.april,
            every_year = true, amount = 7, done = "event82_trade_last_year")
        t.calendar.add(tag = 11300, event = EventType.land_trade_problem, year = 90, month = Month.april,
            every_year = true, amount = 5, done = "event83_trade_last_year")
        t.calendar.add(tag = 11400, event = EventType.wage_increase, year = 7, month = Month.november,
            every_year = true, amount = 2, done = "event84_wage_last_year")
        t.calendar.add(tag = 11500, event = EventType.wage_decrease, year = 13, month = Month.march,
            every_year = true, amount = 2, done = "event85_wage_last_year")
        t.calendar.add(tag = 11600, event = EventType.wage_increase, year = 22, month = Month.july,
            every_year = true, amount = 7, done = "event86_wage_last_year")
        t.calendar.add(tag = 11700, event = EventType.wage_decrease, year = 35, month = Month.october,
            every_year = true, amount = 5, done = "event87_wage_last_year")
        t.calendar.add(tag = 11800, event = EventType.contaminated_water, year = 4, month = Month.august,
            every_year = true, amount = 7, done = "event88_water_last_year")
        t.calendar.add(tag = 11900, event = EventType.contaminated_water, year = 30, month = Month.august,
            every_year = true, amount = 7, done = "event89_water_last_year")
        t.calendar.add(tag = 12000, event = EventType.contaminated_water, year = 85, month = Month.august,
            every_year = true, amount = 6, done = "event90_water_last_year")

        t.raids.add(key = "i3", id = 3, invader = EventInvader.egypt, size = 8, months = 5,
            point_range = int2(1, 5), fires = 1005, ok_reason = EventReason.incidentally)
        t.raids.add(key = "i22", id = 22, invader = EventInvader.egypt, size = 9, months = 8,
            point_range = int2(1, 5), fires = 1023)
        t.raids.add(key = "i76", id = 76, invader = EventInvader.egypt, size = 6, months = 6,
            point_range = int2(1, 5), target = EventAttack.food, fires = 1077, ok_reason = EventReason.incidentally)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (outcome != RequestOutcome.refused) {
            return
        }
        if (tag == 2000) {
            self.schedule_raid("i3", 5)
        } elif (tag == 2017) {
            self.schedule_raid("i22", 7)
        } elif (tag == 2070) {
            self.schedule_raid("i76", 3)
        }
    }
}
