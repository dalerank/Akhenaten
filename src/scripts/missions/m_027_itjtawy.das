module m_027_itjtawy

require mission_base

// Mission 27 — Itjtawy, "A New Capital is Founded". Rank 10 (Pharaoh).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The next mission is a choice between Iken (28) and Sawu (29), so there is no next_mission.
// - The map has no invasion points: raids and the Egyptian army enter at the map exit. No Canaanite army is sent.
// - Waset and Kharga Oasis have no goods here, unlike in the original, so their new routes are only a message.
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

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_59(t)
        self.events_60_to_79(t)
        self.events_80_to_99(t)
        self.events_100_to_119(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.request(0, Resource.meat, amount_range = int2(5, 10), year = 2, month = Month.august, months = 8,
            subtype = EventSubtype.famine, city = "Kharga Oasis", ok = 6, refused = 1, late = 91)
        t.reputation(1, amount_range = int2(-4, -1), delay_range = int2(2, 5), ok = 2,
            ok_reason = EventReason.incidentally)
        t.request(2, Resource.meat, amount_range = int2(5, 10), delay_range = int2(6, 8), months = 8,
            subtype = EventSubtype.city_generic_trouble, city = "Kharga Oasis", ok = 4, refused = 3, late = 92)
        t.invasion(3, EventInvader.egypt, amount_range = int2(5, 11), delay_range = int2(5, 8), months = 5, point = 2,
            point_range = int2(1, 5), ok = 5, ok_reason = EventReason.incidentally)
        t.request(4, Resource.grain, amount_range = int2(10, 15), delay_range = int2(60, 96), months = 8,
            subtype = EventSubtype.city_generic_trouble, city = "Waset", ok = 7, refused = 3, late = 92)
        t.reputation(5, amount_range = int2(-11, -7), delay = 2)
        t.reputation(6, amount_range = int2(5, 8), delay = 2, ok = 8, ok_reason = EventReason.incidentally)
        t.reputation(7, amount_range = int2(1, 4), delay = 2, city = "Waset", ok = 8,
            ok_reason = EventReason.incidentally)
        t.request(8, Resource.grain, amount_range = int2(6, 12), delay_range = int2(60, 96), months = 10,
            city = "Kharga Oasis", ok = 10, refused = 9, late = 94)
        t.request(9, Resource.grain, amount_range = int2(6, 12), delay_range = int2(6, 8), months = 6,
            subtype = EventSubtype.city_generic_trouble, city = "Kharga Oasis", ok = 15, refused = 3, late = 95)
        t.reputation(10, amount_range = int2(5, 8), delay = 2, ok = 11, ok_reason = EventReason.incidentally)
        t.request(11, Resource.meat, amount_range = int2(10, 12), delay_range = int2(36, 48), months = 10,
            city = "Kharga Oasis", ok = 12, refused = 16, late = 97)
        t.price(12, Resource.meat, amount_range = int2(12, 20), delay_range = int2(6, 10), ok = 13)
        t.reputation(13, amount_range = int2(5, 8), delay_range = int2(2, 4),
            cities = ["Waset", "Byblos", "Kebet", "Menat Khufu", "Kerma", "Men-nefer", "Buhen"], ok = 14,
            ok_reason = EventReason.incidentally)
        t.city_status(14, EventSubtype.new_trade_route, delay_range = int2(5, 12), city = "Kharga Oasis")
        t.reputation(15, amount_range = int2(1, 4), delay_range = int2(2, 6),
            cities = ["Waset", "Byblos", "Kebet", "Menat Khufu", "Kerma", "Men-nefer", "Buhen"], ok = 11,
            ok_reason = EventReason.incidentally)
        t.request(16, Resource.meat, amount_range = int2(10, 12), delay_range = int2(6, 8), months = 8,
            subtype = EventSubtype.city_generic_trouble, city = "Kharga Oasis", ok = 14, refused = 3, late = 101)
        t.request(17, Resource.bricks, amount_range = int2(10, 15), year_range = int2(5, 8), month = Month.may,
            months = 10, subtype = EventSubtype.construction_project, city = "Menat Khufu", ok = 47, refused = 18,
            late = 18)
        t.reputation(18, amount_range = int2(-5, -1), delay = 2, city = "Menat Khufu", ok = 19)
        t.request(19, Resource.limestone, amount_range = int2(10, 12), delay_range = int2(10, 15), months = 8,
            subtype = EventSubtype.construction_project, city = "Menat Khufu", ok = 24, refused = 20, late = 102)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.reputation(20, amount_range = int2(-4, 0), delay = 2, ok = 21, ok_reason = EventReason.incidentally)
        t.request(21, Resource.limestone, amount_range = int2(10, 12), delay_range = int2(6, 8), months = 6,
            subtype = EventSubtype.city_generic_trouble, city = "Menat Khufu", ok = 26, refused = 22, late = 103)
        t.invasion(22, EventInvader.egypt, amount_range = int2(5, 10), delay_range = int2(6, 8), months = 8,
            point = 2, point_range = int2(1, 5), ok = 23)
        t.city_status(23, EventSubtype.lost_trade_route, delay = 1, city = "Menat Khufu", ok = 31,
            ok_reason = EventReason.incidentally)
        t.reputation(24, amount_range = int2(2, 6), delay = 2, ok = 25)
        t.gift(25, Resource.deben, amount_range = int2(1250, 1580), delay_range = int2(1, 3), city = "Menat Khufu",
            ok = 26)
        t.request(26, Resource.bricks, amount_range = int2(5, 12), delay_range = int2(24, 60), months = 8,
            city = "Menat Khufu", ok = 27, refused = 29, late = 42)
        t.demand_rises(27, Resource.bricks, delay_range = int2(6, 12), city = "Menat Khufu", ok = 28)
        t.price(28, Resource.bricks, amount_range = int2(5, 10), delay_range = int2(4, 8), ok = 42)
        t.demand_falls(29, Resource.bricks, delay_range = int2(6, 12), city = "Menat Khufu", ok = 30)
        t.price(30, Resource.bricks, amount_range = int2(-9, -4), delay_range = int2(4, 8), ok = 26)
        t.reputation(31, amount_range = int2(-9, -4), delay_range = int2(2, 4), ok = 32,
            ok_reason = EventReason.incidentally)
        t.request(32, Resource.grain, amount_range = int2(10, 20), delay_range = int2(120, 180), months = 8,
            subtype = EventSubtype.famine, city = "Menat Khufu", ok = 35, refused = 33, late = 104)
        t.request(33, Resource.grain, amount_range = int2(10, 20), delay_range = int2(2, 4), months = 8,
            subtype = EventSubtype.city_generic_trouble, city = "Menat Khufu", ok = 35, refused = 34, late = 105)
        t.invasion(34, EventInvader.egypt, amount_range = int2(10, 15), delay_range = int2(8, 10), months = 8,
            point = 1, point_range = int2(1, 5), ok = 41, ok_reason = EventReason.incidentally)
        t.request(35, Resource.pomegranates, amount_range = int2(10, 15), delay_range = int2(36, 48), months = 10,
            cities = ["Waset", "Byblos", "Kebet", "Menat Khufu", "Kerma", "Men-nefer", "Buhen"], ok = 36,
            refused = 38, late = 106)
        t.reputation(36, amount_range = int2(5, 10), delay = 2, ok = 37, ok_reason = EventReason.incidentally)
        t.city_status(37, EventSubtype.new_trade_route, delay_range = int2(3, 6), city = "Menat Khufu")
        t.request(38, Resource.pomegranates, amount_range = int2(10, 15), delay = 1, months = 6,
            subtype = EventSubtype.city_generic_trouble, city = "Menat Khufu", ok = 39, refused = 34)
        t.request(39, Resource.papyrus, amount_range = int2(10, 20), delay_range = int2(24, 36), months = 8,
            city = "Menat Khufu", ok = 36, refused = 40, late = 107)
    }

    function events_40_to_59(var t : mission_timeline_t) {
        t.request(40, Resource.pomegranates, amount_range = int2(10, 20), delay_range = int2(8, 10), months = 6,
            subtype = EventSubtype.city_generic_trouble, city = "Menat Khufu", ok = 37, refused = 34)
        t.reputation(41, amount_range = int2(-7, 0), delay = 2)
        t.demand_rises(42, Resource.bricks, delay_range = int2(12, 18), city = "Menat Khufu")
        t.request(43, Resource.linen, or_resources = [Resource.grain], amount_range = int2(10, 20),
            year_range = int2(12, 15), month = Month.march, recurring = true, months = 6,
            subtype = EventSubtype.festival, city = "Menat Khufu", ok = 44, refused = 45, late = 108)
        t.reputation(44, amount_range = int2(2, 6), delay = 2, ok = 46)
        t.reputation(45, amount_range = int2(-5, -1), delay = 2)
        t.gift(46, Resource.deben, amount_range = int2(1280, 2110), delay_range = int2(2, 4), city = "Menat Khufu")
        t.reputation(47, amount_range = int2(2, 6), delay = 2, ok = 19, ok_reason = EventReason.incidentally)
        t.request(48, Resource.pottery, amount_range = int2(5, 8), year = 2, month = Month.march, months = 8,
            city = "Waset", ok = 57, refused = 51, late = 51)
        t.gift(49, Resource.deben, amount_range = int2(250, 500), delay_range = int2(2, 6), city = "Waset")
        t.reputation(50, amount_range = int2(1, 4), delay = 2, ok = 52, ok_reason = EventReason.incidentally)
        t.reputation(51, amount_range = int2(-3, 0), delay = 2, ok = 52, ok_reason = EventReason.incidentally)
        t.request(52, Resource.meat, amount_range = int2(5, 10), delay_range = int2(12, 36), months = 8,
            city = "Waset", ok = 53, refused = 58, late = 109)
        t.price(53, Resource.meat, amount_range = int2(10, 15), delay_range = int2(3, 6), ok = 54)
        t.demand_rises(54, Resource.meat, delay_range = int2(6, 8), city = "Dakhla Oasis", ok = 55,
            ok_reason = EventReason.incidentally)
        t.request(55, Resource.clay, amount_range = int2(10, 12), delay_range = int2(10, 15), months = 8,
            city = "Waset", ok = 56, refused = 58, late = 110)
        t.reputation(56, amount_range = int2(5, 12), delay = 2, ok = 49)
        t.city_status(57, EventSubtype.new_trade_route, delay_range = int2(2, 8), city = "Waset", ok = 50)
        t.reputation(58, amount_range = int2(-9, -4), delay = 2, ok = 59, ok_reason = EventReason.incidentally)
        t.request(59, Resource.pottery, amount_range = int2(10, 12), delay_range = int2(8, 15), months = 12,
            city = "Waset", ok = 56, refused = 60, late = 111)
    }

    function events_60_to_79(var t : mission_timeline_t) {
        t.reputation(60, amount_range = int2(-4, 0), delay = 2, ok = 62, ok_reason = EventReason.incidentally)
        t.request(61, Resource.grain, amount_range = int2(10, 20), delay_range = int2(10, 24), months = 8,
            subtype = EventSubtype.famine, city = "Waset", ok = 56, refused = 63, late = 112)
        t.price(62, Resource.grain, amount_range = int2(-19, -9), delay_range = int2(6, 9), ok = 61)
        t.request(63, Resource.grain, amount_range = int2(10, 20), delay_range = int2(1, 3), months = 8,
            subtype = EventSubtype.city_generic_trouble, city = "Waset", ok = 59, refused = 64, late = 113)
        t.invasion(64, EventInvader.egypt, amount_range = int2(5, 8), delay_range = int2(5, 8), months = 8, point = 4,
            point_range = int2(1, 5), ok = 65)
        t.reputation(65, amount_range = int2(-11, -7), delay = 2)
        t.reputation(66, amount_range = int2(1, 4), delay = 2, ok = 57)
        t.request(67, Resource.meat, amount_range = int2(2, 5), year = 2, month = Month.november, months = 6,
            city = "Dakhla Oasis", ok = 68, refused = 69, late = 114)
        t.reputation(68, amount_range = int2(1, 5), delay = 2)
        t.reputation(69, amount_range = int2(-4, 0), delay = 2)
        t.request(70, Resource.limestone, amount_range = int2(5, 10), year = 6, month = Month.may, months = 10,
            subtype = EventSubtype.construction_project, city = "Men-nefer", ok = 71, refused = 73, late = 115)
        t.reputation(71, amount_range = int2(5, 8), delay = 2, ok = 72)
        t.gift(72, Resource.deben, amount_range = int2(1500, 2000), delay_range = int2(3, 6), city = "Men-nefer")
        t.reputation(73, amount_range = int2(-7, -4), delay = 2, ok = 74, ok_reason = EventReason.incidentally)
        t.request(74, Resource.limestone, amount_range = int2(5, 10), delay_range = int2(5, 10), months = 8,
            subtype = EventSubtype.city_generic_trouble, city = "Men-nefer", ok = 75, refused = 76, late = 117)
        t.message(75, EventSubtype.msg_acknowledgement, delay = 2, city = "Men-nefer")
        t.invasion(76, EventInvader.egypt, amount_range = int2(6, 10), delay_range = int2(3, 6), months = 6,
            point = 1, point_range = int2(1, 5), target = EventAttack.food, ok = 77,
            ok_reason = EventReason.incidentally)
        t.reputation(77, amount_range = int2(-7, -4), delay = 2)
        t.event(78, EventType.land_trade_problem, year_range = int2(8, 10), month = Month.april, recurring = true)
        t.event(79, EventType.land_trade_problem, year_range = int2(25, 30), month = Month.may, recurring = true)
    }

    function events_80_to_99(var t : mission_timeline_t) {
        t.event(80, EventType.land_trade_problem, year_range = int2(45, 51), month = Month.april, recurring = true)
        t.event(81, EventType.clay_pit_flood, year = 31073, month = Month.may, amount_range = int2(5, 10))
        t.event(82, EventType.land_trade_problem, year_range = int2(62, 66), month = Month.april, recurring = true)
        t.event(83, EventType.land_trade_problem, year_range = int2(85, 95), month = Month.april, recurring = true)
        t.wages(84, amount_range = int2(1, 5), year_range = int2(5, 8), month = Month.november, recurring = true)
        t.wages(85, amount_range = int2(-4, 0), year_range = int2(12, 15), month = Month.march, recurring = true)
        t.wages(86, amount_range = int2(2, 8), year_range = int2(21, 24), month = Month.july, recurring = true)
        t.wages(87, amount_range = int2(-7, -1), year_range = int2(35, 42), month = Month.october, recurring = true)
        t.event(88, EventType.contaminated_water, year_range = int2(1, 5), month = Month.august, recurring = true)
        t.event(89, EventType.contaminated_water, year_range = int2(29, 32), month = Month.august, recurring = true)
        t.event(90, EventType.contaminated_water, year_range = int2(85, 87), month = Month.august, recurring = true)
        t.reputation(91, amount_range = int2(-3, 0), delay = 2,
            cities = ["Waset", "Byblos", "Kebet", "Menat Khufu", "Kerma", "Men-nefer", "Buhen"], ok = 8,
            ok_reason = EventReason.incidentally)
        t.message(92, EventSubtype.msg_acknowledgement, delay = 2, city = "Kharga Oasis", ok = 93,
            ok_reason = EventReason.no_cause)
        t.reputation(93, amount_range = int2(-11, -3), delay_range = int2(2, 4))
        t.reputation(94, amount_range = int2(-3, 0), delay = 2, ok = 11, ok_reason = EventReason.incidentally)
        t.message(95, EventSubtype.msg_acknowledgement, delay_range = int2(3, 6), city = "Kharga Oasis", ok = 96,
            ok_reason = EventReason.no_cause)
        t.reputation(96, amount_range = int2(-7, -1), delay = 2, ok = 11, ok_reason = EventReason.incidentally)
        t.reputation(97, amount_range = int2(-3, 0), delay = 2, ok = 98, ok_reason = EventReason.incidentally)
        t.request(98, Resource.meat, amount_range = int2(2, 8), delay_range = int2(12, 24), months = 8,
            city = "Kharga Oasis", ok = 99, refused = 16, late = 100)
        t.reputation(99, amount_range = int2(2, 8), delay = 2, ok = 14)
    }

    function events_100_to_119(var t : mission_timeline_t) {
        t.reputation(100, amount_range = int2(-7, -1), delay = 2, ok = 14)
        t.message(101, EventSubtype.msg_acknowledgement, delay_range = int2(2, 5), city = "Kharga Oasis", ok = 100,
            ok_reason = EventReason.no_cause)
        t.reputation(102, amount_range = int2(-3, 0), delay_range = int2(2, 4), ok = 26,
            ok_reason = EventReason.incidentally)
        t.message(103, EventSubtype.msg_acknowledgement, delay_range = int2(3, 6), city = "Menat Khufu", ok = 26,
            ok_reason = EventReason.no_cause)
        t.reputation(104, amount_range = int2(-3, 0), delay = 2, city = "Menat Khufu", ok = 35,
            ok_reason = EventReason.incidentally)
        t.reputation(105, amount_range = int2(-7, -1), delay = 2, ok = 35, ok_reason = EventReason.incidentally)
        t.reputation(106, amount_range = int2(-7, -1), delay = 2, ok = 39, ok_reason = EventReason.incidentally)
        t.reputation(107, amount_range = int2(-3, 0), delay = 2, ok = 37)
        t.reputation(108, amount_range = int2(-3, 0), delay = 2)
        t.reputation(109, amount_range = int2(-3, 0), delay = 3, ok = 54, ok_reason = EventReason.incidentally)
        t.reputation(110, amount_range = int2(-3, 0), delay = 2, ok = 59, ok_reason = EventReason.incidentally)
        t.reputation(111, amount_range = int2(-3, 0), delay = 2, ok = 62, ok_reason = EventReason.incidentally)
        t.reputation(112, amount_range = int2(-3, 0), delay = 2, ok = 57)
        t.message(113, EventSubtype.msg_acknowledgement, delay = 5, city = "Waset", ok = 59,
            ok_reason = EventReason.no_cause)
        t.gift(114, Resource.deben, amount_range = int2(100, 200), delay_range = int2(2, 5), city = "Byblos")
        t.reputation(115, amount_range = int2(-3, 0), delay = 2, ok = 116)
        t.gift(116, Resource.deben, amount_range = int2(50, 150), delay = 2, city = "Men-nefer")
        t.reputation(117, amount_range = int2(-3, 0), delay_range = int2(2, 5), ok = 75,
            ok_reason = EventReason.no_cause)
        t.invasion(118, EventInvader.egypt, 50, by_favour = true, months = 6, point = 1, ok = 119,
            ok_reason = EventReason.specific)
        t.invasion(119, EventInvader.egypt, 50, point = 2)
    }
}
