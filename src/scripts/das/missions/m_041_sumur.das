module m_041_sumur

require mission_base

// Mission 41 — Sumur, "Lands of the Levant". Rank 6 (Royal Governor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The only land point takes the raids of every point.
[mission(id = 41)]
struct Sumur : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Sumur"
        m.map_file = "data/maps/m_041_sumur.map"
        m.briefing_speech = "Voice/Mission/C41_mission.mp3"
        m.victory_speech = "Voice/Mission/C41_victory.mp3"
        m.next_mission = 42

        m.player_rank = 6
        m.initial_funds.set(11000, 5500, 5500, 5500, 4125)
        m.rescue_loans.set(3000, 2000, 1500, 1000, 800)
        m.debt_interest.set(5, 7, 9, 11, 13)

        m.goals.population = 3000
        m.goals.culture = 35
        m.goals.prosperity = 40
        m.goals.monuments = 6
        m.goals.kingdom = 90
        m.goals.housing_level = 14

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
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.chariots_workshop,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.dock,
            BuildingType.shipwright, BuildingType.transport_wharf, BuildingType.fishing_wharf,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.grain_farm, BuildingType.barley_farm,
            BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library,
            BuildingType.small_obelisk
        ])

        m.entry_point = int2(108, 101)
        m.exit_point = int2(108, 40)
        m.river_entry_point = int2(71, 135)
        m.river_exit_point = int2(21, 89)
        m.disembark_points.set([(30, 85), (50, 99)])
        m.fishing_points.set([(56, 121), (82, 117), (76, 102), (74, 118)])
        m.invasion_points_land.set([(54, 72)])
        m.invasion_points_sea.set([(16, 134)])
        m.predators.add(tile = int2(113, 63))
        m.predators.add(tile = int2(73, 24))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Sumur", kind = EmpireCity.ours, idx = 32, pos = int2(876, 34),
            produces = [Resource.fish, Resource.timber, Resource.copper])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(575, 494),
            route = 1, cost_to_open = 850, by_sea = true,
            sells = [(Resource.grain, 4000), (Resource.chickpeas, 4000), (Resource.pottery, 2500),
                (Resource.flax, 2500), (Resource.papyrus, 4000)],
            buys = [(Resource.weapons, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 1500),
                (Resource.oil, 2500)])
        m.cities.add(name = "Rowarty", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(612, 389), route = 2,
            cost_to_open = 625, by_sea = true,
            sells = [(Resource.lettuce, 2500), (Resource.pottery, 1500), (Resource.beer, 2500),
                (Resource.linen, 2500)],
            buys = [(Resource.gems, 1500), (Resource.timber, 1500), (Resource.copper, 1500)])
        m.cities.add(name = "Waset", kind = EmpireCity.pharaoh_trading, idx = 11, pos = int2(818, 924), route = 4,
            cost_to_open = 1600, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.flax, 2500), (Resource.granite, 2500)],
            buys = [(Resource.weapons, 2500), (Resource.timber, 1500), (Resource.oil, 4000)])
        m.cities.add(name = "Timna", kind = EmpireCity.foreign_trading, idx = 31, pos = int2(898, 469), route = 6,
            cost_to_open = 450, sells = [(Resource.gems, 2500), (Resource.copper, 4000)],
            buys = [(Resource.chickpeas, 2500), (Resource.linen, 2500), (Resource.timber, 1500)])
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign_trading, idx = 29, pos = int2(901, 253), route = 7,
            cost_to_open = 210, sells = [(Resource.luxury_goods, 2500), (Resource.oil, 2500)],
            buys = [(Resource.linen, 2500)])
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign_trading, idx = 8, pos = int2(965, 22), route = 9,
            cost_to_open = 65, is_open = true, sells = [(Resource.luxury_goods, 2500), (Resource.oil, 1500)],
            buys = [(Resource.linen, 1500), (Resource.papyrus, 1500)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 30, pos = int2(692, 56), route = 10,
            cost_to_open = 185, by_sea = true,
            sells = [(Resource.timber, 2500), (Resource.copper, 2500), (Resource.oil, 2500)],
            buys = [(Resource.linen, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign, idx = 0, pos = int2(425, 653))
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 1, pos = int2(334, 1056))
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian, idx = 2, pos = int2(594, 551), route = 3,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.chickpeas, 4000), (Resource.papyrus, 2500), (Resource.granite, 2500)],
            buys = [(Resource.beer, 1500), (Resource.timber, 2500)])
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 3, pos = int2(175, 131))
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 5, pos = int2(578, 720))
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign, idx = 7, pos = int2(1133, 1325))
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 10, pos = int2(861, 152), route = 8,
            cost_to_open = 105,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 2500)],
            buys = [(Resource.pottery, 2500)])

        m.routes.add(route = 1, by_sea = true, points = [
            (572, 518), (555, 478), (567, 442), (556, 414), (563, 399), (563, 379), (573, 350), (598, 331),
            (672, 356), (718, 338), (767, 338), (814, 310), (845, 266), (866, 135), (871, 96), (887, 65)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (631, 392), (639, 356), (676, 362), (719, 344), (770, 343), (820, 316), (853, 268), (858, 202),
            (871, 131), (883, 64)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (592, 562), (587, 539), (584, 523), (573, 514), (569, 504), (559, 498), (555, 475), (573, 430),
            (587, 420), (593, 398), (616, 388), (623, 366), (651, 342), (710, 333), (764, 327), (804, 304),
            (838, 260), (854, 133), (877, 63)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (825, 945), (827, 927), (812, 906), (790, 917), (777, 935), (756, 915), (745, 918), (720, 895),
            (716, 886), (699, 880), (676, 857), (650, 827), (610, 812), (596, 791), (593, 774), (580, 744),
            (567, 722), (569, 668), (581, 644), (601, 607), (591, 580), (585, 517), (562, 497), (552, 475),
            (544, 454), (541, 432), (532, 418), (522, 393), (521, 347), (541, 334), (596, 327), (643, 337),
            (756, 321), (799, 297), (830, 254), (846, 133), (876, 60), (879, 61)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (1168, 1333), (1178, 1315), (1164, 1253), (1097, 1072), (1025, 913), (891, 724), (852, 686), (722, 561),
            (703, 505), (692, 469), (673, 446), (621, 430), (650, 407), (649, 383), (635, 366), (640, 351),
            (680, 345), (766, 332), (814, 301), (842, 250), (860, 134), (879, 63)
        ])
        m.routes.add(route = 6, points = [
            (916, 476), (931, 439), (928, 391), (922, 347), (888, 287), (891, 204), (911, 151), (916, 105),
            (902, 62)
        ])
        m.routes.add(route = 7, points = [(916, 253), (902, 215), (915, 144), (919, 105), (916, 76), (908, 62)])
        m.routes.add(route = 8, points = [(887, 160), (897, 122), (904, 87), (890, 63)])
        m.routes.add(route = 9, points = [(966, 38), (951, 31), (941, 37), (934, 49), (907, 52)])
        m.routes.add(route = 10, by_sea = true, points = [
            (729, 73), (761, 62), (806, 61), (833, 50), (846, 47), (877, 49)
        ])
        m.routes.add(route = 11, by_sea = true, points = [
            (213, 138), (257, 129), (350, 122), (579, 158), (615, 167), (647, 157), (692, 134), (736, 94), (807, 66),
            (874, 53)
        ])
        m.routes.add(route = 12, points = [
            (451, 664), (480, 583), (536, 557), (597, 546), (686, 493), (713, 486), (787, 410), (860, 325),
            (876, 233), (898, 156), (921, 92), (913, 68)
        ])
        m.routes.add(route = 13, points = [(931, 51), (913, 51)])

        m.add_region_labels()
        m.move_label("#palestine", int2(865, 144))
        m.move_label("#canaan", int2(854, 294))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_sumur"
        t.image_packs.set([Pack.enemy_hittite, Pack.enemy_egyptian])
        t.start_year = -1300
        t.monuments.set([GoalMonument.small_obelisk, GoalMonument.none, GoalMonument.none])
        t.empire_map = 23
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hittite

        t.gift(0, Resource.grain, 16, year = 0, month = Month.march, city = "Men-nefer", ok = 1,
            ok_reason = EventReason.specific)
        t.request(1, Resource.copper, amount_range = int2(6, 9), delay = 1, months = 12, city = "Men-nefer", ok = 2,
            ok_reason = EventReason.direct_result, refused = 3, refused_reason = EventReason.direct_result, late = 4,
            late_reason = EventReason.in_spite_of)
        t.reputation(2, amount_range = int2(3, 5), delay = 1)
        t.reputation(3, amount_range = int2(-3, -1), delay = 1)
        t.reputation(4, 1, delay = 2)
        t.gift(5, Resource.grain, or_resources = [Resource.chickpeas], amount_range = int2(17, 24),
            year_range = int2(2, 6), month = Month.october, recurring = true, cities = ["Men-nefer", "Rowarty"],
            ok = 1, ok_reason = EventReason.direct_result, refused = 3, refused_reason = EventReason.direct_result)
        t.request(6, Resource.timber, amount_range = int2(15, 24), year_range = int2(6, 10), month = Month.march,
            recurring = true, months = 8, subtype = EventSubtype.construction_project,
            cities = ["Men-nefer", "Rowarty", "Itjtawy"], ok = 7, ok_reason = EventReason.direct_result, refused = 3,
            refused_reason = EventReason.direct_result, late = 8, late_reason = EventReason.in_spite_of)
        t.gift(7, Resource.chickpeas, or_resources = [Resource.lettuce, Resource.grain], amount_range = int2(18, 22),
            delay = 2, city = "Men-nefer", sender = EventSender.pharaoh)
        t.gift(8, Resource.grain, or_resources = [Resource.lettuce, Resource.chickpeas], amount_range = int2(13, 15),
            delay = 3, city = "Men-nefer", sender = EventSender.pharaoh)
        t.request(9, Resource.gems, amount_range = int2(8, 10), year = 5, month = Month.february, months = 4,
            subtype = EventSubtype.city_generic_trouble, city = "Qadesh", ok = 10, ok_reason = EventReason.no_cause,
            refused = 12, refused_reason = EventReason.direct_result, late = 12,
            late_reason = EventReason.in_spite_of)
        t.request(10, Resource.weapons, 20, delay_range = int2(12, 14), months = 4,
            subtype = EventSubtype.city_generic_trouble, city = "Qadesh", ok = 12,
            ok_reason = EventReason.in_spite_of, refused = 12, refused_reason = EventReason.direct_result, late = 12,
            late_reason = EventReason.in_spite_of)
        t.invasion(11, EventInvader.enemy, amount_range = int2(40, 45), months = 10, point = 2,
            point_range = int2(1, 3))
        t.city_status(12, EventSubtype.lost_trade_route, delay = 1, city = "Qadesh", ok = 11)
        t.event(13, EventType.contaminated_water, year_range = int2(14, 18), month = Month.august, recurring = true)
        t.demand_rises(14, Resource.copper, year_range = int2(5, 10), month = Month.july, city = "Rowarty")
        t.demand_rises(15, Resource.timber, year_range = int2(8, 13), month = Month.october, city = "Men-nefer")
        t.request(16, Resource.oil, amount_range = int2(7, 9), year_range = int2(4, 7), month = Month.april,
            recurring = true, months = 9, city = "Waset", ok = 17, ok_reason = EventReason.direct_result, refused = 3,
            refused_reason = EventReason.direct_result, late = 4, late_reason = EventReason.in_spite_of)
        t.gift(17, Resource.granite, amount_range = int2(8, 10), delay = 2, city = "Waset")
        t.event(18, EventType.sea_trade_problem, year_range = int2(11, 13), month = Month.june)
        t.wages(19, 4, year_range = int2(5, 15))
        t.request(20, Resource.fish, or_resources = [Resource.grain], amount_range = int2(6, 9), year = 3,
            month = Month.july, months = 6, subtype = EventSubtype.famine, city = "Tyre", ok = 21,
            ok_reason = EventReason.direct_result, refused = 22, refused_reason = EventReason.no_cause, late = 21,
            late_reason = EventReason.in_spite_of)
        t.city_status(21, EventSubtype.new_trade_route, delay = 1, city = "Tyre")
        t.request(22, Resource.fish, amount_range = int2(8, 10), delay_range = int2(18, 22), months = 5,
            subtype = EventSubtype.famine, city = "Tyre", ok = 21, ok_reason = EventReason.direct_result, refused = 3,
            refused_reason = EventReason.direct_result, late = 21, late_reason = EventReason.in_spite_of)
        t.wages(23, 4, year_range = int2(20, 25))
        t.request(24, Resource.timber, amount_range = int2(12, 18), year_range = int2(14, 17), month = Month.march,
            recurring = true, months = 10, city = "Timna", ok = 25, ok_reason = EventReason.direct_result,
            refused = 3, refused_reason = EventReason.direct_result, late = 26, late_reason = EventReason.in_spite_of)
        t.gift(25, Resource.chickpeas, or_resources = [Resource.grain, Resource.lettuce], amount_range = int2(12, 18),
            delay = 2, city = "Timna")
        t.gift(26, Resource.grain, or_resources = [Resource.chickpeas, Resource.lettuce], amount_range = int2(8, 15),
            delay_range = int2(4, 6), city = "Timna")
        t.event(27, EventType.sea_trade_problem, year_range = int2(12, 25), month = Month.september)
        t.request(28, Resource.timber, amount_range = int2(16, 20), year = 8, months = 12,
            subtype = EventSubtype.construction_project, city = "Itjtawy", ok = 29,
            ok_reason = EventReason.direct_result, refused = 3, refused_reason = EventReason.direct_result, late = 29,
            late_reason = EventReason.in_spite_of)
        t.city_status(29, EventSubtype.new_trade_route, delay = 2, city = "Itjtawy")
        t.invasion(30, EventInvader.pharaoh, amount_range = int2(19, 28), by_favour = true, months = 10, point = 9,
            target = EventAttack.troops, warships = 3)
        t.invasion(31, EventInvader.enemy, amount_range = int2(30, 37), year_range = int2(11, 13),
            month = Month.april, months = 7, point = 5, target = EventAttack.best_buildings)
    }
}
