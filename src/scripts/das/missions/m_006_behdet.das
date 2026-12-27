module m_006_behdet

require mission_tools

// Mission 6 — Behdet (Apollinopolis), "Pharaoh's Navy". Rank 2 (Royal Scholar).
//
// - The original failed flood repeats from year 10 with an unknown interval; it is fired every year here.
[mission(id = 6)]
struct Behdet : ChainMission {
    function config(var m : mission_config_t) {
        m.title = "Behdet"
        m.map_file = "data/maps/m_006_behdet.map"
        m.briefing_speech = "Voice/Mission/206_mission.mp3"
        m.victory_speech = "Voice/Mission/206_victory.mp3"

        m.choice_title = int2(144, 22)
        m.choice.add(id = 8, name = "Selima", tooltip = int2(144, 23), pos = int2(620, 420))
        m.choice.add(id = 9, name = "Abu", tooltip = int2(144, 24), pos = int2(640, 480))

        m.player_rank = 2
        m.initial_funds.set(10000, 5000, 5000, 5000, 3750)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)

        m.goals.population = 2500
        m.goals.culture = 15
        m.goals.prosperity = 20
        m.goals.monuments = 11
        m.goals.kingdom = 45
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.roadblock, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.village_palace, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.water_supply,
            BuildingType.apothecary, BuildingType.physician, BuildingType.work_camp, BuildingType.chickpeas_farm,
            BuildingType.barley_farm, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.weaponsmith,
            BuildingType.scribal_school, BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.gold_mine,
            BuildingType.pottery_workshop, BuildingType.weaver_workshop, BuildingType.brewery_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.shipwright,
            BuildingType.fishing_wharf, BuildingType.low_bridge, BuildingType.ferry, BuildingType.dock,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.bricklayers_guild,
            BuildingType.small_mastaba, BuildingType.medium_mastaba, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.festival_square,
            BuildingType.pavillion, BuildingType.dance_school
        ])

        m.entry_point = int2(21, 34)
        m.exit_point = int2(79, 88)
        m.river_entry_point = int2(96, 68)
        m.river_exit_point = int2(41, 17)
        m.disembark_points.set([(59, 40), (-1, -1), (68, 42)])
        m.fishing_points.set([(73, 38), (89, 61)])
        m.invasion_points_sea.set([(97, 67)])
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Behdet", kind = EmpireCity.ours, idx = 1, pos = int2(836, 1069), by_sea = true,
            produces = [Resource.chickpeas, Resource.fish, Resource.clay, Resource.barley, Resource.reeds],
            buys = [(Resource.bricks, NO_LIMIT), (Resource.linen, NO_LIMIT), (Resource.gems, NO_LIMIT),
                (Resource.luxury_goods, NO_LIMIT), (Resource.timber, NO_LIMIT)])
        m.cities.add(name = "Perwadjyt", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(494, 364),
            route = 1, cost_to_open = 1000, by_sea = true,
            sells = [(Resource.figs, 2500), (Resource.clay, 2500), (Resource.bricks, 4000),
                (Resource.pottery, 2500), (Resource.reeds, 2500)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 5, pos = int2(797, 1011), route = 2,
            cost_to_open = 300,
            sells = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.flax, 2500),
                (Resource.linen, 2500)], buys = [(Resource.papyrus, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 3, pos = int2(535, 491),
            route = 3, cost_to_open = 750, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Timna", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(906, 456), route = 4,
            cost_to_open = 750,
            sells = [(Resource.weapons, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.copper, 2500)],
            buys = [(Resource.fish, 2500), (Resource.beer, 2500), (Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(891, 68), route = 5,
            cost_to_open = 1000, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.gems, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Abedju", kind = EmpireCity.egyptian, idx = 0, pos = int2(696, 907))
        m.cities.add(name = "Nubt", kind = EmpireCity.egyptian, idx = 6, pos = int2(800, 933))
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian, idx = 8, pos = int2(687, 871))
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.foreign, idx = 27, pos = int2(619, 1362))

        m.routes.add(route = 1, by_sea = true, points = [
            (879, 1107), (883, 1075), (876, 1061), (865, 1048), (862, 1034), (850, 1020), (833, 1014), (814, 985),
            (828, 941), (821, 919), (812, 909), (804, 918), (792, 919), (784, 929), (773, 934), (762, 923),
            (758, 914), (745, 917), (679, 863), (675, 850), (666, 849), (655, 837), (647, 826), (632, 820),
            (613, 811), (600, 798), (596, 775), (586, 762), (585, 738), (569, 728), (565, 716), (571, 705),
            (569, 677), (573, 663), (585, 644), (583, 630), (600, 609), (598, 596), (594, 589), (592, 580),
            (589, 562), (592, 552), (583, 533), (551, 473), (544, 461), (541, 432), (533, 417), (534, 406),
            (509, 381)
        ])
        m.routes.add(route = 2, points = [(858, 1094), (812, 1027)])
        m.routes.add(route = 3, by_sea = true, points = [
            (877, 1102), (881, 1081), (879, 1068), (867, 1048), (860, 1029), (842, 1018), (814, 986), (832, 943),
            (816, 908), (798, 917), (785, 929), (772, 934), (757, 916), (745, 916), (684, 866), (674, 852),
            (653, 840), (649, 826), (630, 821), (613, 814), (599, 799), (597, 781), (584, 760), (585, 741),
            (566, 721), (572, 711), (570, 664), (588, 646), (585, 629), (595, 619), (600, 607), (590, 580),
            (590, 553), (573, 513)
        ])
        m.routes.add(route = 4, points = [
            (922, 477), (882, 488), (833, 491), (738, 497), (697, 502), (679, 531), (681, 546), (689, 557),
            (706, 570), (717, 582), (720, 597), (729, 610), (754, 636), (776, 652), (781, 663), (782, 678),
            (780, 704), (773, 721), (771, 736), (786, 774), (812, 845), (824, 882), (824, 907), (815, 951),
            (806, 996), (813, 1029), (853, 1087)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (861, 1096), (879, 1096), (883, 1075), (868, 1048), (835, 1012), (816, 992), (834, 942), (812, 909),
            (777, 934), (741, 912), (676, 860), (652, 838), (652, 828), (602, 807), (597, 777), (585, 761),
            (586, 740), (568, 726), (568, 716), (571, 667), (585, 645), (584, 635), (603, 606), (588, 564),
            (593, 551), (559, 496), (560, 479), (544, 461), (546, 441), (550, 406), (558, 397), (549, 390),
            (553, 380), (549, 362), (520, 358), (529, 338), (552, 341), (571, 347), (584, 340), (604, 328),
            (635, 340), (678, 357), (748, 331), (807, 312), (839, 277), (843, 196), (845, 137), (855, 99), (870, 90),
            (906, 85)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (866, 1319), (883, 1295), (889, 1267), (898, 1251), (905, 1234), (901, 1217), (889, 1211), (889, 1204),
            (894, 1198), (892, 1193), (896, 1176), (879, 1159), (888, 1135), (879, 1117), (881, 1102), (884, 1099)
        ])

        m.ornaments.add(pos = int2(523, 494), image = "pharaoh_general/empire_bits_00120")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_soldiers_and_forts"
        t.image_packs.set([Pack.enemy_nubian, Pack.enemy_egyptian])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open

        t.scenario_events.add(tag = 7019, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 45, months = 11, point = 7,
            point_range = int2(1, 8))

        t.chained.add(tag = 101, event = EventType.reputation_increase, amount = 6)
        t.chained.add(tag = 102, event = EventType.reputation_decrease, amount = 6)
        t.chained.add(tag = 103, event = EventType.reputation_decrease, amount = 4)
        t.chained.add(tag = 201, event = EventType.gift_from_pharaoh, resource = Resource.bricks, amount = 28)
        t.chained.add(tag = 202, event = EventType.reputation_decrease, amount = 3)
        t.chained.add(tag = 401, event = EventType.reputation_increase, amount = 7)
        t.chained.add(tag = 402, event = EventType.reputation_decrease, amount = 10)
        t.chained.add(tag = 403, event = EventType.reputation_decrease, amount = 3)
        t.chained.add(tag = 501, event = EventType.reputation_increase, amount = 12)
        t.chained.add(tag = 502, event = EventType.reputation_decrease, amount = 7)
        t.chained.add(tag = 503, event = EventType.reputation_decrease, amount = 3)
        t.chained.add(tag = 701, event = EventType.reputation_increase, amount = 8)

        t.calendar.add(tag = 601, event = EventType.demand_increase, year = 1, month = Month.january,
            or_later = true, resource = Resource.papyrus, amount = 6, done = "papyrus_demand_increased")
        t.calendar.add(tag = 1, event = EventType.request, year = 1, month = Month.august, or_later = true,
            resource = Resource.pottery, amount = 14, months = 9, ok = 101, refused = 102, late = 103,
            done = "pharaoh_pottery_requested")
        t.calendar.add(tag = 2, event = EventType.request, year = 2, month = Month.january, or_later = true,
            resource = Resource.beer, amount = 11, months = 12, ok = 201, refused = 202, late = 202,
            done = "pharaoh_beer_requested")
        t.calendar.add(tag = 4, event = EventType.request, year = 3, month = Month.april, or_later = true,
            resource = Resource.fish, amount = 13, months = 12, ok = 401, refused = 402, late = 403,
            done = "pharaoh_fish_requested")
        t.calendar.add(tag = 5, event = EventType.request, year = 17, month = Month.january, or_later = true,
            resource = Resource.beer, amount = 21, months = 16, ok = 501, refused = 502, late = 503,
            done = "pharaoh_beer_late_requested")
        t.calendar.add(tag = 801, event = EventType.clay_pit_flood, year = 8, month = Month.july, or_later = true,
            amount = 8, done = "clay_pit_flood_done")
        t.calendar.add(tag = 3800, event = EventType.failed_flood, year = 10, month = Month.january,
            every_year = true, amount = 8, done = "failed_flood_last_year")

        t.raids.add(key = "i9", id = 9, year = 5, month = Month.february, enemy = EnemyType.nubian, size = 5,
            months = 18, point = 9, warships = 2, recurring = true)
        t.raids.add(key = "i13", id = 13, year = 15, month = Month.january, enemy = EnemyType.nubian, size = 16,
            months = 16, point = 9, target = EventAttack.troops, warships = 3, fires = 701)
        t.raids.add(key = "i18", id = 18, year = 19, month = Month.may, enemy = EnemyType.nubian, size = 4,
            months = 16, point = 9, target = EventAttack.best_buildings, warships = 2)
    }
}
