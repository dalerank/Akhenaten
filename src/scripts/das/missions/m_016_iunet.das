module m_016_iunet

require mission_base

// Mission 16 — Iunet (Dendera), "The defense of Egypt". Rank 6 (Royal Governor).
//
// - Kushite raids sail from the first sea point, the Egyptian one, sent when the limestone is refused, from the second.
// - In the original a late meat or pottery delivery leads to raid 8. That raid is on the calendar and no chained event,
//   so nothing more is sent for it, as in the original.
// - The two events that open routes name Iunet itself in the original; they are pointed at Men-nefer and Abu, whose
//   goods are filled in because the original leaves them empty.
// - Tags: 1000 + i chained events, 2000 + i calendar events, 2009 + n clay pit floods, 7000 + i Pharaoh's army; i and
//   the raid ids are event indices of the original scenario.
[mission(id = 16)]
struct Iunet : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Iunet"
        m.map_file = "data/maps/m_016_iunet.map"
        m.briefing_speech = "Voice/Mission/216_mission.mp3"
        m.victory_speech = "Voice/Mission/216_victory.mp3"
        m.next_mission = 18

        m.player_rank = 6
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(5000, 3300, 2500, 1700, 1300)
        m.debt_interest.set(4, 6, 8, 10, 12)

        m.goals.population = 4000
        m.goals.culture = 30
        m.goals.prosperity = 30
        m.goals.monuments = 9
        m.goals.kingdom = 65
        m.goals.housing_level = 16

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.village_palace, BuildingType.hunting_lodge, BuildingType.work_camp,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.bricks_workshop, BuildingType.jewels_workshop,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.papyrus_workshop,
            BuildingType.weaver_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.temple_bast, BuildingType.shrine_bast, BuildingType.grain_farm, BuildingType.barley_farm,
            BuildingType.figs_farm, BuildingType.fishing_wharf, BuildingType.cattle_ranch, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.granite_quarry, BuildingType.gold_mine,
            BuildingType.clay_pit, BuildingType.low_bridge, BuildingType.ferry, BuildingType.small_mastaba,
            BuildingType.medium_mastaba, BuildingType.library, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])

        m.entry_point = int2(37, 32)
        m.exit_point = int2(48, 21)
        m.river_entry_point = int2(123, 53)
        m.river_exit_point = int2(3, 71)
        m.disembark_points.set([(32, 61), (94, 49), (50, 55)])
        m.fishing_points.set([(73, 41), (110, 53), (106, 80), (48, 62)])
        m.invasion_points_land.set([(128, 119), (91, 4)])
        m.invasion_points_sea.set([(79, 49), (115, 72)])
        m.predators.add(tile = int2(39, 63))
        m.predators.add(tile = int2(113, 85))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Iunet", kind = EmpireCity.ours, idx = 5, pos = int2(783, 892),
            produces = [Resource.meat, Resource.fish, Resource.clay, Resource.limestone, Resource.granite,
                Resource.copper], buys = [(Resource.straw, NO_LIMIT)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(766, 1345), route = 1,
            cost_to_open = 480, sells = [(Resource.barley, 2500), (Resource.beer, 2500)],
            buys = [(Resource.timber, 2500), (Resource.granite, 4000), (Resource.copper, 2500)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(612, 1356),
            route = 2, cost_to_open = 820, sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.papyrus, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign_trading, idx = 6, pos = int2(732, 1491), route = 3,
            cost_to_open = 870, by_sea = true, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.linen, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 0, pos = int2(874, 1158), route = 4,
            cost_to_open = 390, by_sea = true, sells = [(Resource.straw, 2500), (Resource.chickpeas, 2500)],
            buys = [(Resource.granite, 2500), (Resource.pottery, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Dahshur", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(570, 530), route = 6,
            cost_to_open = 620, by_sea = true,
            sells = [(Resource.straw, 4000), (Resource.barley, 2500), (Resource.beer, 2500),
                (Resource.limestone, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.gems, 2500), (Resource.stone, 2500),
                (Resource.granite, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 8, pos = int2(535, 467), route = 7,
            cost_to_open = 700, by_sea = true, sells = [(Resource.straw, 2500), (Resource.beer, 2500)],
            buys = [(Resource.granite, 2500), (Resource.gold, 2500), (Resource.pottery, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(891, 68), route = 10,
            cost_to_open = 1400, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.gems, 2500)])
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian, idx = 1, pos = int2(372, 654))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 7, pos = int2(22, 341))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 10, pos = int2(797, 1011))
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 11, pos = int2(523, 539))

        m.routes.add(route = 1, points = [(792, 1350), (839, 1298), (877, 1175), (808, 1020), (806, 916)])
        m.routes.add(route = 2, points = [
            (631, 1377), (658, 1372), (670, 1370), (684, 1366), (695, 1364), (715, 1357), (728, 1353), (740, 1354),
            (775, 1362), (776, 1363), (772, 1364), (778, 1365), (780, 1367), (778, 1357), (784, 1333), (788, 1321),
            (780, 1308), (780, 1299), (785, 1285), (785, 1279), (782, 1259), (784, 1253), (789, 1245), (789, 1232),
            (789, 1214), (786, 1196), (766, 1176), (763, 1159), (769, 1152), (782, 1135), (791, 1115), (792, 1112),
            (792, 1104), (790, 1094), (790, 1077), (795, 1070), (800, 1058), (802, 1048), (804, 1036), (804, 1034),
            (800, 989), (798, 947), (805, 919)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (741, 1497), (729, 1484), (710, 1481), (700, 1473), (694, 1464), (717, 1458), (729, 1438), (751, 1424),
            (761, 1409), (774, 1404), (781, 1397), (788, 1384), (800, 1350), (810, 1339), (827, 1315), (847, 1303),
            (864, 1320), (879, 1300), (898, 1249), (905, 1229), (897, 1214), (888, 1209), (895, 1198), (883, 1151),
            (887, 1133), (879, 1108), (882, 1098), (876, 1082), (880, 1066), (864, 1048), (862, 1033), (850, 1020),
            (833, 1012), (822, 996), (812, 986), (818, 968), (816, 957), (828, 943), (812, 917)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (885, 1169), (882, 1156), (886, 1138), (879, 1123), (879, 1122), (878, 1116), (877, 1111), (882, 1104),
            (882, 1098), (876, 1087), (877, 1080), (879, 1071), (876, 1064), (874, 1059), (870, 1055), (867, 1053),
            (866, 1050), (864, 1045), (864, 1037), (862, 1034), (851, 1023), (838, 1015), (827, 1003), (823, 997),
            (818, 994), (812, 984), (816, 976), (818, 968), (816, 964), (816, 958), (822, 951), (829, 945),
            (822, 924), (813, 917)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (591, 548), (593, 579), (599, 599), (599, 612), (583, 631), (582, 648), (570, 666), (569, 711),
            (567, 723), (582, 740), (591, 769), (597, 782), (596, 795), (613, 813), (626, 818), (643, 825),
            (655, 836), (655, 845), (674, 853), (677, 861), (690, 871), (703, 885), (717, 888), (724, 901),
            (739, 912), (745, 918), (757, 914), (761, 924), (773, 934), (783, 932), (806, 916)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (564, 497), (583, 523), (589, 545), (593, 599), (598, 595), (599, 614), (585, 629), (581, 644),
            (573, 661), (568, 687), (568, 712), (567, 724), (582, 738), (587, 763), (597, 778), (597, 798),
            (614, 814), (625, 817), (629, 824), (644, 824), (653, 833), (654, 842), (673, 853), (679, 866),
            (692, 874), (698, 882), (717, 887), (722, 901), (737, 910), (744, 919), (756, 914), (763, 926),
            (774, 936), (807, 917)
        ])
        m.routes.add(route = 10, by_sea = true, points = [
            (898, 87), (874, 108), (868, 161), (841, 305), (754, 355), (727, 356), (698, 376), (674, 373),
            (638, 357), (634, 373), (651, 398), (652, 407), (628, 425), (597, 444), (590, 458), (573, 465),
            (576, 519), (587, 531), (592, 578), (600, 609), (584, 630), (583, 649), (570, 669), (570, 711),
            (565, 721), (573, 733), (583, 742), (590, 774), (596, 778), (596, 797), (612, 813), (624, 816),
            (627, 823), (640, 824), (654, 833), (656, 844), (675, 856), (680, 866), (701, 882), (718, 888),
            (723, 899), (737, 916), (754, 918), (757, 914), (765, 928), (775, 936), (806, 919)
        ])

        m.ornaments.add(pos = int2(508, 485), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(503, 535), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(602, 526), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(563, 579), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(729, 927), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(845, 1091), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(785, 1328), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(614, 545), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
        m.move_label("#lower_egypt", int2(407, 480))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_dendera"
        t.image_packs.set([Pack.enemy_kushite, Pack.enemy_egyptian, Pack.mastaba, Pack.temple_bast])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.kushite

        t.scenario_events.add(tag = 7019, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 15, months = 9, point = 1,
            target = EventAttack.food, ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7020, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 45, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7021, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 30, point = 8, ok = 3,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7022, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 30, point = 7)

        t.chained.add(tag = 2009, event = EventType.clay_pit_flood, amount = 7)

        t.chained_group("shared_kr_leaves_wired")
        t.chained.add(tag = 1002, event = EventType.reputation_decrease, amount = 10, months = 4)

        t.chained_group("fish_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.city_status_change, amount = 10, months = 4,
            subtype = EventSubtype.new_trade_route, city = "Men-nefer")

        t.chained_group("meat_leaves_wired")
        t.chained.add(tag = 1005, event = EventType.reputation_increase, amount = 10, months = 18, ok = 1006)
        t.chained.add(tag = 1006, event = EventType.city_status_change, amount = 16, months = 8,
            subtype = EventSubtype.new_trade_route, city = "Abu")
        t.chained.add(tag = 1007, event = EventType.reputation_decrease, amount = 5, months = 18)

        t.chained_group("pottery_leaves_wired")
        t.chained.add(tag = 1011, event = EventType.reputation_increase, amount = 10, months = 2)

        t.chained_group("limestone_leaves_wired")
        t.chained.add(tag = 1015, event = EventType.gift_from_pharaoh, resource = Resource.meat, amount = 15,
            months = 2)
        t.chained.add(tag = 1018, event = EventType.reputation_decrease, amount = 40, months = 2)

        t.calendar.add(tag = 2000, event = EventType.request, year = 1, month = Month.january, or_later = true,
            resource = Resource.fish, amount = 4, months = 12, subtype = EventSubtype.festival,
            sender = EventSender.pharaoh, ok = 1001, ok_reason = EventReason.incidentally, refused = 1002,
            refused_reason = EventReason.incidentally, late = 1002, late_reason = EventReason.incidentally,
            done = "event0_fish_done")
        t.calendar.add(tag = 2004, event = EventType.request, year = 3, month = Month.march, or_later = true,
            resource = Resource.meat, amount = 2, months = 12, sender = EventSender.city, ok = 1005, refused = 1002,
            late = 1007, done = "event4_meat_done")
        t.calendar.add(tag = 2009, year = 4, month = Month.february, or_later = true, done = "event9_clay_done")
        t.calendar.add(tag = 2010, event = EventType.request, year = 5, month = Month.march, or_later = true,
            resource = Resource.pottery, amount = 15, months = 12, sender = EventSender.city, ok = 1011,
            refused = 1002, late = 1007, done = "event10_pottery_done")
        t.calendar.add(tag = 2014, event = EventType.request, year = 10, month = Month.june, or_later = true,
            resource = Resource.limestone, amount = 15, months = 12, subtype = EventSubtype.construction_project,
            sender = EventSender.pharaoh, ok = 1015, refused = 1018, late = 1002, done = "event14_limestone_done")

        t.raids.add(key = "i3", id = 3, year = 2, month = Month.august, size = 0, months = 9, point = 9,
            warships = 1)
        t.raids.add(key = "i8", id = 8, year = 4, month = Month.january, size = 10, months = 9, point = 9,
            warships = 2)
        t.raids.add(key = "i12", id = 12, year = 5, month = Month.november, size = 20, months = 9, point = 9,
            warships = 4)
        t.raids.add(key = "i13", id = 13, year = 8, month = Month.january, size = 32, months = 12, point = 9,
            target = EventAttack.food, warships = 5)
        t.raids.add(key = "i17", id = 17, year = 16, month = Month.november, size = 48, months = 18, point = 9,
            target = EventAttack.food, warships = 8, fires = 1011)
        t.raids.add(key = "i16", id = 16, invader = EventInvader.egypt, size = 24, months = 2, point = 10,
            target = EventAttack.food, warships = 6)
    }

    function on_due(tag : int) {
        let flood & = unsafe(plan.chained[0])
        let pits = city_count_total_buildings(int(BuildingType.clay_pit))
        for (i in 0..(pits * flood.amount + 99) / 100) {
            self.run_event(flood, tag + i)
        }
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 2014 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i16", 2, 1018)
        }
    }
}
