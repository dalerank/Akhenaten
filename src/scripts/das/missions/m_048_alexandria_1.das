module m_048_alexandria_1

require mission_base

// Mission 48 — Alexandria, "Alexander the Great". Rank 5 (Royal Mayor).
//
// - The numbers in ok, refused, late and defeat are indices of scenario_events, point is the trade route of a city.
// - The raids are the invasions 4, 11 and 26 of the original; their rows in scenario_events are empty to keep the
//   indices. The scenario enemy is Phoenician, the briefing speaks of roaming vandals.
// - Point 12 is sea point 3, which the map does not have, so it is the first one again.
[mission(id = 48)]
struct Alexandria1 : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Alexandria"
        m.map_file = "data/maps/m_048_alexandria_1.map"
        m.briefing_speech = "Voice/Mission/C48_mission.mp3"
        m.victory_speech = "Voice/Mission/C48_victory.mp3"
        m.next_mission = 49

        m.player_rank = 5
        m.initial_funds.set(24000, 12000, 12000, 12000, 9000)
        m.rescue_loans.set(10000, 6670, 5000, 3350, 2650)
        m.debt_interest.set(2, 3, 5, 7, 9)

        m.goals.population = 4000
        m.goals.culture = 45
        m.goals.prosperity = 55
        m.goals.monuments = 14
        m.goals.kingdom = 60
        m.goals.housing_count = 12
        m.goals.housing_level = 10
        m.goals.time_limit = 12
        m.goals.milestone25_year = 3
        m.goals.milestone50_year = 6
        m.goals.milestone75_year = 9

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace, BuildingType.work_camp,
            BuildingType.wood_cutters, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.bricklayers_guild, BuildingType.small_statue, BuildingType.medium_statue,
            BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.jewels_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.weaponsmith,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.military_academy, BuildingType.fort_infantry,
            BuildingType.fort_archers, BuildingType.fort_charioteers, BuildingType.mud_wall,
            BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.dock, BuildingType.shipwright,
            BuildingType.transport_wharf, BuildingType.fishing_wharf, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.pomegranates_farm, BuildingType.lettuce_farm,
            BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.sandstone_quarry, BuildingType.gemstone_mine, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library,
            BuildingType.mausoleum
        ])
        m.burial_provisions.set([(Resource.weapons, 4), (Resource.gems, 10), (Resource.luxury_goods, 8)])

        m.entry_point = int2(209, 96)
        m.exit_point = int2(169, 167)
        m.river_entry_point = int2(94, 20)
        m.river_exit_point = int2(47, 67)
        m.disembark_points.set([(57, 82), (45, 82), (68, 85)])
        m.fishing_points.set([(79, 53), (112, 11), (55, 69), (88, 33), (121, 39), (73, 66), (105, 24)])
        m.invasion_points_land.set([(208, 102), (189, 113), (217, 122)])
        m.invasion_points_sea.set([(98, 12), (79, 3), (107, 12)])
        m.predators.add(tile = int2(31, 129))
        m.predators.add(tile = int2(177, 140))
        m.predators.add(tile = int2(103, 174))
        m.predators.add(tile = int2(43, 100))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian, idx = 0, pos = int2(372, 654), route = 6,
            cost_to_open = 295)
        m.cities.add(name = "Bubastis", kind = EmpireCity.egyptian, idx = 1, pos = int2(573, 416),
            cost_to_open = 280)
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(679, 49), route = 2,
            cost_to_open = 675, by_sea = true,
            sells = [(Resource.pomegranates, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.grain, 2500), (Resource.beer, 2500), (Resource.linen, 2500)])
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(853, 275), route = 10,
            cost_to_open = 700, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 2500)],
            buys = [(Resource.pomegranates, 2500), (Resource.linen, 2500), (Resource.papyrus, 4000)])
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(783, 892), route = 7,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.pottery, 2500), (Resource.flax, 2500),
                (Resource.limestone, 2500), (Resource.granite, 2500)],
            buys = [(Resource.straw, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 5, pos = int2(190, 133), cost_to_open = 525)
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign_trading, idx = 6, pos = int2(22, 341), route = 3,
            cost_to_open = 515, by_sea = true,
            sells = [(Resource.weapons, 2500), (Resource.pottery, 4000), (Resource.gems, 4000)],
            buys = [(Resource.straw, 2500), (Resource.papyrus, 4000), (Resource.sandstone, 1500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(545, 487),
            route = 4, cost_to_open = 290, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.flax, 2500), (Resource.timber, 2500),
                (Resource.papyrus, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.barley, 2500), (Resource.beer, 2500),
                (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Athens", kind = EmpireCity.foreign_trading, idx = 8, pos = int2(20, 1), route = 1,
            cost_to_open = 760, by_sea = true, sells = [(Resource.pottery, 2500), (Resource.luxury_goods, 2500)],
            buys = [(Resource.grain, 4000), (Resource.barley, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 10, pos = int2(1133, 1325),
            route = 8, cost_to_open = 1300, by_sea = true,
            sells = [(Resource.gems, 4000), (Resource.luxury_goods, 2500), (Resource.copper, 2500)],
            buys = [(Resource.pomegranates, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 11, pos = int2(877, 121), cost_to_open = 700,
            by_sea = true)
        m.cities.add(name = "Alexandria", kind = EmpireCity.ours, idx = 28, pos = int2(404, 390),
            produces = [Resource.grain, Resource.fish, Resource.barley, Resource.reeds])
        m.cities.add(name = "Migdol", kind = EmpireCity.egyptian, idx = 29, pos = int2(651, 388))
        m.cities.add(name = "On", kind = EmpireCity.egyptian, idx = 30, pos = int2(586, 467), route = 14,
            cost_to_open = 220)
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 34, pos = int2(568, 581), route = 5,
            cost_to_open = 260, sells = [(Resource.grain, 2500), (Resource.reeds, 2500)],
            buys = [(Resource.timber, 2500), (Resource.sandstone, 2500)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 37, pos = int2(830, 937))
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.foreign_trading, idx = 41, pos = int2(799, 573),
            route = 9, cost_to_open = 600, sells = [(Resource.gems, 2500), (Resource.copper, 2500)],
            buys = [(Resource.grain, 2500)])
        m.cities.add(name = "Buhen", kind = EmpireCity.foreign_trading, idx = 42, pos = int2(763, 1344), route = 11,
            cost_to_open = 1560, by_sea = true, sells = [(Resource.gems, 2500)],
            buys = [(Resource.pomegranates, 2500), (Resource.weapons, 2500), (Resource.linen, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 43, pos = int2(904, 61), route = 12,
            cost_to_open = 900, is_open = true, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.linen, 4000), (Resource.luxury_goods, 2500),
                (Resource.timber, 2500), (Resource.oil, 2500)],
            buys = [(Resource.papyrus, 2500), (Resource.copper, 2500)])

        m.routes.add(route = 1, by_sea = true, points = [
            (39, 32), (75, 66), (70, 96), (51, 125), (52, 148), (57, 173), (74, 200), (100, 208), (173, 212),
            (224, 222), (276, 282), (324, 342), (378, 394), (409, 407)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (706, 69), (724, 73), (871, 138), (862, 196), (852, 267), (818, 308), (769, 334), (729, 331), (682, 353),
            (657, 349), (597, 329), (539, 337), (492, 346), (460, 361), (431, 374), (419, 394)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (51, 345), (75, 345), (111, 365), (169, 400), (276, 429), (373, 433), (393, 420), (404, 419)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (580, 524), (570, 504), (546, 496), (529, 484), (520, 461), (513, 453), (511, 443), (489, 431),
            (465, 423), (457, 423), (443, 418)
        ])
        m.routes.add(route = 5, points = [
            (570, 594), (567, 570), (553, 558), (520, 538), (485, 514), (453, 472), (450, 447), (439, 413)
        ])
        m.routes.add(route = 6, points = [
            (393, 666), (412, 619), (410, 586), (408, 526), (426, 506), (428, 471), (445, 441), (441, 424),
            (435, 418)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (803, 916), (789, 926), (774, 935), (760, 925), (757, 914), (748, 918), (738, 910), (721, 897),
            (718, 885), (708, 885), (676, 858), (674, 852), (661, 847), (654, 840), (653, 833), (642, 823),
            (631, 822), (623, 811), (607, 809), (595, 794), (596, 776), (585, 761), (583, 745), (581, 735),
            (570, 727), (567, 711), (569, 671), (580, 647), (583, 628), (598, 611), (594, 592), (593, 569),
            (588, 551), (580, 525), (568, 505), (552, 498), (538, 489), (522, 471), (518, 456), (506, 437),
            (491, 417), (473, 401), (458, 375), (449, 371), (428, 398)
        ])
        m.routes.add(route = 8, by_sea = true, points = [
            (1167, 1334), (1177, 1322), (1169, 1283), (1162, 1251), (1132, 1210), (1098, 1079), (1025, 913),
            (920, 780), (887, 724), (854, 686), (729, 567), (702, 507), (694, 478), (672, 446), (638, 419),
            (653, 403), (647, 387), (634, 366), (640, 352), (611, 335), (555, 336), (494, 351), (434, 379),
            (425, 397)
        ])
        m.routes.add(route = 9, points = [
            (809, 586), (784, 557), (751, 542), (726, 500), (706, 490), (679, 496), (634, 501), (602, 502),
            (585, 507), (555, 514), (541, 519), (504, 510), (477, 470), (463, 459), (451, 440), (438, 418)
        ])
        m.routes.add(route = 10, by_sea = true, points = [
            (861, 288), (847, 287), (837, 301), (800, 326), (771, 341), (730, 339), (686, 359), (658, 355),
            (633, 342), (609, 327), (588, 326), (530, 333), (483, 342), (418, 366), (402, 393), (409, 401)
        ])
        m.routes.add(route = 11, by_sea = true, points = [
            (789, 1359), (844, 1304), (864, 1318), (897, 1250), (903, 1223), (889, 1209), (896, 1179), (883, 1156),
            (884, 1130), (881, 1097), (876, 1060), (862, 1033), (814, 989), (825, 943), (815, 908), (774, 935),
            (753, 915), (719, 898), (717, 884), (702, 883), (674, 852), (650, 829), (624, 818), (602, 804),
            (593, 772), (579, 734), (568, 712), (569, 666), (597, 608), (590, 543), (568, 505), (538, 489),
            (507, 441), (476, 425), (438, 408)
        ])
        m.routes.add(route = 12, by_sea = true, points = [
            (905, 82), (885, 87), (867, 111), (852, 216), (846, 262), (816, 302), (769, 326), (726, 325), (683, 344),
            (658, 343), (608, 322), (572, 322), (515, 329), (448, 350), (420, 375), (414, 394)
        ])
        m.routes.add(route = 14, points = [
            (583, 493), (555, 504), (533, 501), (515, 485), (501, 470), (487, 460), (469, 454), (456, 435),
            (452, 428), (440, 420), (432, 415)
        ])

        m.ornaments.add(pos = int2(519, 492), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(503, 495), image_id = 13855)
        m.ornaments.add(pos = int2(569, 576), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(551, 551), image_id = 13858, expanded_image_id = 3)
        m.ornaments.add(pos = int2(518, 496), image_id = 13864, expanded_image_id = 9)
        m.ornaments.add(pos = int2(794, 956), image_id = 13868, expanded_image_id = 13)
        m.ornaments.add(pos = int2(819, 964), image_id = 13869, expanded_image_id = 14)
        m.ornaments.add(pos = int2(844, 1282), image_id = 13868, expanded_image_id = 13)

        m.add_region_labels()
        m.remove_label("#canaan")
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_alexandria_2"
        t.image_packs.set([Pack.enemy_phoenician, Pack.enemy_egyptian])
        t.start_year = -331
        t.monuments.set([GoalMonument.mausoleum_a, GoalMonument.none, GoalMonument.none])
        t.empire_map = 0
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.phoenician

        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 6,
            month = Month.february, resource = Resource.grain, amount = 8, months = 9, point = 6,
            point_range = int2(4, 7), city = 5, ok = 1, refused = 2, late = 3, defeat = 0)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, resource = Resource.grain, amount = 4, months = 2, point = 1, city = 4,
            late = 0, defeat = 0)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, resource = Resource.grain, amount = 3, months = 2, point = 1, city = 5,
            late = 0, defeat = 0)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, resource = Resource.grain, amount = 2, months = 12, point = 1,
            city = 7)
        t.scenario_events.add()
        t.scenario_events.add(tag = 1005, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.grain,
            amount = 11, months = 12, point = 12, subtype = EventSubtype.lost_trade_route, city = 8, ok = 6)
        t.scenario_events.add(event = EventType.price_increase, trigger = EventTriggerType.only_via_event, year = 2,
            month = Month.january, resource = Resource.grain, amount = 7, months = 12, point = 1, city = 7)
        t.scenario_events.add(event = EventType.request, year = 7, month = Month.june, resource = Resource.beer,
            amount = 6, months = 6, point = 4, subtype = EventSubtype.festival, city = 4, ok = 8, refused = 9,
            late = 10)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.gems, amount = 9, months = 12, point = 4, city = 4)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 7, months = 12, point = 1,
            city = 8, ok = 0)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.january, resource = Resource.papyrus, amount = 5, months = 12, point = 4,
            city = 7)
        t.scenario_events.add()
        t.scenario_events.add(event = EventType.city_status_change, year = 3, month = Month.june,
            resource = Resource.grain, amount = 8, months = 12, point = 14, subtype = EventSubtype.new_trade_route,
            city = 5)
        t.scenario_events.add(event = EventType.request, year = 5, month = Month.april, resource = Resource.troops,
            amount = 10, months = 8, point = 9, subtype = EventSubtype.distant_battle, city = 4,
            sender = EventSender.pharaoh, ok = 14, refused = 15, late = 16, defeat = 17)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.january, resource = Resource.deben, amount = 41, months = 12, point = 14,
            city = 5)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 3, months = 12, point = 1,
            city = 5)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.deben, amount = 34, months = 12, point = 4,
            city = 7)
        t.scenario_events.add(event = EventType.message, trigger = EventTriggerType.only_via_event, year = 3,
            month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 9,
            subtype = EventSubtype.msg_distant_battle_lost, city = 7, ok = 18, ok_reason = EventReason.incidentally)
        t.scenario_events.add(event = EventType.land_trade_problem, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 9,
            city = 4)
        t.scenario_events.add(event = EventType.city_status_change, year = 3, month = Month.september,
            resource = Resource.grain, amount = 8, months = 12, point = 6, subtype = EventSubtype.new_trade_route,
            city = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 4, month = Month.august,
            resource = Resource.deben, amount = 72, months = 12, point = 4, city = 7, sender = EventSender.pharaoh,
            ok = 39)
        t.scenario_events.add(event = EventType.request, year = 8, month = Month.february,
            resource = Resource.pomegranates, amount = 6, months = 7, point = 6, point_range = int2(6, 7),
            subtype = EventSubtype.famine, city = 4, ok = 22, refused = 23, late = 24)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.deben, amount = 40, months = 12, point = 6,
            city = 6)
        t.scenario_events.add(tag = 1023, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.pomegranates, amount = 7, months = 6, point = 5,
            city = 5, ok = 25, refused = 26, refused_reason = EventReason.direct_result, late = 27)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.deben, amount = 25, months = 12, point = 7,
            city = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.deben, amount = 27, months = 12, point = 5,
            city = 8)
        t.scenario_events.add()
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.deben, amount = 21, months = 12, point = 4,
            city = 7)
        t.scenario_events.add(tag = 1028, event = EventType.land_trade_problem,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.grain,
            amount = 8, months = 12, point = 4, city = 7)
        t.scenario_events.add(event = EventType.request, year = 9, month = Month.may, resource = Resource.troops,
            amount = 9, months = 7, point = 17, subtype = EventSubtype.distant_battle, city = 5, ok = 30,
            refused = 31, late = 32, defeat = 33)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.deben, amount = 49, months = 12, point = 4,
            city = 5, sender = EventSender.pharaoh)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 5, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.deben, amount = 31, months = 12, point = 4,
            city = 5, sender = EventSender.pharaoh)
        t.scenario_events.add(event = EventType.message, trigger = EventTriggerType.only_via_event, year = 3,
            month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 17,
            subtype = EventSubtype.msg_distant_battle_lost, city = 5)
        t.scenario_events.add(event = EventType.request, year = 10, month = Month.april, resource = Resource.beer,
            amount = 8, months = 6, point = 4, city = 6, ok = 35, refused = 36, late = 37)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.deben, amount = 36, months = 12, point = 4,
            city = 8)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.deben, amount = 26, months = 12, point = 4,
            city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 7, month = Month.march,
            resource = Resource.deben, amount = 37, months = 12, point = 4, city = 6, sender = EventSender.pharaoh,
            ok = 39)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 3,
            month = Month.january, resource = Resource.reeds, amount = 8, months = 10, point = 4, city = 6, ok = 1,
            refused = 2)

        t.raids.add(key = "i4", id = 4, year = 3, month = Month.march, size = 7, months = 8,
            point_range = int2(9, 11), warships = 3, fires = 1005, ok_reason = EventReason.direct_result)
        t.raids.add(key = "i11", id = 11, year = 8, month = Month.september, size = 0, months = 6,
            point_range = int2(12, 13), target = EventAttack.troops, warships = 3)
        t.raids.add(key = "i26", id = 26, invader = EventInvader.pharaoh, size = 20, months = 6,
            point_range = int2(1, 3), target = EventAttack.best_buildings, fires = 1028,
            ok_reason = EventReason.direct_result)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 1023 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i26", 4)
        }
    }
}
