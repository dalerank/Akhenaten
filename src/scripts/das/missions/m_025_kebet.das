module m_025_kebet

require mission_base

// Mission 25 — Kebet (Coptos), "Reunification". Rank 9 (Vizier).
//
// - The refused henna request (or its smaller repeat, not delivered in time) brings Egyptian raids
//   (on_request_cleared). No Nubian army is sent.
// - The only land point takes every land raid. Raid 28 has ships but no soldiers.
// - The original gives Men-nefer and Khmun no goods; standard goods are filled in so that their routes are playable.
// - Demand and route events of the original address a city by its route number, the city named there is often wrong:
//   the rows name the city of the route.
// - Tags: 1000 + i chained events and requests, 2000 + i calendar events, 7000 + i Pharaoh's army; i and the raid ids
//   are event indices of the original scenario.
[mission(id = 25)]
struct Kebet : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Kebet"
        m.map_file = "data/maps/m_025_kebet.map"
        m.briefing_speech = "Voice/Mission/225_mission.mp3"
        m.victory_speech = "Voice/Mission/225_victory.mp3"
        m.next_mission = 27

        m.player_rank = 9
        m.initial_funds.set(14018, 7009, 7009, 7009, 5256)
        m.rescue_loans.set(7000, 4700, 3500, 2300, 1800)
        m.debt_interest.set(10, 15, 20, 25, 30)
        m.reset_personal_savings = true

        m.goals.population = 7000
        m.goals.culture = 40
        m.goals.prosperity = 45
        m.goals.monuments = 14
        m.goals.kingdom = 85
        m.goals.housing_level = 13
        m.start_ratings.culture = 5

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
            BuildingType.mud_tower, BuildingType.tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.fishing_wharf, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm,
            BuildingType.figs_farm, BuildingType.henna_farm, BuildingType.clay_pit, BuildingType.reed_gatherer,
            BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.granite_quarry,
            BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.large_obelisk,
            BuildingType.small_obelisk, BuildingType.temple_osiris, BuildingType.shrine_osiris,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.temple_complex_seth,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school, BuildingType.library
        ])

        m.entry_point = int2(123, 130)
        m.exit_point = int2(30, 55)
        m.river_entry_point = int2(133, 118)
        m.river_exit_point = int2(46, 40)
        m.disembark_points.set([(88, 76), (79, 90), (94, 89)])
        m.fishing_points.set([(54, 47), (75, 66), (87, 90), (129, 111), (100, 97)])
        m.invasion_points_land.set([(15, 43)])
        m.invasion_points_sea.set([(71, 43)])
        m.predators.add(tile = int2(123, 115))
        m.predators.add(tile = int2(56, 60))
        m.predators.add(tile = int2(70, 52))
        m.prey.add(tile = int2(87, 8))

        self.old_city(m)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Kebet", kind = EmpireCity.ours, idx = 6, pos = int2(829, 900),
            produces = [Resource.figs, Resource.fish, Resource.clay, Resource.flax, Resource.gems, Resource.granite,
                Resource.copper])
        m.cities.add(name = "Waset", kind = EmpireCity.pharaoh_trading, idx = 13, pos = int2(811, 968), route = 1,
            cost_to_open = 300, is_open = true,
            sells = [(Resource.clay, 1500), (Resource.pottery, 1500), (Resource.stone, 1500),
                (Resource.limestone, 1500), (Resource.granite, 2500), (Resource.copper, 1500)],
            buys = [(Resource.figs, 1500)])
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(624, 1121),
            route = 4, cost_to_open = 700, sells = [(Resource.barley, 1500), (Resource.timber, 2500)],
            buys = [(Resource.fish, 2500)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(766, 1345), route = 6,
            cost_to_open = 520, by_sea = true, sells = [(Resource.barley, 4000), (Resource.beer, 2500)],
            buys = [(Resource.timber, 2500), (Resource.granite, 1500), (Resource.copper, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 1, pos = int2(891, 68), route = 2,
            cost_to_open = 1250)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 7, pos = int2(732, 1491), route = 3,
            by_sea = true)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 10, pos = int2(545, 487), route = 5,
            cost_to_open = 650, by_sea = true, sells = [(Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian, idx = 2, pos = int2(349, 1037), route = 7,
            cost_to_open = 1000)
        m.cities.add(name = "Khmun", kind = EmpireCity.foreign, idx = 9, pos = int2(577, 758), route = 8,
            cost_to_open = 100, by_sea = true, sells = [(Resource.linen, 2500), (Resource.stone, 2500)],
            buys = [(Resource.pottery, 2500), (Resource.timber, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian, idx = 12, pos = int2(687, 871), route = 9,
            by_sea = true)
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian, idx = 3, pos = int2(795, 1191))
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.foreign, idx = 4, pos = int2(534, 626))
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 5, pos = int2(896, 233))

        m.routes.add(route = 1, points = [(844, 1002), (850, 921)])
        m.routes.add(route = 2, points = [
            (896, 89), (869, 116), (866, 126), (861, 148), (833, 292), (825, 304), (800, 318), (677, 357),
            (639, 358), (628, 368), (616, 389), (599, 399), (591, 399), (587, 422), (569, 440), (557, 478),
            (583, 526), (600, 609), (586, 626), (583, 648), (569, 670), (570, 710), (568, 727), (585, 738),
            (585, 755), (595, 792), (614, 814), (645, 823), (660, 844), (743, 917), (757, 915), (776, 933),
            (812, 908), (824, 922), (833, 936)
        ])
        m.routes.add(route = 3, by_sea = true, points = [(742, 1498), (908, 1313)])
        m.routes.add(route = 4, points = [(639, 1136), (684, 1037), (744, 989), (784, 965), (832, 924)])
        m.routes.add(route = 5, by_sea = true, points = [
            (570, 510), (587, 530), (595, 590), (598, 611), (582, 640), (585, 647), (574, 668), (574, 726),
            (586, 739), (588, 755), (598, 793), (618, 811), (641, 817), (688, 865), (742, 912), (757, 911),
            (776, 927), (809, 904), (825, 915), (834, 930)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (790, 1365), (811, 1340), (820, 1322), (848, 1304), (863, 1321), (878, 1302), (898, 1251), (907, 1228),
            (890, 1211), (893, 1204), (896, 1200), (893, 1195), (895, 1181), (881, 1160), (886, 1137), (878, 1115),
            (883, 1104), (878, 1096), (879, 1081), (876, 1063), (865, 1052), (865, 1037), (826, 993), (817, 963),
            (826, 947), (844, 933)
        ])
        m.routes.add(route = 7, points = [
            (372, 1058), (399, 1059), (474, 1046), (576, 1044), (627, 1029), (674, 995), (711, 975), (765, 957),
            (835, 933)
        ])
        m.routes.add(route = 8, by_sea = true, points = [
            (596, 785), (614, 808), (625, 819), (635, 825), (650, 835), (654, 845), (669, 859), (743, 919),
            (753, 916), (776, 937), (811, 910), (825, 927), (838, 938)
        ])
        m.routes.add(route = 9, by_sea = true, points = [
            (724, 889), (747, 911), (758, 909), (789, 930), (810, 914), (837, 934)
        ])

        m.ornaments.add(pos = int2(538, 420), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(414, 643), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(381, 1037), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(518, 489), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(595, 452), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(623, 564), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(506, 554), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(571, 594), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(526, 529), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(603, 547), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(815, 892), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(709, 910), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(842, 1087), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(769, 1197), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(784, 1328), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(866, 999), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(853, 985), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(494, 517), image = "pharaoh_general/empire_bits_00123")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_coptos"
        t.image_packs.set([
            Pack.enemy_nubian, Pack.enemy_egyptian, Pack.obelisk_extra, Pack.obelisk_x3_a, Pack.obelisk_x3_b,
            Pack.obelisk_x3_c, Pack.obelisk_x3_d, Pack.obelisk_x5_a, Pack.obelisk_x5_b, Pack.obelisk_x5_c,
            Pack.obelisk_x5_d, Pack.obelisk_x5_e, Pack.obelisk_x5_f
        ])
        t.empire_map = 24
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        t.scenario_events.add(tag = 7029, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 60, months = 9, point = 2,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7030, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 60, point = 4)

        t.chained_group("flood_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.demand_decrease, resource = Resource.barley, amount = 88,
            months = 9, city = "Buhen", ok = 1002)
        t.chained.add(tag = 1002, event = EventType.price_increase, resource = Resource.barley, amount = 26,
            months = 9)
        t.chained.add(tag = 1004, event = EventType.demand_decrease, resource = Resource.beer, amount = 82,
            months = 9, city = "Buhen", ok = 1005)
        t.chained.add(tag = 1005, event = EventType.price_increase, resource = Resource.beer, amount = 74,
            months = 9)
        t.chained.add(tag = 1031, event = EventType.demand_increase, resource = Resource.barley, amount = 9,
            months = 2, city = "Buhen", ok = 1032)
        t.chained.add(tag = 1032, event = EventType.price_decrease, resource = Resource.barley, amount = 20,
            months = 2)
        t.chained.add(tag = 1034, event = EventType.price_decrease, resource = Resource.beer, amount = 71,
            months = 2)

        t.chained_group("food_leaves_wired")
        t.chained.add(tag = 1008, event = EventType.demand_increase, resource = Resource.barley, amount = 24,
            months = 2, city = "Kharga Oasis")
        t.chained.add(tag = 1011, event = EventType.reputation_decrease, amount = 18, months = 2)
        t.chained.add(tag = 1013, event = EventType.demand_increase, resource = Resource.figs, amount = 9,
            months = 2, city = "Waset")
        t.chained.add(tag = 1014, event = EventType.reputation_decrease, amount = 5, months = 2)
        t.chained.add(tag = 1009, event = EventType.request, resource = Resource.fish, amount = 11, months = 6,
            subtype = EventSubtype.famine, city = "Henen-nesw", sender = EventSender.city, ok = 1008,
            refused = 1011, late = 1010)
        t.chained.add(tag = 1010, event = EventType.request, resource = Resource.figs, amount = 12, months = 6,
            subtype = EventSubtype.famine, city = "Dunqul Oasis", sender = EventSender.city, ok = 1008,
            refused = 1011, late = 1011)

        t.chained_group("henna_leaves_wired")
        t.chained.add(tag = 1018, event = EventType.message, amount = 8, months = 2,
            subtype = EventSubtype.msg_battle_won, city = "Henen-nesw", ok = 1016)
        t.chained.add(tag = 1016, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Khmun", ok = 1021)
        t.chained.add(tag = 1021, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Khmun")
        t.chained.add(tag = 1017, event = EventType.request, resource = Resource.henna, amount = 25, months = 6,
            subtype = EventSubtype.distant_battle, city = "Henen-nesw", sender = EventSender.pharaoh, ok = 1018)

        t.chained_group("fish_i22_leaves_wired")
        t.chained.add(tag = 1023, event = EventType.city_status_change, amount = 9, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Men-nefer")

        t.calendar.add(tag = 2000, event = EventType.failed_flood, year = 7, month = Month.april, amount = 60,
            ok = 1001, done = "event0_flood_done")
        t.calendar.add(tag = 2003, event = EventType.failed_flood, year = 9, month = Month.april, amount = 83,
            ok = 1004, done = "event3_flood_done")
        t.calendar.add(tag = 2006, event = EventType.demand_increase, year = 7, month = Month.december,
            resource = Resource.figs, amount = 9, city = "Waset", done = "event6_demand_done")
        t.calendar.add(tag = 2022, event = EventType.request, year = 9, month = Month.january,
            resource = Resource.fish, amount = 13, months = 9, subtype = EventSubtype.famine, city = "Dunqul Oasis",
            sender = EventSender.city, ok = 1023, refused = 1011, late = 1014, done = "event22_fish_done")
        t.calendar.add(tag = 2007, event = EventType.request, year = 9, month = Month.december,
            resource = Resource.figs, amount = 28, months = 9, subtype = EventSubtype.famine, city = "Kerma",
            sender = EventSender.city, ok = 1008, refused = 1011, late = 1009, done = "event7_figs_done")
        t.calendar.add(tag = 2012, event = EventType.request, year = 10, month = Month.march,
            resource = Resource.weapons, amount = 21, months = 9, city = "Dunqul Oasis",
            sender = EventSender.pharaoh, ok = 1013, refused = 1011, late = 1014, done = "event12_weapons_done")
        t.calendar.add(tag = 2015, event = EventType.request, year = 11, month = Month.march,
            resource = Resource.henna, amount = 56, months = 12, subtype = EventSubtype.distant_battle,
            city = "Kerma", sender = EventSender.pharaoh, ok = 1018, late = 1017, defeat = 1017,
            done = "event15_henna_done")
        t.calendar.add(tag = 2035, event = EventType.perfect_flood, year = 13, month = Month.april, amount = 9,
            ok = 1031, done = "event35_flood_done")
        t.calendar.add(tag = 2033, event = EventType.demand_increase, year = 13, month = Month.september,
            resource = Resource.beer, amount = 6, city = "Buhen", ok = 1034, done = "event33_demand_done")

        t.raids.add(key = "i24", id = 24, year = 2, month = Month.may, invader = EventInvader.egypt, size = 17,
            months = 6, point = 1, target = EventAttack.best_buildings)
        t.raids.add(key = "i25", id = 25, year = 5, month = Month.february, invader = EventInvader.egypt, size = 33,
            months = 6, point = 1, target = EventAttack.best_buildings)
        t.raids.add(key = "i26", id = 26, year = 7, month = Month.october, invader = EventInvader.egypt, size = 55,
            months = 6, point = 3)
        t.raids.add(key = "i27", id = 27, year = 10, month = Month.january, invader = EventInvader.egypt, size = 70,
            months = 6, point_range = int2(1, 3), next = "i28", next_delay = 0)
        t.raids.add(key = "i28", id = 28, invader = EventInvader.egypt, size = 0, point = 9,
            target = EventAttack.food, warships = 5)
        t.raids.add(key = "i19", id = 19, invader = EventInvader.egypt, size = 60, months = 6, point = 1,
            target = EventAttack.best_buildings, next = "i20", next_delay = 0, ok_reason = EventReason.no_cause)
        t.raids.add(key = "i20", id = 20, invader = EventInvader.egypt, size = 60, point = 8,
            target = EventAttack.best_buildings)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if ((tag == 2015 && outcome == RequestOutcome.refused) || (tag == 1017 && outcome != RequestOutcome.ok)) {
            self.schedule_raid("i19", 2)
        }
    }

    function old_city(var m : mission_config_t) {
        m.map_buildings.add(hint = "gate in the upper left wall", kind = BuildingType.decorative_gatehouse,
            tile = int2(65, 101), orientation = 0)
        m.map_buildings.add(hint = "bazaar by the figs farm", kind = BuildingType.bazaar, tile = int2(80, 100))
        m.map_buildings.add(hint = "recruiter by the architect post", kind = BuildingType.recruiter,
            tile = int2(92, 116))
        m.map_buildings.add(hint = "figs farm by the figs farm", kind = BuildingType.figs_farm,
            tile = int2(88, 103))
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 99), size = 2, population = 28, water_supply = 96, physician = 3, temple_osiris = 96,
            temple_ra = 91, house_happiness = 100)
        m.map_buildings.add(hint = "figs farm by the figs farm", kind = BuildingType.figs_farm,
            tile = int2(85, 103))
        m.map_buildings.add(hint = "figs farm by the figs farm", kind = BuildingType.figs_farm,
            tile = int2(82, 103))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(68, 117), population = 7, water_supply = 96, temple_osiris = 86, temple_ra = 63,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 101), population = 7, water_supply = 66, physician = 3, temple_osiris = 45,
            temple_ra = 23, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(78, 101), population = 7, water_supply = 66, physician = 3, temple_osiris = 45,
            temple_ra = 23, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 102), size = 2, population = 28, water_supply = 66, physician = 4, temple_osiris = 46,
            temple_ra = 23, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the architect post", kind = BuildingType.house_sturdy_hut,
            tile = int2(69, 117), population = 7, water_supply = 96, temple_osiris = 87, temple_ra = 63,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(68, 118), size = 2, population = 28, water_supply = 95, temple_osiris = 87, temple_ra = 63,
            house_happiness = 100)
        m.map_buildings.add(hint = "upper left wall, at the top end", kind = BuildingType.tower,
            tile = int2(65, 82))
        m.map_buildings.add(hint = "sturdy hut 2x2 by the figs farm", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 104), size = 2, population = 28, water_supply = 65, physician = 4, temple_osiris = 47,
            temple_ra = 22, house_happiness = 100)
        m.map_buildings.add(hint = "large statue by the temple ra", kind = BuildingType.large_statue,
            tile = int2(68, 95), orientation = 2, variation = 1)
        m.map_buildings.add(hint = "pottery workshop by the pottery workshop", kind = BuildingType.pottery_workshop,
            tile = int2(70, 88), progress = 24, stored = [(Resource.clay, 100)])
        m.map_buildings.add(hint = "pottery workshop by the pottery workshop", kind = BuildingType.pottery_workshop,
            tile = int2(72, 88), progress = 384, stored = [(Resource.clay, 100)])
        m.map_buildings.add(hint = "sturdy hut 2x2 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 106), size = 2, population = 28, water_supply = 65, physician = 4, temple_osiris = 47,
            temple_ra = 21, house_happiness = 100)
        m.map_buildings.add(hint = "temple ra by the temple osiris", kind = BuildingType.temple_ra,
            tile = int2(70, 99))
        m.map_buildings.add(hint = "large statue by the pottery workshop", kind = BuildingType.large_statue,
            tile = int2(68, 91), orientation = 0, variation = 1)
        m.map_buildings.add(hint = "small statue by the temple ra", kind = BuildingType.small_statue,
            tile = int2(68, 94), orientation = 3, variation = 1)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 108), population = 7, water_supply = 64, physician = 4, temple_osiris = 47,
            temple_ra = 21, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(78, 108), population = 7, water_supply = 64, physician = 4, temple_osiris = 47,
            temple_ra = 21, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 109), size = 2, population = 28, water_supply = 64, physician = 4, temple_osiris = 48,
            temple_ra = 21, house_happiness = 100)
        m.map_buildings.add(hint = "small statue by the temple ra", kind = BuildingType.small_statue,
            tile = int2(70, 94), orientation = 1, variation = 1)
        m.map_buildings.add(hint = "lower left wall, at the right end", kind = BuildingType.tower,
            tile = int2(106, 123))
        m.map_buildings.add(hint = "water supply by the conservatory", kind = BuildingType.water_supply,
            tile = int2(79, 121))
        m.map_buildings.add(hint = "sturdy hut 2x2 by the police station", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 111), size = 2, population = 28, water_supply = 63, temple_osiris = 48, temple_ra = 20,
            house_happiness = 100)
        m.map_buildings.add(hint = "upper left wall, below the gate", kind = BuildingType.tower,
            tile = int2(65, 114))
        m.map_buildings.add(hint = "lower left wall, 1st from the left", kind = BuildingType.tower,
            tile = int2(68, 124))
        m.map_buildings.add(hint = "lower left wall, 2nd from the left", kind = BuildingType.tower,
            tile = int2(81, 124))
        m.map_buildings.add(hint = "sturdy hut 2x2 by the conservatory", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 113), size = 2, population = 28, water_supply = 70, temple_osiris = 89, temple_ra = 19,
            house_happiness = 100)
        m.map_buildings.add(hint = "upper left wall, above the gate", kind = BuildingType.tower,
            tile = int2(65, 97))
        m.map_buildings.add(hint = "lower left wall, 3rd from the left", kind = BuildingType.tower,
            tile = int2(98, 124))
        m.map_buildings.add(hint = "well by the recruiter", kind = BuildingType.well, tile = int2(93, 122))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the conservatory", kind = BuildingType.house_sturdy_hut,
            tile = int2(77, 115), population = 7, water_supply = 70, temple_osiris = 89, temple_ra = 15,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the conservatory", kind = BuildingType.house_sturdy_hut,
            tile = int2(78, 115), population = 7, water_supply = 70, temple_osiris = 89, temple_ra = 15,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple ra", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 99), population = 7, water_supply = 76, temple_osiris = 95, temple_ra = 92,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the temple ra", kind = BuildingType.house_sturdy_hut,
            tile = int2(75, 99), size = 2, population = 28, water_supply = 96, physician = 1, temple_osiris = 95,
            temple_ra = 92, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple ra", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 100), population = 7, water_supply = 76, temple_osiris = 95, temple_ra = 92,
            house_happiness = 100)
        m.map_buildings.add(hint = "flax farm by the figs farm", kind = BuildingType.flax_farm,
            tile = int2(87, 107))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 101), population = 7, water_supply = 40, temple_osiris = 85, temple_ra = 1,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(75, 101), population = 7, water_supply = 40, temple_osiris = 85, temple_ra = 1,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 102), size = 2, population = 28, water_supply = 40, temple_osiris = 85, temple_ra = 1,
            house_happiness = 100)
        m.map_buildings.add(hint = "temple osiris by the temple ra", kind = BuildingType.temple_osiris,
            tile = int2(70, 102))
        m.map_buildings.add(hint = "figs farm by the flax farm", kind = BuildingType.figs_farm,
            tile = int2(84, 107))
        m.map_buildings.add(hint = "storage yard by the fort archers", kind = BuildingType.storage_yard,
            tile = int2(68, 85), orientation = 0, stored = [(Resource.clay, 500), (Resource.pottery, 100)])
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 104), population = 7, water_supply = 41, temple_osiris = 84, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(75, 104), population = 7, water_supply = 41, temple_osiris = 84, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 105), size = 2, population = 28, water_supply = 41, temple_osiris = 80,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 107), size = 2, population = 28, water_supply = 42, temple_osiris = 80,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 109), population = 7, water_supply = 72, temple_osiris = 79, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(75, 109), population = 7, water_supply = 72, temple_osiris = 79, house_happiness = 100)
        m.map_buildings.add(hint = "rough cottage 2x2 by the water supply", kind = BuildingType.house_rough_cottage,
            tile = int2(74, 110), size = 2, population = 52, stored = [(Resource.figs, 5)], water_supply = 80,
            temple_osiris = 79, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 112), size = 2, population = 28, water_supply = 81, temple_osiris = 78,
            house_happiness = 100)
        m.map_buildings.add(hint = "fort archers by the well", kind = BuildingType.fort_archers,
            tile = int2(98, 120), soldiers = 6)
        m.map_buildings.add(hint = "fort archers by the police station", kind = BuildingType.fort_archers,
            tile = int2(68, 82))
        m.map_buildings.add(hint = "firehouse by the police station", kind = BuildingType.firehouse,
            tile = int2(80, 108))
        m.map_buildings.add(hint = "firehouse by the shrine seth", kind = BuildingType.firehouse,
            tile = int2(94, 114))
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(68, 115))
        m.map_buildings.add(hint = "work camp by the shrine seth", kind = BuildingType.work_camp,
            tile = int2(96, 113))
        m.map_buildings.add(hint = "water supply by the bazaar", kind = BuildingType.water_supply,
            tile = int2(78, 96))
        m.map_buildings.add(hint = "water supply by the juggler school", kind = BuildingType.water_supply,
            tile = int2(71, 112))
        m.map_buildings.add(hint = "pottery workshop by the pottery workshop", kind = BuildingType.pottery_workshop,
            tile = int2(74, 88), progress = 312, stored = [(Resource.clay, 100)])
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(69, 115))
        m.map_buildings.add(hint = "architect post by the recruiter", kind = BuildingType.architect_post,
            tile = int2(92, 115))
        m.map_buildings.add(hint = "police station by the firehouse", kind = BuildingType.police_station,
            tile = int2(80, 110))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the conservatory", kind = BuildingType.house_sturdy_hut,
            tile = int2(75, 114), population = 7, water_supply = 80, temple_osiris = 89, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the conservatory", kind = BuildingType.house_sturdy_hut,
            tile = int2(76, 114), population = 7, water_supply = 71, temple_osiris = 89, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the conservatory", kind = BuildingType.house_sturdy_hut,
            tile = int2(75, 115), population = 7, water_supply = 80, temple_osiris = 89, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the conservatory", kind = BuildingType.house_sturdy_hut,
            tile = int2(76, 115), population = 7, water_supply = 71, temple_osiris = 89, house_happiness = 100)
        m.map_buildings.add(hint = "small statue by the bazaar", kind = BuildingType.small_statue,
            tile = int2(76, 101), orientation = 0, variation = 1)
        m.map_buildings.add(hint = "small statue by the conservatory", kind = BuildingType.small_statue,
            tile = int2(76, 113), orientation = 2, variation = 1)
        m.map_buildings.add(hint = "small statue by the firehouse", kind = BuildingType.small_statue,
            tile = int2(76, 106), orientation = 0, variation = 0)
        m.map_buildings.add(hint = "small statue by the firehouse", kind = BuildingType.small_statue,
            tile = int2(76, 107), orientation = 2, variation = 0)
        m.map_buildings.add(hint = "dock by the architect post", kind = BuildingType.dock, tile = int2(75, 80),
            orientation = 1)
        m.map_buildings.add(hint = "crude hut 1x1 by the pottery workshop", kind = BuildingType.house_crude_hut,
            tile = int2(68, 88), population = 5, water_supply = 95, temple_osiris = 91, temple_ra = 87,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the pottery workshop", kind = BuildingType.house_crude_hut,
            tile = int2(69, 88), population = 5, water_supply = 95, temple_osiris = 91, temple_ra = 87,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the pottery workshop", kind = BuildingType.house_crude_hut,
            tile = int2(68, 89), population = 5, water_supply = 95, temple_osiris = 91, temple_ra = 87,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the pottery workshop", kind = BuildingType.house_crude_hut,
            tile = int2(69, 89), population = 5, water_supply = 95, temple_osiris = 91, temple_ra = 87,
            house_happiness = 100)
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(69, 81))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(70, 81))
        m.map_buildings.add(hint = "police station by the fort archers", kind = BuildingType.police_station,
            tile = int2(68, 81))
        m.map_buildings.add(hint = "crude hut 2x2 by the well", kind = BuildingType.house_crude_hut,
            tile = int2(93, 120), size = 2, population = 20, water_supply = 78, temple_osiris = 70,
            house_happiness = 100)
        m.map_buildings.add(hint = "temple osiris by the recruiter", kind = BuildingType.temple_osiris,
            tile = int2(86, 116))
        m.map_buildings.add(hint = "shrine seth by the firehouse", kind = BuildingType.shrine_seth,
            tile = int2(95, 114))
        m.map_buildings.add(hint = "juggler school by the architect post", kind = BuildingType.juggler_school,
            tile = int2(70, 114))
        m.map_buildings.add(hint = "conservatory by the water supply", kind = BuildingType.conservatory,
            tile = int2(76, 117))
        m.map_buildings.add(hint = "roadblock by the firehouse", kind = BuildingType.roadblock,
            tile = int2(80, 107))
        m.map_buildings.add(hint = "roadblock by the firehouse", kind = BuildingType.roadblock,
            tile = int2(93, 114))
        m.map_buildings.add(hint = "weaver workshop by the work camp", kind = BuildingType.weaver_workshop,
            tile = int2(98, 113), stored = [(Resource.flax, 56)])
        m.map_buildings.add(hint = "weaver workshop by the weaver workshop", kind = BuildingType.weaver_workshop,
            tile = int2(103, 116), stored = [(Resource.flax, 36)])
        m.map_buildings.add(hint = "crude hut 1x1 by the firehouse", kind = BuildingType.house_crude_hut,
            tile = int2(68, 120), population = 5, water_supply = 95, temple_osiris = 84, temple_ra = 62,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the architect post", kind = BuildingType.house_crude_hut,
            tile = int2(69, 120), population = 5, water_supply = 95, temple_osiris = 84, temple_ra = 62,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(68, 121), size = 2, population = 28, water_supply = 94, temple_osiris = 84, temple_ra = 62,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 2x2 by the architect post", kind = BuildingType.house_crude_hut,
            tile = int2(70, 121), size = 2, population = 20, water_supply = 93, temple_osiris = 83, temple_ra = 41,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the water supply", kind = BuildingType.house_crude_hut,
            tile = int2(72, 121), population = 5, water_supply = 92, temple_osiris = 82, temple_ra = 41,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the water supply", kind = BuildingType.house_crude_hut,
            tile = int2(73, 121), population = 5, water_supply = 92, temple_osiris = 82, temple_ra = 41,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(74, 121), size = 2, population = 28, water_supply = 92, temple_osiris = 81, temple_ra = 40,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(76, 121), size = 2, population = 28, water_supply = 91, temple_osiris = 81, temple_ra = 40,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(78, 121), population = 7, water_supply = 91, temple_osiris = 80, temple_ra = 16,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the water supply", kind = BuildingType.house_crude_hut,
            tile = int2(72, 122), population = 5, water_supply = 92, temple_osiris = 82, temple_ra = 41,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the water supply", kind = BuildingType.house_crude_hut,
            tile = int2(73, 122), population = 5, water_supply = 92, temple_osiris = 82, temple_ra = 41,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(78, 122), population = 7, water_supply = 91, temple_osiris = 80, house_happiness = 100)
    }
}
