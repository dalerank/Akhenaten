module m_049_alexandria_2

require mission_base

// Mission 49 — Ptolemy's Alexandria, "A Beacon of Light". Rank 10 (Pharaoh).
//
// - ok, refused, late and defeat are the first number of an event row.
// - No army is sent, the scenario enemy is only set.
[mission(id = 49)]
struct Alexandria2 : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Ptolemy's Alexandria"
        m.map_file = "data/maps/m_049_alexandria_2.map"
        m.briefing_speech = "Voice/Mission/C49_mission.mp3"
        m.victory_speech = "Voice/Mission/C49_victory.mp3"
        m.next_mission = 50

        m.player_rank = 10
        m.initial_funds.set(38360, 19180, 19180, 19180, 14385)
        m.rescue_loans.set(10000, 6670, 5000, 3350, 2650)
        m.debt_interest.set(3, 4, 6, 8, 10)
        m.carry_archers = true
        m.carry_infantry = true
        m.carry_monuments = true

        m.goals.population = 7000
        m.goals.culture = 75
        m.goals.prosperity = 75
        m.goals.monuments = 28
        m.goals.kingdom = 75
        m.goals.housing_count = 6
        m.goals.housing_level = 16
        m.goals.time_limit.goal = 12
        m.goals.milestone25_year = 6
        m.goals.milestone50_year = 12
        m.goals.milestone75_year = 18

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.irrigation_ditch, BuildingType.village_palace,
            BuildingType.town_palace, BuildingType.city_palace, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.weaponsmith, BuildingType.chariots_workshop,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.dock, BuildingType.shipwright, BuildingType.transport_wharf,
            BuildingType.fishing_wharf, BuildingType.low_bridge, BuildingType.ferry, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm,
            BuildingType.pomegranates_farm, BuildingType.lettuce_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.stone_quarry, BuildingType.sandstone_quarry,
            BuildingType.gold_mine, BuildingType.gemstone_mine, BuildingType.copper_mine, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_bast,
            BuildingType.shrine_bast, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school, BuildingType.senet_house,
            BuildingType.scribal_school, BuildingType.library, BuildingType.zoo, BuildingType.alexandria_library,
            BuildingType.pharos_lighthouse
        ])

        m.entry_point = int2(207, 96)
        m.exit_point = int2(169, 167)
        m.river_entry_point = int2(94, 20)
        m.river_exit_point = int2(126, 15)
        m.fishing_points.set([(95, 32), (127, 22), (102, 23)])
        m.predators.add(tile = int2(30, 124))
        m.predators.add(tile = int2(78, 185))
        m.predators.add(tile = int2(69, 165))

        m.map_buildings.add(hint = "left gate", kind = BuildingType.decorative_gatehouse, tile = int2(20, 99),
            orientation = 0)
        m.map_buildings.add(hint = "bottom gate", kind = BuildingType.decorative_gatehouse, tile = int2(140, 134),
            orientation = 1)
        m.map_buildings.add(hint = "right gate", kind = BuildingType.decorative_gatehouse, tile = int2(193, 94),
            orientation = 0)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign_trading, idx = 0, pos = int2(410, 646),
            route = 6, cost_to_open = 300, sells = [(Resource.figs, 2500), (Resource.gamemeat, 2500)],
            buys = [(Resource.fish, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 1, pos = int2(679, 49), route = 2,
            cost_to_open = 675, by_sea = true,
            sells = [(Resource.timber, 2500), (Resource.copper, 2500), (Resource.marble, 4000)],
            buys = [(Resource.grain, 4000), (Resource.beer, 2500), (Resource.linen, 1500)])
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 2, pos = int2(853, 275), route = 10,
            cost_to_open = 700, by_sea = true)
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(783, 892), route = 7,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.grain, 4000), (Resource.barley, 2500), (Resource.flax, 2500)],
            buys = [(Resource.straw, 2500), (Resource.timber, 4000)])
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 4, pos = int2(190, 133), cost_to_open = 525)
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign_trading, idx = 5, pos = int2(22, 341), route = 3,
            cost_to_open = 515, by_sea = true, sells = [(Resource.pottery, 2500), (Resource.gems, 2500)],
            buys = [(Resource.beer, 2500), (Resource.papyrus, 1500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(558, 499),
            route = 4, cost_to_open = 155,
            sells = [(Resource.grain, 4000), (Resource.barley, 4000), (Resource.beer, 2500),
                (Resource.papyrus, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.pottery, 2500), (Resource.luxury_goods, 2500),
                (Resource.timber, 4000)])
        m.cities.add(name = "Athens", kind = EmpireCity.foreign_trading, idx = 7, pos = int2(19, 9), route = 1,
            cost_to_open = 760, by_sea = true, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.grain, 4000), (Resource.barley, 1500), (Resource.papyrus, 4000),
                (Resource.marble, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign, idx = 9, pos = int2(1133, 1325), route = 8,
            cost_to_open = 1300, by_sea = true)
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 10, pos = int2(880, 123), route = 13,
            cost_to_open = 810, by_sea = true)
        m.cities.add(name = "Alexandria", kind = EmpireCity.ours, idx = 27, pos = int2(404, 390),
            produces = [Resource.grain, Resource.fish, Resource.clay, Resource.reeds])
        m.cities.add(name = "Migdol", kind = EmpireCity.egyptian, idx = 28, pos = int2(651, 388))
        m.cities.add(name = "On", kind = EmpireCity.egyptian, idx = 29, pos = int2(585, 466), route = 14,
            cost_to_open = 190)
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 33, pos = int2(569, 588), route = 5,
            cost_to_open = 250, sells = [(Resource.straw, 4000)],
            buys = [(Resource.weapons, 2500), (Resource.timber, 4000)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 36, pos = int2(830, 937))
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.foreign, idx = 40, pos = int2(799, 573), route = 9,
            cost_to_open = 600)
        m.cities.add(name = "Buhen", kind = EmpireCity.foreign, idx = 41, pos = int2(763, 1344), route = 11,
            cost_to_open = 1560, by_sea = true)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 42, pos = int2(907, 66), route = 12,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.linen, 1500), (Resource.luxury_goods, 2500), (Resource.timber, 1500)],
            buys = [(Resource.grain, 2500), (Resource.barley, 4000), (Resource.papyrus, 2500)])

        m.routes.add(route = 1, by_sea = true, points = [
            (42, 40), (54, 66), (63, 96), (57, 127), (52, 148), (57, 173), (74, 200), (100, 208), (173, 212),
            (224, 222), (276, 282), (324, 342), (374, 393), (411, 413)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (706, 69), (724, 73), (871, 138), (862, 196), (852, 267), (818, 308), (769, 334), (729, 331), (682, 353),
            (657, 349), (597, 329), (539, 337), (492, 346), (460, 361), (424, 383), (411, 415)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (51, 345), (75, 345), (111, 365), (169, 400), (276, 429), (373, 433), (409, 414)
        ])
        m.routes.add(route = 4, points = [(562, 513), (520, 504), (501, 488), (482, 467), (459, 450), (448, 444)])
        m.routes.add(route = 5, points = [
            (588, 594), (564, 574), (533, 547), (502, 530), (482, 513), (472, 486), (445, 464), (433, 444)
        ])
        m.routes.add(route = 6, points = [
            (424, 652), (412, 619), (421, 589), (408, 526), (426, 506), (428, 471), (429, 440)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (803, 916), (789, 926), (774, 935), (760, 925), (757, 914), (748, 918), (738, 910), (721, 897),
            (718, 885), (708, 885), (676, 858), (674, 852), (661, 847), (654, 840), (653, 833), (642, 823),
            (631, 822), (623, 811), (607, 809), (595, 794), (596, 776), (585, 761), (583, 745), (581, 735),
            (570, 727), (567, 711), (569, 671), (580, 647), (583, 628), (598, 611), (594, 592), (593, 569),
            (588, 551), (580, 525), (568, 505), (552, 498), (538, 489), (522, 471), (518, 456), (506, 437),
            (491, 417), (473, 401), (458, 375), (449, 371), (439, 385), (425, 396), (414, 412)
        ])
        m.routes.add(route = 8, by_sea = true, points = [
            (1167, 1334), (1177, 1322), (1169, 1283), (1162, 1251), (1132, 1210), (1098, 1079), (1025, 913),
            (920, 780), (887, 724), (854, 686), (729, 567), (702, 507), (694, 478), (672, 446), (638, 419),
            (653, 403), (647, 387), (634, 366), (640, 352), (611, 335), (555, 336), (494, 351), (434, 379),
            (423, 406)
        ])
        m.routes.add(route = 9, points = [
            (809, 586), (784, 557), (751, 542), (726, 500), (706, 490), (679, 496), (634, 501), (602, 502),
            (585, 507), (555, 514), (541, 519), (504, 510), (477, 470), (461, 457), (440, 443)
        ])
        m.routes.add(route = 10, by_sea = true, points = [
            (861, 288), (847, 287), (837, 301), (800, 326), (771, 341), (730, 339), (686, 359), (658, 355),
            (633, 342), (609, 327), (588, 326), (530, 333), (483, 342), (421, 368), (409, 391), (409, 414)
        ])
        m.routes.add(route = 11, by_sea = true, points = [
            (789, 1359), (844, 1304), (864, 1318), (897, 1250), (903, 1223), (889, 1209), (896, 1179), (883, 1156),
            (884, 1130), (881, 1097), (876, 1060), (862, 1033), (814, 989), (825, 943), (815, 908), (774, 935),
            (753, 915), (719, 898), (717, 884), (702, 883), (674, 852), (650, 829), (624, 818), (602, 804),
            (593, 772), (579, 734), (568, 712), (569, 666), (597, 608), (590, 543), (568, 505), (538, 489),
            (507, 441), (476, 425), (451, 418)
        ])
        m.routes.add(route = 12, by_sea = true, points = [
            (905, 82), (885, 87), (867, 111), (852, 216), (846, 262), (816, 302), (769, 326), (726, 325), (683, 344),
            (658, 343), (608, 322), (572, 322), (515, 329), (448, 350), (420, 375), (415, 413)
        ])
        m.routes.add(route = 13, by_sea = true, points = [
            (878, 148), (853, 158), (837, 256), (811, 294), (772, 316), (721, 319), (681, 337), (655, 335),
            (614, 317), (551, 319), (511, 323), (454, 341), (421, 362), (404, 389), (413, 415)
        ])
        m.routes.add(route = 14, points = [
            (587, 488), (555, 504), (533, 501), (515, 485), (501, 470), (487, 460), (469, 454), (455, 437)
        ])

        m.ornaments.add(pos = int2(519, 492), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(503, 495), image_id = 13855)
        m.ornaments.add(pos = int2(569, 576), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(551, 551), image_id = 13858, expanded_image_id = 3)
        m.ornaments.add(pos = int2(515, 505), image_id = 13864, expanded_image_id = 9)
        m.ornaments.add(pos = int2(794, 956), image_id = 13868, expanded_image_id = 13)
        m.ornaments.add(pos = int2(819, 964), image_id = 13869, expanded_image_id = 14)
        m.ornaments.add(pos = int2(844, 1282), image_id = 13868, expanded_image_id = 13)

        m.add_region_labels()
        m.move_label("#lower_egypt", int2(530, 454))
        m.remove_label("#canaan")
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_ptolemy_alexandria"
        t.image_packs.set([Pack.enemy_phoenician, Pack.enemy_egyptian])
        t.start_year = -305
        t.monuments.set([GoalMonument.alexandria_library, GoalMonument.pharos_lighthouse, GoalMonument.none])
        t.empire_map = 0
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.phoenician

        t.request(0, Resource.grain, 5, year = 1, month = Month.march, months = 8, city = "Iunet", ok = 1,
            refused = 2, late = 3)
        t.gift(1, Resource.gems, 4, delay = 2, city = "Iunet", refused = 4,
            refused_reason = EventReason.direct_result)
        t.event(2, EventType.sea_trade_problem, delay_range = int2(2, 5))
        t.gift(3, Resource.gems, 2, delay_range = int2(3, 5), city = "Iunet", refused = 4,
            refused_reason = EventReason.direct_result)
        t.reputation(4, -4, delay = 1)
        t.request(5, Resource.troops, 12, year = 4, month = Month.march, months = 6,
            subtype = EventSubtype.distant_battle, city = "Serabit Khadim", ok = 6, refused = 7, late = 8,
            defeat = 9)
        t.reputation(6, 6, delay_range = int2(1, 3))
        t.reputation(7, -7, delay = 1)
        t.reputation(8, 3, delay_range = int2(1, 3))
        t.event(9, EventType.land_trade_problem, delay = 1)
        t.request(10, Resource.troops, 19, year = 7, month = Month.september, months = 8,
            subtype = EventSubtype.city_asks_for_troops, city = "Iunet", ok = 6, refused = 7, late = 8, defeat = 11)
        t.request(11, Resource.troops, 8, delay_range = int2(4, 6), months = 8,
            subtype = EventSubtype.city_asks_for_troops, ok = 3, ok_reason = EventReason.incidentally, refused = 7,
            late = 8, defeat = 12, defeat_reason = EventReason.no_cause)
        t.price(12, Resource.grain, -7, delay = 2)
        t.request(13, Resource.fish, 7, year = 6, month = Month.august, months = 6, subtype = EventSubtype.famine,
            city = "Meidum", ok = 14, refused = 7, late = 8)
        t.gift(14, Resource.weapons, 7, delay_range = int2(2, 4), city = "Meidum", refused = 4)
        t.event(15, EventType.clay_pit_flood, year = 7, month = Month.september, amount = 8)
        t.event(16, EventType.clay_pit_flood, year = 11, month = Month.august, amount = 8)
        t.demand_rises(17, Resource.grain, year = 9, city = "Athens", routes = int2(1, 2))
        t.request(18, Resource.troops, 12, year = 12, months = 6, subtype = EventSubtype.distant_battle,
            city = "Gaza", ok = 19, refused = 20, late = 19, late_reason = EventReason.in_spite_of)
        t.city_status(19, EventSubtype.new_trade_route, delay = 2, city = "Gaza", ok = 21,
            ok_reason = EventReason.no_cause)
        t.demand_falls(20, Resource.papyrus, delay = 1, city = "Byblos")
        t.city_status(21, EventSubtype.new_trade_route, delay = 1, city = "Tyre", ok = 22)
        t.request(22, Resource.papyrus, 6, delay = 16, months = 12, city = "Men-nefer", ok = 6, refused = 7,
            late = 8)
        t.event(23, EventType.sea_trade_problem, year = 8)
        t.request(24, Resource.beer, 11, year_range = int2(9, 11), month = Month.may, recurring = true, months = 6,
            subtype = EventSubtype.festival, city = "Men-nefer", ok = 25, refused = 7, late = 26)
        t.gift(25, Resource.marble, 8, delay = 2, city = "Men-nefer")
        t.gift(26, Resource.marble, 3, delay = 4, city = "Men-nefer")
        t.request(27, Resource.pottery, 8, year_range = int2(11, 14), month = Month.march, recurring = true,
            months = 10, city = "Iunet", ok = 28, refused = 4, late = 29)
        t.gift(28, Resource.luxury_goods, 7, delay_range = int2(2, 4), city = "Iunet")
        t.gift(29, Resource.luxury_goods, 4, delay_range = int2(3, 6), city = "Iunet")
        t.wages(30, -2, year = 9, month = Month.november)
        t.wages(31, 2, year = 17, month = Month.september)
        t.request(32, Resource.grain, 12, year = 15, month = Month.march, months = 9, city = "Serabit Khadim",
            ok = 44, late = 44, late_reason = EventReason.in_spite_of)
        t.event(33, EventType.clay_pit_flood, year = 24, month = Month.september, amount = 8)
        t.request(34, Resource.beer, 12, year = 18, months = 6, subtype = EventSubtype.festival, city = "Men-nefer",
            ok = 36, refused = 7, late = 37)
        t.request(35, Resource.grain, 13, year = 20, month = Month.august, months = 8,
            subtype = EventSubtype.famine, city = "Bahariya Oasis", ok = 38, refused = 40, late = 39)
        t.gift(36, Resource.marble, 15, delay_range = int2(2, 5), city = "Men-nefer")
        t.gift(37, Resource.marble, 12, delay_range = int2(3, 5), city = "Men-nefer")
        t.gift(38, Resource.luxury_goods, 7, delay_range = int2(1, 3), city = "Bahariya Oasis",
            sender = EventSender.pharaoh)
        t.gift(39, Resource.gems, 3, delay = 2, city = "Bahariya Oasis")
        t.city_status(40, EventSubtype.lost_trade_route, delay_range = int2(1, 3), city = "Bahariya Oasis")
        t.request(41, Resource.papyrus, 13, year_range = int2(22, 25), month = Month.august, recurring = true,
            months = 9, city = "Athens", routes = int2(1, 3), ok = 42, refused = 4, late = 8)
        t.gift(42, Resource.marble, 7, delay = 3, city = "Enkomi")
        t.event(43, EventType.hailstorm, year = 13, month = Month.april)
        t.city_status(44, EventSubtype.new_trade_route, delay = 2, city = "Serabit Khadim")
    }
}
