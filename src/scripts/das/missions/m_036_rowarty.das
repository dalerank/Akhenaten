module m_036_rowarty

require mission_base

// Mission 36 — Rowarty (Avaris), "The Sea People". Rank 10 (Pharaoh).
//
// - scenario_events is the event table of the original, run by the event manager; a tag is also the row number that ok,
//   refused, late and defeat use. Its invasions do nothing, except Pharaoh's army (58 to 61): the raids are in t.raids,
//   their id is the row number of the event.
// - Points 1 to 8 are land points, 9 to 16 sea points.
// - Henna request 6 comes as raid 8 attacks, or by the calendar when that raid never came.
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

        t.calendar.add(year = 8, month = Month.april, fires = 6, done = "henna6_fired")

        t.raids.add(key = "i0", id = 0, year = 3, month = Month.february, size = 20, months = 6,
            point_range = int2(9, 13), target = EventAttack.food, warships = 2)
        t.raids.add(key = "i1", id = 1, year = 5, month = Month.september, size = 35, months = 6,
            point_range = int2(9, 15), warships = 6)
        t.raids.add(key = "i5", id = 5, year = 7, month = Month.february, size = 44, months = 6,
            point_range = int2(9, 13), target = EventAttack.food, warships = 8)
        t.raids.add(key = "i8", id = 8, year = 2, month = Month.september, size = 38, months = 5,
            point_range = int2(9, 13), target = EventAttack.vaults, warships = 5)
        t.raids.add(key = "i11", id = 11, year = 45, month = Month.november, size = 56, months = 6,
            point_range = int2(9, 13), warships = 6, recurring = true)
        t.raids.add(key = "i56", id = 56, size = 72, months = 6, point_range = int2(9, 16), warships = 12)
    }

    function on_raid(id, seq : int) {
        if (id == 8 && !mission_flag("henna6_fired")) {
            set_mission_flag("henna6_fired", true)
            self.fire(6)
        }
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 54 && outcome != RequestOutcome.ok) {
            self.schedule_raid("i56", 9)
        }
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.scenario_events.add(event = EventType.invasion, year = 3, month = Month.february,
            invader = EventInvader.enemy, amount = 20, months = 6, point = 11, point_range = int2(9, 13),
            target = EventAttack.food, warships = 2, city = 4)
        t.scenario_events.add(tag = 1, event = EventType.invasion, year = 5, month = Month.september,
            invader = EventInvader.enemy, amount = 35, months = 6, point = 11, point_range = int2(9, 15),
            warships = 6, city = 6)
        t.scenario_events.add(tag = 2, event = EventType.request, year = 6, month = Month.october,
            resource = Resource.grain, amount = 10, months = 6, point = 2, city = 7, ok = 3, refused = 4, late = 4)
        t.scenario_events.add(tag = 3, event = EventType.reputation_increase,
            trigger = EventTriggerType.only_via_event, year = 0, month = Month.september, resource = Resource.grain,
            amount = 3, months = 6, point = 2, city = 7)
        t.scenario_events.add(tag = 4, event = EventType.reputation_decrease,
            trigger = EventTriggerType.only_via_event, year = 0, month = Month.september, resource = Resource.grain,
            amount = 1, months = 6, point = 2, city = 8)
        t.scenario_events.add(tag = 5, event = EventType.invasion, year = 7, month = Month.february,
            invader = EventInvader.enemy, amount = 44, months = 6, point = 10, point_range = int2(9, 13),
            target = EventAttack.food, warships = 8, city = 4)
        t.scenario_events.add(tag = 6, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 8, month = Month.april, resource = Resource.henna, amount = 42, months = 9, point = 2,
            subtype = EventSubtype.distant_battle, city = 5, ok = 7, refused = 18, late = 18, defeat = 18)
        t.scenario_events.add(tag = 7, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 103, months = 6, point = 2, subtype = EventSubtype.foreign_city_conquered, city = 4, ok = 9,
            ok_reason = EventReason.direct_result)
        t.scenario_events.add(tag = 8, event = EventType.invasion, year = 2, month = Month.september,
            invader = EventInvader.enemy, amount = 38, months = 5, point = 9, point_range = int2(9, 13),
            target = EventAttack.vaults, warships = 5, city = 6, ok = 6)
        t.scenario_events.add(tag = 9, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 12, month = Month.september, resource = Resource.oil, amount = 656, months = 2, point = 2,
            subtype = EventSubtype.festival, city = 5, ok = 10, refused = 20, late = 20)
        t.scenario_events.add(tag = 10, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 0, month = Month.september, resource = Resource.grain,
            amount = 106, months = 6, point_range = int2(0, 2), subtype = EventSubtype.new_trade_route, city = 5,
            ok = 21)
        t.scenario_events.add(tag = 11, event = EventType.invasion, trigger = EventTriggerType.recurring, year = 45,
            month = Month.november, invader = EventInvader.enemy, amount = 56, months = 6, point = 12,
            point_range = int2(9, 13), warships = 6, city = 8)
        t.scenario_events.add(tag = 12, event = EventType.request, year = 10, month = Month.december,
            resource = Resource.henna, amount = 93, months = 12, point = 4, subtype = EventSubtype.distant_battle,
            city = 8, ok = 13, refused = 16, late = 16, defeat = 16)
        t.scenario_events.add(tag = 13, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 112, months = 6, point = 4, subtype = EventSubtype.foreign_city_conquered, city = 5, ok = 14)
        t.scenario_events.add(tag = 14, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 22, month = Month.september, resource = Resource.troops, amount = 48, months = 12, point = 4,
            subtype = EventSubtype.city_asks_for_troops, city = 6, ok = 15, refused = 16, late = 16, defeat = 16)
        t.scenario_events.add(tag = 15, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 110, months = 6, point = 4, subtype = EventSubtype.new_trade_route, city = 4, ok = 25)
        t.scenario_events.add(tag = 16, event = EventType.reputation_decrease,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 5, months = 6, point = 4, city = 5, ok = 17)
        t.scenario_events.add(tag = 17, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 21, month = Month.september, resource = Resource.henna, amount = 84, months = 12, point = 4,
            subtype = EventSubtype.distant_battle, city = 7, ok = 13, refused = 16, late = 16, defeat = 16)
        t.scenario_events.add(tag = 18, event = EventType.reputation_decrease,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 2, months = 6, point = 4, city = 5, ok = 19)
        t.scenario_events.add(tag = 19, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 18, month = Month.september, resource = Resource.henna, amount = 86, months = 3, point = 2,
            subtype = EventSubtype.distant_battle, city = 7, ok = 7, refused = 18, late = 18, defeat = 18)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.scenario_events.add(tag = 20, event = EventType.reputation_decrease,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 3, months = 6, point = 2, city = 6, ok = 9)
        t.scenario_events.add(tag = 21, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 49, month = Month.september, resource = Resource.troops, amount = 96, months = 6, point = 2,
            subtype = EventSubtype.city_asks_for_troops, city = 4, ok = 22, refused = 23, late = 23, defeat = 24)
        t.scenario_events.add(tag = 22, event = EventType.demand_increase,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september,
            resource = Resource.granite, amount = 107, months = 6, point = 2, city = 8)
        t.scenario_events.add(tag = 23, event = EventType.land_trade_problem,
            trigger = EventTriggerType.only_via_event, year = 2, month = Month.september, resource = Resource.grain,
            amount = 102, months = 6, point = 2, city = 4)
        t.scenario_events.add(tag = 24, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 2, month = Month.september, resource = Resource.grain,
            amount = 97, months = 6, point = 2, subtype = EventSubtype.lost_trade_route, city = 8, ok = 9)
        t.scenario_events.add(tag = 25, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 25, month = Month.september, resource = Resource.troops, amount = 58, months = 12, point = 4,
            subtype = EventSubtype.city_asks_for_troops, city = 5, ok = 26, refused = 27, late = 27, defeat = 28)
        t.scenario_events.add(tag = 26, event = EventType.price_decrease, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.september, resource = Resource.luxury_goods, amount = 28, months = 6, point = 9,
            point_range = int2(9, 13), city = 8)
        t.scenario_events.add(tag = 27, event = EventType.sea_trade_problem,
            trigger = EventTriggerType.only_via_event, year = 4, month = Month.september, resource = Resource.grain,
            amount = 97, months = 6, point = 2, city = 4)
        t.scenario_events.add(tag = 28, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 98, months = 6, point = 4, subtype = EventSubtype.lost_trade_route, city = 7, ok = 14)
        t.scenario_events.add(tag = 29, event = EventType.request, trigger = EventTriggerType.recurring, year = 23,
            month = Month.june, resource = Resource.grain, amount = 6, months = 6, point = 5, city = 7, ok = 30,
            refused = 31, late = 31)
        t.scenario_events.add(tag = 30, event = EventType.reputation_increase,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 4, months = 6, point = 5, city = 5)
        t.scenario_events.add(tag = 31, event = EventType.reputation_decrease,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 3, months = 6, point = 5, city = 5)
        t.scenario_events.add(tag = 32, event = EventType.request, year = 34, month = Month.august,
            resource = Resource.oil, amount = 19, months = 6, point = 5, city = 4, ok = 33, refused = 34, late = 35)
        t.scenario_events.add(tag = 33, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 2, month = Month.september, resource = Resource.grain,
            amount = 96, months = 6, point = 5, subtype = EventSubtype.new_trade_route, city = 8, ok = 36)
        t.scenario_events.add(tag = 34, event = EventType.reputation_decrease,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.september, resource = Resource.grain,
            amount = 2, months = 6, point = 5, city = 7, ok = 35)
        t.scenario_events.add(tag = 35, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 17, month = Month.september, resource = Resource.oil, amount = 8, months = 6, point = 5,
            city = 4, ok = 33, refused = 34, late = 34)
        t.scenario_events.add(tag = 36, event = EventType.price_decrease, trigger = EventTriggerType.only_via_event,
            year = 20, month = Month.september, resource = Resource.luxury_goods, amount = 28, months = 6,
            point = 9, point_range = int2(9, 13), city = 5)
        t.scenario_events.add(tag = 37, event = EventType.request, trigger = EventTriggerType.recurring, year = 42,
            month = Month.may, resource = Resource.weapons, amount = 6, months = 9, point = 2,
            point_range = int2(1, 4), city = 4, ok = 30, refused = 31, late = 31)
        t.scenario_events.add(tag = 38, event = EventType.request, trigger = EventTriggerType.recurring, year = 39,
            month = Month.march, resource = Resource.timber, amount = 6, months = 3, point = 1, city = 7, ok = 39,
            refused = 4, late = 3)
        t.scenario_events.add(tag = 39, event = EventType.gift_from_pharaoh,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january,
            resource = Resource.sandstone, amount = 7, months = 2, point = 1, city = 8)
    }

    function events_40_to_59(var t : mission_timeline_t) {
        t.scenario_events.add(tag = 40, event = EventType.request, trigger = EventTriggerType.recurring, year = 24,
            month = Month.october, resource = Resource.grain, amount = 6, months = 6, point = 8, city = 5, ok = 41,
            refused = 4, late = 3)
        t.scenario_events.add(tag = 41, event = EventType.gift_from_pharaoh,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january,
            resource = Resource.limestone, amount = 10, months = 2, point = 8, city = 4)
        t.scenario_events.add(tag = 42, event = EventType.request, year = 22, month = Month.february,
            resource = Resource.troops, amount = 80, months = 6, point = 3,
            subtype = EventSubtype.city_asks_for_troops, city = 4, ok = 43, refused = 44, late = 44, defeat = 44)
        t.scenario_events.add(tag = 43, event = EventType.gift_from_pharaoh,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.granite,
            amount = 7, months = 2, point = 3, city = 6)
        t.scenario_events.add(tag = 44, event = EventType.sea_trade_problem,
            trigger = EventTriggerType.only_via_event, year = 2, month = Month.january, resource = Resource.grain,
            amount = 6, months = 2, point = 3, city = 4, ok = 45)
        t.scenario_events.add(tag = 45, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.troops, amount = 57, months = 6, point = 3,
            subtype = EventSubtype.city_asks_for_troops, city = 7, ok = 43, refused = 46, late = 46, defeat = 46)
        t.scenario_events.add(tag = 46, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 2, month = Month.january, resource = Resource.grain,
            amount = 5, months = 2, point = 3, subtype = EventSubtype.lost_trade_route, city = 8, ok = 47)
        t.scenario_events.add(tag = 47, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.troops, amount = 42, months = 3, point = 3,
            subtype = EventSubtype.city_asks_for_troops, city = 7, ok = 48, refused = 49, late = 49, defeat = 49)
        t.scenario_events.add(tag = 48, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 4, month = Month.january, resource = Resource.grain,
            amount = 7, months = 2, point = 3, subtype = EventSubtype.new_trade_route, city = 8, ok = 45)
        t.scenario_events.add(tag = 49, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.grain,
            amount = 5, months = 2, point = 3, subtype = EventSubtype.city_fell_to_enemy, city = 6, ok = 50)
        t.scenario_events.add(tag = 50, event = EventType.reputation_decrease,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.grain,
            amount = 18, months = 2, point = 3, city = 4, ok = 51)
        t.scenario_events.add(tag = 51, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 33, month = Month.january, resource = Resource.henna, amount = 51, months = 6, point = 3,
            subtype = EventSubtype.distant_battle, city = 8, ok = 52, refused = 50, late = 50, defeat = 50)
        t.scenario_events.add(tag = 52, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.grain,
            amount = 5, months = 2, point = 3, subtype = EventSubtype.foreign_city_conquered, city = 4, ok = 53)
        t.scenario_events.add(tag = 53, event = EventType.request, trigger = EventTriggerType.only_via_event,
            year = 57, month = Month.january, resource = Resource.troops, amount = 56, months = 6, point = 3,
            subtype = EventSubtype.city_asks_for_troops, city = 5, ok = 48, refused = 49, late = 49, defeat = 49)
        t.scenario_events.add(tag = 54, event = EventType.request, trigger = EventTriggerType.recurring, year = 52,
            month = Month.may, resource = Resource.troops, amount = 70, months = 9, point = 6,
            point_range = int2(1, 8), subtype = EventSubtype.city_asks_for_troops, city = 6, ok = 55, refused = 56,
            late = 56, defeat = 56)
        t.scenario_events.add(tag = 55, event = EventType.reputation_increase,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.grain,
            amount = 7, months = 2, point = 7, point_range = int2(1, 8), city = 5, ok = 57)
        t.scenario_events.add(tag = 56, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 9, month = Month.january, invader = EventInvader.enemy, amount = 72, months = 6, point = 10,
            point_range = int2(9, 16), warships = 12, city = 4)
        t.scenario_events.add(tag = 57, event = EventType.gift_from_pharaoh,
            trigger = EventTriggerType.only_via_event, year = 1, month = Month.january, resource = Resource.oil,
            amount = 8, months = 2, point = 4, point_range = int2(1, 8), city = 8)
        t.scenario_events.add(tag = 58, event = EventType.invasion, trigger = EventTriggerType.by_favour, year = 1,
            month = Month.january, invader = EventInvader.egypt, amount = 30, months = 6, point = 1,
            point_range = int2(1, 2), city = 4, ok = 59, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 59, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 30, point = 3,
            point_range = int2(3, 4), city = 8, ok = 60, ok_reason = EventReason.specific)
    }

    function events_60_to_61(var t : mission_timeline_t) {
        t.scenario_events.add(tag = 60, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.enemy, amount = 30, point = 5,
            point_range = int2(5, 6), city = 6, ok = 61, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 61, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 30, point = 7,
            point_range = int2(7, 8), city = 4)
    }
}
