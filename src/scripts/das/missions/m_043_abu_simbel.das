module m_043_abu_simbel

require mission_base

// Mission 43 — Abu Simbel, "Colossi of Abu Simbel". Rank 5 (Royal Mayor).
//
// - ok, refused and late of a scenario event are indices of the list it stands in. The invasions of that list do not
//   run, except Pharaoh's army (by favour): the two Nubian raids are the t.raid rows with the same ids.
// - Raid 20 creates the chained rows as it attacks and starts 1021 and 1022; 1000 + i, i = index in the event list.
// - Their cities are the numbers 5 to 8 of the original events, taken for city names. None of them is on this map.
[mission(id = 43)]
struct AbuSimbel : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Abu Simbel"
        m.map_file = "data/maps/m_043_abu_simbel.map"
        m.briefing_speech = "Voice/Mission/C43_mission.mp3"
        m.victory_speech = "Voice/Mission/C43_victory.mp3"
        m.next_mission = 44

        m.player_rank = 5
        m.initial_funds.set(16000, 8000, 8000, 8000, 6000)
        m.rescue_loans.set(4000, 2670, 2000, 1340, 1060)
        m.debt_interest.set(6, 8, 10, 12, 14)
        m.carry_infantry = true

        m.goals.population = 2200
        m.goals.culture = 35
        m.goals.prosperity = 35
        m.goals.monuments = 44
        m.goals.kingdom = 80
        m.goals.housing_count = 0
        m.goals.housing_level = 10
        m.goals.milestone25_year = 5
        m.goals.milestone50_year = 9
        m.goals.milestone75_year = 13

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
            BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm, BuildingType.lettuce_farm,
            BuildingType.cattle_ranch, BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.gold_mine,
            BuildingType.gemstone_mine, BuildingType.sandstone_quarry, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra,
            BuildingType.temple_complex_ptah, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library, BuildingType.zoo,
            BuildingType.abu_simbel
        ])

        m.entry_point = int2(88, 32)
        m.exit_point = int2(95, 72)
        m.river_entry_point = int2(80, 87)
        m.river_exit_point = int2(50, 5)
        m.disembark_points.set([(62, 40), (59, 31)])
        m.invasion_points_land.set([(51, 51)])
        m.invasion_points_sea.set([(105, 4)])
        m.predators.add(tile = int2(43, 19))
        m.predators.add(tile = int2(14, 60))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Abu Simbel", kind = EmpireCity.ours, idx = 27, pos = int2(777, 1328),
            produces = [Resource.meat, Resource.figs, Resource.clay, Resource.barley, Resource.sandstone])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(575, 494),
            route = 4, cost_to_open = 1300, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.chickpeas, 4000), (Resource.beer, 2500),
                (Resource.timber, 1500)],
            buys = [(Resource.barley, 2500), (Resource.luxury_goods, 1500), (Resource.sandstone, 2500)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(818, 925), route = 3,
            cost_to_open = 650, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.straw, 4000), (Resource.pottery, 1500),
                (Resource.flax, 2500), (Resource.linen, 2500)], buys = [(Resource.luxury_goods, 2500)])
        m.cities.add(name = "Sumur", kind = EmpireCity.egyptian_trading, idx = 26, pos = int2(874, 39), route = 7,
            cost_to_open = 2000, by_sea = true,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 4000)],
            buys = [(Resource.chickpeas, 2500), (Resource.figs, 2500), (Resource.linen, 1500)])
        m.cities.add(name = "Heh", kind = EmpireCity.egyptian_trading, idx = 28, pos = int2(702, 1412), route = 1,
            cost_to_open = 140, by_sea = true, sells = [(Resource.gems, 2500)],
            buys = [(Resource.meat, 4000), (Resource.chickpeas, 4000), (Resource.pottery, 2500),
                (Resource.linen, 1500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.egyptian_trading, idx = 30, pos = int2(755, 1514), route = 2,
            cost_to_open = 400, by_sea = true, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.figs, 4000), (Resource.linen, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 31, pos = int2(1137, 1343),
            route = 5, cost_to_open = 400, sells = [(Resource.gems, 2500), (Resource.copper, 1500)],
            buys = [(Resource.beer, 1500), (Resource.linen, 2500)])
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign, idx = 0, pos = int2(424, 653))
        m.cities.add(name = "Qadesh", kind = EmpireCity.egyptian, idx = 3, pos = int2(952, 2))
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 22, pos = int2(901, 253))
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign, idx = 23, pos = int2(692, 56))
        m.cities.add(name = "Timna", kind = EmpireCity.foreign, idx = 24, pos = int2(898, 469))
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.foreign, idx = 29, pos = int2(648, 1153), route = 6,
            cost_to_open = 150)
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 32, pos = int2(860, 1164))
        m.cities.add(name = "Piramesse", kind = EmpireCity.pharaoh, idx = 33, pos = int2(582, 405))

        m.routes.add(route = 1, by_sea = true, points = [
            (740, 1432), (762, 1416), (781, 1395), (789, 1377), (800, 1366), (800, 1355)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (750, 1534), (736, 1525), (723, 1513), (713, 1504), (715, 1500), (730, 1501), (736, 1496), (730, 1482),
            (712, 1480), (702, 1473), (694, 1464), (717, 1457), (718, 1449), (735, 1436), (758, 1416), (783, 1392),
            (788, 1378), (800, 1367), (803, 1358)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (817, 956), (821, 972), (813, 986), (826, 998), (833, 1010), (852, 1025), (867, 1036), (866, 1048),
            (879, 1066), (878, 1092), (884, 1103), (879, 1111), (887, 1134), (883, 1160), (892, 1186), (894, 1197),
            (890, 1208), (901, 1219), (905, 1231), (891, 1268), (878, 1302), (864, 1320), (848, 1304), (824, 1319),
            (813, 1335)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (586, 527), (588, 548), (593, 585), (598, 595), (597, 610), (584, 629), (583, 647), (570, 672),
            (567, 723), (582, 740), (595, 775), (598, 794), (621, 814), (640, 823), (652, 841), (673, 851),
            (678, 864), (702, 883), (719, 888), (721, 900), (743, 917), (760, 912), (763, 924), (774, 935),
            (813, 906), (825, 924), (820, 961), (811, 987), (834, 1014), (864, 1034), (867, 1052), (878, 1066),
            (884, 1102), (879, 1118), (886, 1136), (883, 1167), (895, 1196), (891, 1211), (906, 1231), (884, 1284),
            (864, 1320), (846, 1303), (823, 1319), (810, 1336)
        ])
        m.routes.add(route = 5, points = [
            (1137, 1347), (1116, 1348), (1087, 1317), (1048, 1307), (1012, 1294), (974, 1282), (947, 1275),
            (930, 1285), (915, 1315), (889, 1332), (855, 1339), (815, 1342)
        ])
        m.routes.add(route = 6, points = [
            (662, 1184), (659, 1204), (664, 1221), (682, 1237), (739, 1264), (753, 1301), (782, 1340)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (889, 71), (864, 118), (830, 296), (730, 337), (639, 357), (612, 390), (589, 404), (585, 425),
            (568, 441), (555, 477), (573, 507), (587, 539), (596, 591), (599, 608), (584, 633), (571, 672),
            (569, 725), (584, 746), (599, 795), (640, 823), (652, 841), (675, 852), (698, 879), (720, 888),
            (727, 905), (744, 917), (759, 916), (775, 937), (815, 907), (828, 928), (820, 963), (813, 988),
            (834, 1014), (865, 1036), (868, 1056), (878, 1067), (881, 1102), (887, 1133), (883, 1166), (897, 1193),
            (892, 1210), (906, 1230), (866, 1320), (846, 1302), (824, 1316), (812, 1333)
        ])

        m.ornaments.add(pos = int2(906, 49), image_id = 13863, expanded_image_id = 8)

        m.add_region_labels()
        m.move_label("#palestine", int2(865, 144))
        m.move_label("#lebanon", int2(908, 93))
        m.move_label("#canaan", int2(854, 294))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_abu_simbel"
        t.image_packs.set([Pack.enemy_nubian, Pack.enemy_egyptian])
        t.start_year = -1270
        t.climate = Climate.desert
        t.monuments.set([GoalMonument.abu_simbel, GoalMonument.none, GoalMonument.none])
        t.empire_map = 23
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        t.event(0, EventType.blood_river, year = 4, month = Month.november, amount = 3)
        t.event(1, EventType.frogs, year = 10, month = Month.may, amount = 4)
        t.wages(2, 2, year = 3, month = Month.april)
        t.request(3, Resource.sandstone, 34, year_range = int2(3, 6), month = Month.february, recurring = true,
            months = 12, subtype = EventSubtype.construction_project, sender = EventSender.pharaoh, ok = 4, refused = 7,
            late = 6)
        t.reputation(4, 2, delay = 1)
        t.reputation(5, 4, delay = 1)
        t.reputation(6, -2, delay = 1)
        t.reputation(7, -5, delay = 2)
        t.gift(8, Resource.linen, 15, year_range = int2(2, 5), month = Month.november, recurring = true, city = "Waset",
            ok = 9)
        t.request(9, Resource.luxury_goods, 9, delay_range = int2(0, 2), months = 11, city = "Waset", ok = 5,
            refused = 7, late = 4)
        t.request(10, Resource.figs, 7, tag = 2010, year = 5, month = Month.april, months = 6, city = "Kerma",
            ok = 11, refused = 12, late = 13)
        t.gift(11, Resource.deben, 334, delay = 1, city = "Kerma")
        t.invasion(12, EventInvader.enemy, 25, delay = 1, months = 6, point = 2, point_range = int2(1, 3))
        t.gift(13, Resource.luxury_goods, 3, delay = 2, city = "Kerma")
        t.request(14, Resource.figs, 7, year = 2, month = Month.may, months = 12, subtype = EventSubtype.famine,
            city = "Kharga Oasis", ok = 15, refused = 6, late = 15, late_reason = EventReason.in_spite_of)
        t.city_status(15, EventSubtype.new_trade_route, delay = 1, city = "Kharga Oasis")
        t.event(16, EventType.clay_pit_flood, year = 14, month = Month.july, amount = 8)
        t.wages(17, 2, year = 4)
        t.request(18, Resource.luxury_goods, 6, year_range = int2(6, 10), month = Month.november, recurring = true,
            months = 9, sender = EventSender.pharaoh, ok = 19, refused = 7, late = 4)
        t.gift(19, Resource.linen, 10, delay = 1, sender = EventSender.pharaoh, ok = 5,
            ok_reason = EventReason.incidentally, refused = 4, refused_reason = EventReason.no_cause, late = 4,
            late_reason = EventReason.no_cause)
        t.invasion(20, EventInvader.enemy, 27, year = 8, month = Month.february, months = 9, point = 3,
            target = EventAttack.troops, ok = 21, ok_reason = EventReason.direct_result)
        t.city_status(21, EventSubtype.lost_trade_route, delay_range = int2(1, 3), city = "Heh", ok = 22,
            ok_reason = EventReason.direct_result)
        t.request(22, Resource.troops, 12, delay = 12, months = 8, subtype = EventSubtype.distant_battle,
            city = "Heh", sender = EventSender.pharaoh, ok = 23, refused = 7)
        t.city_status(23, EventSubtype.foreign_city_conquered, delay = 2, city = "Heh", ok = 24)
        t.city_status(24, EventSubtype.new_trade_route, city = "Heh", ok = 4, ok_reason = EventReason.no_cause)
        t.request(25, Resource.pottery, 11, year = 9, month = Month.august, months = 7, city = "Pwenet",
            routes = int2(5, 6), ok = 4, refused = 7)
        t.invasion(26, EventInvader.pharaoh, 15, by_favour = true, months = 8, point = 9, target = EventAttack.food,
            warships = 2)

        t.chained.city_status(1021, EventSubtype.lost_trade_route, city = "Bubastis")
        t.chained.reputation(1004, 2)
        t.chained.city_status(1024, EventSubtype.new_trade_route, city = "Bubastis", ok = 1004,
            ok_reason = EventReason.no_cause)
        t.chained.city_status(1023, EventSubtype.foreign_city_conquered, city = "Byblos", ok = 1024)
        t.chained.reputation(1007, -5)
        t.chained.request(1022, Resource.troops, 12, months = 8, subtype = EventSubtype.distant_battle,
            city = "Bubastis", sender = EventSender.pharaoh, ok = 1023, refused = 1007)

        t.raid(12, EventInvader.enemy, 25, months = 6, point_range = int2(1, 3))
        t.raid(20, EventInvader.enemy, 27, year = 8, month = Month.february, months = 9, point = 3,
            target = EventAttack.troops)
    }

    function on_raid(id, seq : int) {
        if (id != 20) {
            return
        }
        for (i in 0..length(plan.chained)) {
            let row & = unsafe(plan.chained[i])
            let starts = row.tag == 1021 || row.tag == 1022
            row.create(row.tag, !starts)
            row.link(row.tag)
            if (starts) {
                city_request_execute(row.tag)
            }
        }
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 2010 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i12", 1)
        }
    }
}
