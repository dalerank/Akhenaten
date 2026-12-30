module m_036_rowarty

require mission_base

// Mission 36 — Rowarty (Avaris), "The Sea People". Rank 10 (Pharaoh).
//
// - The numbered rows are the event table of the original, run by the event manager; a tag is also the row number that
//   ok, refused, late and defeat use. Its invasions do nothing, except Pharaoh's army (58 to 61): the raids are the
//   t.raid rows, their id is the row number of the event.
// - Points 1 to 8 are land points, 9 to 16 sea points.
// - The briefing speaks of two mausoleums; the monuments of the original scenario are kept.
[mission(id = 36)]
struct Rowarty : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Rowarty"
        m.map_file = "data/maps/m_036_rowarty.map"
        m.briefing_speech = "Voice/Mission/236_mission.mp3"
        m.victory_speech = "Voice/Mission/236_victory.mp3"
        m.next_mission = -1

        m.player_rank = 10
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(10000, 6700, 5000, 3400, 2700)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 7000
        m.goals.culture = 65
        m.goals.prosperity = 50
        m.goals.monuments = 29
        m.goals.kingdom = 80
        m.goals.housing_level = 10
        m.goals.milestone25_year = 10
        m.goals.milestone50_year = 20
        m.goals.milestone75_year = 30

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.irrigation_ditch, BuildingType.village_palace,
            BuildingType.town_palace, BuildingType.city_palace, BuildingType.hunting_lodge, BuildingType.work_camp,
            BuildingType.wood_cutters, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.bricklayers_guild, BuildingType.small_statue, BuildingType.medium_statue,
            BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.jewels_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.chariots_workshop, BuildingType.military_academy, BuildingType.fort_infantry,
            BuildingType.fort_archers, BuildingType.fort_charioteers, BuildingType.mud_wall,
            BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.fishing_wharf, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm,
            BuildingType.henna_farm, BuildingType.lettuce_farm, BuildingType.clay_pit, BuildingType.reed_gatherer,
            BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.sandstone_quarry,
            BuildingType.gold_mine, BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.mausoleum,
            BuildingType.medium_mudbrick_pyramid, BuildingType.small_mudbrick_pyramid, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_seth,
            BuildingType.shrine_seth, BuildingType.temple_complex_osiris, BuildingType.temple_complex_ptah,
            BuildingType.temple_complex_seth, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school, BuildingType.library,
            BuildingType.zoo
        ])
        m.burial_provisions.set([
            (Resource.pottery, 12), (Resource.beer, 12), (Resource.linen, 8), (Resource.luxury_goods, 4)
        ])

        m.entry_point = int2(199, 137)
        m.exit_point = int2(199, 87)
        m.river_entry_point = int2(191, 144)
        m.disembark_points.set([(179, 117), (151, 73), (164, 123)])
        m.invasion_points_land.set([
            (121, 112), (180, 82), (158, 71), (132, 50), (117, 30), (99, 6), (56, 117), (151, 153)
        ])
        m.invasion_points_sea.set([
            (215, 3), (155, 33), (177, 44), (204, 65), (218, 85), (209, 109), (166, 6), (40, 183)
        ])
        m.predators.add(tile = int2(157, 66))
        m.predators.add(tile = int2(96, 54))
        m.predators.add(tile = int2(119, 175))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Rowarty", kind = EmpireCity.ours, idx = 14, pos = int2(612, 389),
            produces = [Resource.grain, Resource.meat, Resource.lettuce, Resource.clay, Resource.barley,
                Resource.flax, Resource.timber, Resource.reeds],
            buys = [(Resource.gems, NO_LIMIT), (Resource.copper, NO_LIMIT), (Resource.sandstone, NO_LIMIT)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 1,
            cost_to_open = 1100, by_sea = true,
            sells = [(Resource.grain, 1500), (Resource.straw, 1500), (Resource.flax, 1500), (Resource.linen, 1500),
                (Resource.gems, 1500), (Resource.granite, 1500), (Resource.sandstone, 2500)],
            buys = [(Resource.clay, 1500), (Resource.pottery, 1500), (Resource.reeds, 1500),
                (Resource.papyrus, 1500)])
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian, idx = 1, pos = int2(372, 654))
        m.cities.add(name = "Byblos", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(891, 68), route = 3,
            cost_to_open = 550, by_sea = true,
            sells = [(Resource.luxury_goods, 1500), (Resource.timber, 2500), (Resource.copper, 4000)],
            buys = [(Resource.gems, 1500), (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian, idx = 3, pos = int2(349, 1037))
        m.cities.add(name = "Farafra Oasis", kind = EmpireCity.egyptian, idx = 4, pos = int2(327, 831))
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 5, pos = int2(846, 280))
        m.cities.add(name = "Heh", kind = EmpireCity.foreign, idx = 6, pos = int2(698, 1414))
        m.cities.add(name = "Iken", kind = EmpireCity.foreign, idx = 7, pos = int2(735, 1380))
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(568, 557), route = 8,
            cost_to_open = 175,
            sells = [(Resource.meat, 1500), (Resource.pottery, 2500), (Resource.linen, 1500),
                (Resource.papyrus, 2500), (Resource.limestone, 4000)], buys = [(Resource.beer, 1500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 9, pos = int2(732, 1491), route = 4,
            cost_to_open = 1600, by_sea = true)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 10, pos = int2(545, 487))
        m.cities.add(name = "Mycenae", kind = EmpireCity.foreign, idx = 11, pos = int2(15, 11), route = 5,
            cost_to_open = 1100, by_sea = true)
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign, idx = 13, pos = int2(962, 10), route = 2,
            cost_to_open = 600)
        m.cities.add(name = "Tyre", kind = EmpireCity.egyptian, idx = 15, pos = int2(877, 121))

        m.routes.add(route = 1, by_sea = true, points = [
            (888, 1175), (882, 1152), (889, 1140), (877, 1114), (884, 1101), (875, 1090), (879, 1081), (864, 1050),
            (864, 1036), (850, 1019), (834, 1015), (814, 986), (829, 944), (816, 908), (775, 936), (760, 923),
            (720, 897), (676, 864), (630, 824), (597, 795), (595, 777), (584, 756), (584, 737), (568, 723),
            (569, 710), (571, 670), (583, 647), (584, 625), (602, 611), (585, 529), (563, 501), (575, 469),
            (573, 464), (589, 458), (597, 443), (638, 426)
        ])
        m.routes.add(route = 2, points = [
            (974, 30), (972, 67), (953, 95), (927, 131), (914, 172), (901, 208), (896, 258), (888, 317), (880, 330),
            (853, 343), (796, 375), (639, 421)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (901, 90), (872, 105), (865, 151), (861, 190), (851, 239), (848, 283), (839, 297), (816, 317),
            (775, 339), (740, 341), (696, 362), (637, 359), (631, 371), (633, 415)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (734, 1502), (731, 1486), (694, 1466), (716, 1459), (721, 1448), (780, 1397), (788, 1379), (798, 1369),
            (800, 1347), (844, 1303), (861, 1319), (879, 1303), (901, 1251), (905, 1227), (898, 1216), (889, 1210),
            (895, 1199), (888, 1155), (895, 1139), (884, 1116), (888, 1101), (871, 1051), (867, 1033), (849, 1012),
            (837, 1010), (821, 988), (833, 948), (817, 904), (775, 928), (603, 794), (601, 774), (590, 756),
            (591, 736), (575, 724), (574, 672), (591, 649), (590, 629), (611, 611), (587, 526), (568, 498),
            (583, 465), (630, 421)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (42, 23), (55, 71), (61, 95), (64, 119), (54, 142), (57, 161), (72, 181), (99, 193), (70, 344),
            (82, 374), (129, 401), (170, 404), (213, 423), (265, 430), (327, 438), (360, 451), (405, 412),
            (443, 378), (516, 344), (570, 345), (604, 333), (630, 350), (630, 414)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (406, 237), (478, 255), (524, 275), (575, 300), (629, 337), (637, 375), (635, 416)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (765, 124), (711, 187), (661, 281), (639, 343), (632, 412)
        ])
        m.routes.add(route = 8, points = [(594, 570), (609, 530), (616, 492), (625, 453), (633, 418)])

        m.ornaments.add(pos = int2(535, 437), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(483, 514), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(563, 588), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(617, 725), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(636, 725), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(603, 428), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(608, 516), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(622, 750), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(632, 775), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(661, 818), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(577, 503), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(516, 527), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(872, 1006), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(864, 839), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(666, 1418), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(879, 1021), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(875, 903), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(711, 1380), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(859, 903), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(922, 65), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(915, 1221), image = "pharaoh_general/empire_bits_00125")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_avarist"
        t.image_packs.set([Pack.enemy_seapeople, Pack.enemy_egyptian])
        t.start_year = -1279
        t.climate = Climate.central
        t.monuments.set([
            GoalMonument.mausoleum_b, GoalMonument.medium_mudbrick_pyramid, GoalMonument.small_mudbrick_pyramid
        ])
        t.empire_map = 35
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.seapeople

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_59(t)
        self.events_60_to_61(t)

        t.raid(0, EventInvader.enemy, 20, year = 3, month = Month.february, months = 6, point_range = int2(9, 13),
            target = EventAttack.food, warships = 2)
        t.raid(1, EventInvader.enemy, 35, year = 5, month = Month.september, months = 6, point_range = int2(9, 15),
            warships = 6)
        t.raid(5, EventInvader.enemy, 44, year = 7, month = Month.february, months = 6, point_range = int2(9, 13),
            target = EventAttack.food, warships = 8)
        t.raid(8, EventInvader.enemy, 38, year = 2, month = Month.september, months = 5, point_range = int2(9, 13),
            target = EventAttack.vaults, warships = 5)
        t.raid(11, EventInvader.enemy, 56, year = 45, month = Month.november, recurring = true, months = 6,
            point_range = int2(9, 13), warships = 6)
        t.raid(56, EventInvader.enemy, 72, months = 6, point_range = int2(9, 16), warships = 12)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 54 && outcome != RequestOutcome.ok) {
            self.schedule_raid("i56", 9)
        }
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.invasion(0, EventInvader.enemy, 20, year = 3, month = Month.february, months = 6, point = 11,
            point_range = int2(9, 13), target = EventAttack.food, warships = 2)
        t.invasion(1, EventInvader.enemy, 35, tag = 1, year = 5, month = Month.september, months = 6, point = 11,
            point_range = int2(9, 15), warships = 6)
        t.request(2, Resource.grain, 10, tag = 2, year = 6, month = Month.october, months = 6, city = "Qadesh",
            ok = 3, refused = 4, late = 4)
        t.reputation(3, 3, tag = 3)
        t.reputation(4, -1, tag = 4)
        t.invasion(5, EventInvader.enemy, 44, tag = 5, year = 7, month = Month.february, months = 6, point = 10,
            point_range = int2(9, 13), target = EventAttack.food, warships = 8)
        t.request(6, Resource.troops, 42, tag = 6, year = 8, month = Month.april, months = 9,
            subtype = EventSubtype.distant_battle, city = "Qadesh", ok = 7, refused = 18, late = 18, defeat = 18)
        t.city_status(7, EventSubtype.foreign_city_conquered, tag = 7, delay = 1, city = "Qadesh", ok = 9,
            ok_reason = EventReason.direct_result)
        t.invasion(8, EventInvader.enemy, 38, tag = 8, year = 2, month = Month.september, months = 5, point = 9,
            point_range = int2(9, 13), target = EventAttack.vaults, warships = 5, ok = 6)
        t.request(9, Resource.deben, 656, tag = 9, delay_range = int2(6, 18), months = 2,
            subtype = EventSubtype.festival, city = "Qadesh", ok = 10, refused = 20, late = 20)
        t.city_status(10, EventSubtype.new_trade_route, tag = 10, cities = ["Bahariya Oasis", "Abu", "Qadesh"],
            ok = 21)
        t.invasion(11, EventInvader.enemy, 56, tag = 11, year = 45, month = Month.november, recurring = true,
            months = 6, point = 12, point_range = int2(9, 13), warships = 6)
        t.request(12, Resource.troops, 93, tag = 12, year = 10, month = Month.december, months = 12,
            subtype = EventSubtype.distant_battle, city = "Kerma", ok = 13, refused = 16, late = 16, defeat = 16)
        t.city_status(13, EventSubtype.foreign_city_conquered, tag = 13, delay = 1, city = "Kerma", ok = 14)
        t.request(14, Resource.troops, 48, tag = 14, delay_range = int2(18, 24), months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Kerma", ok = 15, refused = 16, late = 16, defeat = 16)
        t.city_status(15, EventSubtype.new_trade_route, tag = 15, delay = 1, city = "Kerma", ok = 25)
        t.reputation(16, -5, tag = 16, delay = 1, ok = 17)
        t.request(17, Resource.troops, 84, tag = 17, delay_range = int2(18, 24), months = 12,
            subtype = EventSubtype.distant_battle, city = "Kerma", ok = 13, refused = 16, late = 16, defeat = 16)
        t.reputation(18, -2, tag = 18, delay = 1, ok = 19)
        t.request(19, Resource.troops, 86, tag = 19, delay_range = int2(18, 30), months = 3,
            subtype = EventSubtype.distant_battle, city = "Qadesh", ok = 7, refused = 18, late = 18, defeat = 18)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.reputation(20, -3, tag = 20, delay = 1, ok = 9)
        t.request(21, Resource.troops, 96, tag = 21, delay_range = int2(36, 60), months = 6,
            subtype = EventSubtype.city_asks_for_troops, city = "Qadesh", ok = 22, refused = 23, late = 23, defeat = 24)
        t.demand_rises(22, Resource.granite, tag = 22, delay = 1, city = "Qadesh")
        t.event(23, EventType.land_trade_problem, tag = 23, delay_range = int2(2, 6))
        t.city_status(24, EventSubtype.lost_trade_route, tag = 24, delay_range = int2(1, 4), city = "Qadesh", ok = 9)
        t.request(25, Resource.troops, 58, tag = 25, delay_range = int2(24, 48), months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Kerma", ok = 26, refused = 27, late = 27, defeat = 28)
        t.price(26, Resource.luxury_goods, -28, tag = 26, delay_range = int2(2, 5))
        t.event(27, EventType.sea_trade_problem, tag = 27, delay_range = int2(1, 6))
        t.city_status(28, EventSubtype.lost_trade_route, tag = 28, delay = 1, city = "Kerma", ok = 14)
        t.request(29, Resource.grain, 6, tag = 29, year_range = int2(13, 39), month = Month.june, recurring = true,
            months = 6, city = "Mycenae", ok = 30, refused = 31, late = 31)
        t.reputation(30, 4, tag = 30, delay = 1)
        t.reputation(31, -3, tag = 31, delay = 1)
        t.request(32, Resource.deben, 19, tag = 32, year = 34, month = Month.august, months = 6, city = "Mycenae",
            ok = 33, refused = 34, late = 35)
        t.city_status(33, EventSubtype.new_trade_route, tag = 33, delay_range = int2(1, 3), city = "Mycenae", ok = 36)
        t.reputation(34, -2, tag = 34, delay = 1, ok = 35)
        t.request(35, Resource.deben, 8, tag = 35, delay_range = int2(9, 18), months = 6, city = "Mycenae", ok = 33,
            refused = 34, late = 34)
        t.price(36, Resource.luxury_goods, -28, tag = 36, delay_range = int2(12, 24))
        t.request(37, Resource.weapons, 6, tag = 37, year_range = int2(16, 48), month = Month.may, recurring = true,
            months = 9, cities = ["Abu", "Qadesh", "Byblos"], ok = 30, refused = 31, late = 31)
        t.request(38, Resource.timber, 6, tag = 38, year_range = int2(19, 42), month = Month.march, recurring = true,
            months = 3, city = "Abu", ok = 39, refused = 4, late = 3)
        t.gift(39, Resource.sandstone, 7, tag = 39, delay = 1, city = "Abu")
    }

    function events_40_to_59(var t : mission_timeline_t) {
        t.request(40, Resource.grain, 6, tag = 40, year_range = int2(16, 48), month = Month.october, recurring = true,
            months = 6, city = "Itjtawy", ok = 41, refused = 4, late = 3)
        t.gift(41, Resource.limestone, 10, tag = 41, delay = 1, city = "Itjtawy")
        t.request(42, Resource.troops, 80, tag = 42, year = 22, month = Month.february, months = 6,
            subtype = EventSubtype.city_asks_for_troops, city = "Byblos", ok = 43, refused = 44, late = 44,
            defeat = 44)
        t.gift(43, Resource.granite, 7, tag = 43, delay = 1, city = "Byblos")
        t.event(44, EventType.sea_trade_problem, tag = 44, delay_range = int2(2, 4), ok = 45)
        t.request(45, Resource.troops, 57, tag = 45, delay_range = int2(3, 6), months = 6,
            subtype = EventSubtype.city_asks_for_troops, city = "Byblos", ok = 43, refused = 46, late = 46, defeat = 46)
        t.city_status(46, EventSubtype.lost_trade_route, tag = 46, delay = 2, city = "Byblos", ok = 47)
        t.request(47, Resource.troops, 42, tag = 47, delay = 1, months = 3,
            subtype = EventSubtype.city_asks_for_troops, city = "Byblos", ok = 48, refused = 49, late = 49,
            defeat = 49)
        t.city_status(48, EventSubtype.new_trade_route, tag = 48, delay_range = int2(2, 5), city = "Byblos", ok = 45)
        t.city_status(49, EventSubtype.city_fell_to_enemy, tag = 49, delay = 1, city = "Byblos", ok = 50)
        t.reputation(50, -18, tag = 50, delay = 1, ok = 51)
        t.request(51, Resource.troops, 51, tag = 51, delay_range = int2(24, 60), months = 6,
            subtype = EventSubtype.distant_battle, city = "Byblos", ok = 52, refused = 50, late = 50, defeat = 50)
        t.city_status(52, EventSubtype.foreign_city_conquered, tag = 52, delay = 1, city = "Byblos", ok = 53)
        t.request(53, Resource.troops, 56, tag = 53, delay_range = int2(36, 72), months = 6,
            subtype = EventSubtype.city_asks_for_troops, city = "Byblos", ok = 48, refused = 49, late = 49, defeat = 49)
        t.request(54, Resource.troops, 70, tag = 54, year_range = int2(32, 64), month = Month.may, recurring = true,
            months = 9, subtype = EventSubtype.city_asks_for_troops,
            cities = ["Abu", "Qadesh", "Byblos", "Kerma", "Mycenae", "", ""], ok = 55, refused = 56, late = 56,
            defeat = 56)
        t.reputation(55, 7, tag = 55, delay = 1, cities = ["Abu", "Qadesh", "Byblos", "Kerma", "Mycenae", "", ""],
            ok = 57)
        t.invasion(56, EventInvader.enemy, 72, tag = 56, delay = 9, months = 6, point = 10,
            point_range = int2(9, 16), warships = 12)
        t.gift(57, Resource.deben, 8, tag = 57, delay = 1,
            cities = ["Abu", "Qadesh", "Byblos", "Kerma", "Mycenae", "", ""])
        t.invasion(58, EventInvader.egypt, 30, tag = 58, by_favour = true, months = 6, point = 1,
            point_range = int2(1, 2), ok = 59, ok_reason = EventReason.specific)
        t.invasion(59, EventInvader.egypt, 30, tag = 59, point = 3, point_range = int2(3, 4), ok = 60,
            ok_reason = EventReason.specific)
    }

    function events_60_to_61(var t : mission_timeline_t) {
        t.invasion(60, EventInvader.enemy, 30, tag = 60, point = 5, point_range = int2(5, 6), ok = 61,
            ok_reason = EventReason.specific)
        t.invasion(61, EventInvader.egypt, 30, tag = 61, point = 7, point_range = int2(7, 8))
    }
}
