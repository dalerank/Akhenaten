module m_051_alexandria_3

require mission_base

// Mission 51 — Cleopatra's Alexandria, "The Legacy of a Queen". Rank 10 (Pharaoh).
//
// - The numbers in ok, refused, late and defeat are indices of scenario_events, point is the trade route of a city.
// - The raid is the invasion 39 of the original, its row in scenario_events is empty to keep the indices. It comes once
//   for every refused request 1005; the map has no sea invasion point, so the ships come in by the exit.
[mission(id = 51)]
struct Alexandria3 : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Cleopatra's Alexandria"
        m.map_file = "data/maps/m_051_alexandria_3.map"
        m.briefing_speech = "Voice/Mission/C51_mission.mp3"
        m.victory_speech = "Voice/Mission/C51_victory.mp3"
        m.next_mission = 52

        m.player_rank = 10
        m.initial_funds.set(67118, 33559, 33559, 33559, 25169)
        m.rescue_loans.set(8000, 5330, 4000, 2680, 2120)
        m.debt_interest.set(4, 5, 7, 9, 11)
        m.carry_monuments = true

        m.goals.population = 10000
        m.goals.culture = 80
        m.goals.prosperity = 70
        m.goals.monuments = 24
        m.goals.kingdom = 80
        m.goals.housing_count = 6
        m.goals.housing_level = 19
        m.goals.time_limit.goal = 12
        m.goals.milestone25_year = 5
        m.goals.milestone50_year = 10
        m.goals.milestone75_year = 15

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
            BuildingType.scribal_school, BuildingType.library, BuildingType.zoo, BuildingType.caesareum,
            BuildingType.mausoleum
        ])
        m.burial_provisions.set([
            (Resource.weapons, 4), (Resource.linen, 4), (Resource.gems, 5), (Resource.luxury_goods, 7),
            (Resource.papyrus, 2)
        ])

        m.entry_point = int2(207, 96)
        m.exit_point = int2(169, 167)
        m.river_entry_point = int2(94, 20)
        m.river_exit_point = int2(127, 16)
        m.fishing_points.set([(80, 37), (115, 10), (127, 22), (89, 39), (104, 16)])
        m.predators.add(tile = int2(176, 150))
        m.predators.add(tile = int2(75, 179))
        m.predators.add(tile = int2(69, 152))

        m.map_buildings.add(hint = "bottom gate", kind = BuildingType.decorative_gatehouse, tile = int2(140, 134),
            orientation = 1)
        m.map_buildings.add(hint = "right gate", kind = BuildingType.decorative_gatehouse, tile = int2(193, 94),
            orientation = 0)
        m.map_buildings.add(hint = "left gate", kind = BuildingType.decorative_gatehouse, tile = int2(20, 99),
            orientation = 0)
        m.map_buildings.add(hint = "left to bottom gate, 1st", kind = BuildingType.tower, tile = int2(20, 118))
        m.map_buildings.add(hint = "left to bottom gate, 2nd", kind = BuildingType.tower, tile = int2(32, 132))
        m.map_buildings.add(hint = "left to bottom gate, 3rd", kind = BuildingType.tower, tile = int2(37, 132))
        m.map_buildings.add(hint = "left to bottom gate, 4th", kind = BuildingType.tower, tile = int2(46, 143))
        m.map_buildings.add(hint = "left to bottom gate, 5th", kind = BuildingType.tower, tile = int2(79, 143))
        m.map_buildings.add(hint = "left to bottom gate, 6th", kind = BuildingType.tower, tile = int2(96, 138))
        m.map_buildings.add(hint = "left to bottom gate, 7th", kind = BuildingType.tower, tile = int2(123, 138))
        m.map_buildings.add(hint = "bottom to right gate, 3rd", kind = BuildingType.tower, tile = int2(191, 119))
        m.map_buildings.add(hint = "bottom to right gate, 2nd", kind = BuildingType.tower, tile = int2(178, 129))
        m.map_buildings.add(hint = "bottom to right gate, 1st", kind = BuildingType.tower, tile = int2(155, 134))
        m.map_buildings.add(hint = "above the right gate", kind = BuildingType.tower, tile = int2(193, 84))
        m.map_buildings.add(hint = "dynasty mansion", kind = BuildingType.dynasty_mansion, tile = int2(121, 55))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign_trading, idx = 0, pos = int2(410, 646),
            route = 11, cost_to_open = 235, sells = [(Resource.gamemeat, 2500)],
            buys = [(Resource.fish, 2500), (Resource.linen, 2500)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 1, pos = int2(679, 49), route = 4,
            cost_to_open = 670, by_sea = true, sells = [(Resource.timber, 2500), (Resource.marble, 4000)],
            buys = [(Resource.grain, 2500), (Resource.beer, 2500), (Resource.linen, 1500)])
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(853, 275), route = 6,
            cost_to_open = 620, by_sea = true, sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500)],
            buys = [(Resource.linen, 4000), (Resource.papyrus, 2500)])
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(783, 892), route = 12,
            cost_to_open = 990, by_sea = true,
            sells = [(Resource.chickpeas, 1500), (Resource.barley, 4000), (Resource.flax, 2500),
                (Resource.linen, 2500), (Resource.sandstone, 4000)],
            buys = [(Resource.luxury_goods, 2500), (Resource.timber, 4000)])
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign_trading, idx = 4, pos = int2(190, 133), route = 3,
            cost_to_open = 430, by_sea = true, sells = [(Resource.fish, 2500), (Resource.pottery, 2500)],
            buys = [(Resource.grain, 4000), (Resource.beer, 2500), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 5, pos = int2(22, 341))
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(545, 487),
            route = 8, cost_to_open = 150,
            sells = [(Resource.grain, 4000), (Resource.pottery, 4000), (Resource.barley, 4000),
                (Resource.papyrus, 2500)], buys = [(Resource.luxury_goods, 2500), (Resource.timber, 4000)])
        m.cities.add(name = "Athens", kind = EmpireCity.foreign_trading, idx = 7, pos = int2(27, 7), route = 2,
            cost_to_open = 700, by_sea = true, sells = [(Resource.pottery, 4000), (Resource.luxury_goods, 2500)],
            buys = [(Resource.grain, 2500), (Resource.barley, 2500), (Resource.gems, 2500),
                (Resource.marble, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 9, pos = int2(1133, 1325),
            route = 13, cost_to_open = 1500, by_sea = true,
            sells = [(Resource.gems, 4000), (Resource.luxury_goods, 2500), (Resource.copper, 2500)],
            buys = [(Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign_trading, idx = 10, pos = int2(879, 124), route = 5,
            cost_to_open = 750, by_sea = true,
            sells = [(Resource.linen, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 4000)],
            buys = [(Resource.grain, 2500), (Resource.straw, 2500)])
        m.cities.add(name = "Alexandria", kind = EmpireCity.ours, idx = 27, pos = int2(404, 390),
            produces = [Resource.grain, Resource.fish, Resource.barley, Resource.reeds])
        m.cities.add(name = "Migdol", kind = EmpireCity.egyptian, idx = 28, pos = int2(651, 388))
        m.cities.add(name = "On", kind = EmpireCity.egyptian, idx = 29, pos = int2(585, 466), route = 9,
            cost_to_open = 165)
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian, idx = 33, pos = int2(568, 581), route = 10,
            cost_to_open = 240)
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 36, pos = int2(830, 937))
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.foreign_trading, idx = 40, pos = int2(799, 573),
            route = 7, cost_to_open = 515, sells = [(Resource.gems, 2500), (Resource.copper, 2500)],
            buys = [(Resource.straw, 2500), (Resource.linen, 2500)])
        m.cities.add(name = "Buhen", kind = EmpireCity.foreign, idx = 41, pos = int2(763, 1344),
            cost_to_open = 1560)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 42, pos = int2(906, 64))
        m.cities.add(name = "Rome", kind = EmpireCity.foreign_trading, idx = 43, pos = int2(0, 207), route = 1,
            cost_to_open = 820, by_sea = true, sells = [(Resource.weapons, 2500)],
            buys = [(Resource.grain, 4000), (Resource.barley, 4000), (Resource.luxury_goods, 2500)])

        m.routes.add(route = 1, by_sea = true, points = [
            (37, 228), (57, 247), (113, 265), (212, 323), (398, 387), (413, 411)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (50, 40), (65, 76), (113, 99), (213, 116), (264, 128), (281, 151), (394, 377), (412, 409)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (226, 141), (257, 136), (276, 156), (387, 376), (413, 411)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (718, 72), (740, 91), (682, 132), (645, 161), (602, 165), (538, 322), (485, 336), (421, 380), (409, 394),
            (413, 409)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (875, 145), (861, 153), (856, 197), (844, 277), (792, 324), (728, 331), (677, 353), (603, 325),
            (540, 329), (485, 344), (426, 385), (416, 396), (415, 410)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (854, 292), (839, 296), (795, 333), (734, 339), (675, 361), (599, 332), (540, 337), (486, 352),
            (451, 375), (421, 399), (418, 411)
        ])
        m.routes.add(route = 7, points = [
            (799, 579), (762, 549), (744, 529), (720, 495), (695, 490), (654, 495), (594, 508), (565, 532),
            (527, 526), (496, 511), (482, 475), (440, 445)
        ])
        m.routes.add(route = 8, points = [(543, 503), (521, 488), (514, 486), (500, 473), (482, 464), (450, 447)])
        m.routes.add(route = 9, points = [
            (584, 481), (563, 483), (546, 481), (526, 450), (503, 461), (474, 454), (457, 444)
        ])
        m.routes.add(route = 10, points = [
            (576, 584), (580, 554), (556, 541), (502, 521), (488, 510), (481, 475), (440, 446)
        ])
        m.routes.add(route = 11, points = [
            (427, 652), (425, 621), (434, 591), (440, 564), (438, 523), (424, 493), (427, 466), (430, 446)
        ])
        m.routes.add(route = 12, by_sea = true, points = [
            (791, 923), (773, 933), (758, 921), (755, 915), (745, 917), (718, 894), (715, 888), (701, 882),
            (676, 861), (675, 851), (655, 840), (641, 821), (631, 820), (625, 813), (613, 812), (598, 789),
            (594, 770), (586, 757), (581, 735), (568, 725), (569, 710), (572, 663), (583, 645), (585, 629),
            (603, 609), (593, 579), (590, 559), (584, 526), (571, 514), (544, 494), (529, 481), (519, 459),
            (513, 444), (477, 428), (451, 421)
        ])
        m.routes.add(route = 13, by_sea = true, points = [
            (1168, 1332), (1176, 1322), (1161, 1251), (1093, 1081), (1024, 912), (913, 780), (891, 729), (851, 688),
            (723, 559), (701, 505), (694, 475), (670, 446), (630, 426), (652, 402), (634, 364), (639, 354),
            (597, 335), (527, 344), (484, 360), (440, 388), (417, 408)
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
        m.remove_label("#canaan")
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_cleopatra_alexandria"
        t.image_packs.set([Pack.enemy_roman, Pack.enemy_egyptian])
        t.start_year = -40
        t.monuments.set([GoalMonument.caesareum, GoalMonument.mausoleum_c, GoalMonument.none])
        t.alt_predator_type = true
        t.empire_map = 0
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.roman

        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 0, month = Month.september,
            resource = Resource.timber, amount = 6, months = 12, point = 6, city = 6, ok = 1)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 4,
            month = Month.january, resource = Resource.grain, amount = 10, months = 12, point = 6, city = 4, ok = 2,
            late = 3)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.january, resource = Resource.luxury_goods, amount = 6, months = 12, point = 6,
            city = 8, ok = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 7, month = Month.january, resource = Resource.luxury_goods, amount = 8, months = 12, point = 6,
            city = 7, ok = 4)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 6,
            month = Month.january, resource = Resource.grain, amount = 7, months = 10, point = 6, city = 8)
        t.scenario_events.add(tag = 1005, event = EventType.request, trigger = EventTriggerType.recurring, year = 3,
            month = Month.august, resource = Resource.luxury_goods, amount = 5, months = 11, point = 1, city = 6,
            ok = 6, refused = 39, late = 8)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 5, month = Month.january, resource = Resource.weapons, amount = 7, months = 12, point = 1,
            city = 7, ok = 9, ok_reason = EventReason.incidentally)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 8)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.january, resource = Resource.weapons, amount = 5, months = 12, point = 1,
            city = 5)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 8)
        t.scenario_events.add(event = EventType.request, year = 5, month = Month.april, resource = Resource.beer,
            amount = 7, months = 8, point = 2, city = 4, ok = 11, refused = 12, late = 11)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 2,
            city = 8)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 2,
            city = 6)
        t.scenario_events.add(event = EventType.request, year = 7, month = Month.october,
            resource = Resource.troops, amount = 6, months = 7, point = 16, subtype = EventSubtype.distant_battle,
            city = 7, ok = 9, ok_reason = EventReason.incidentally, refused = 7)
        t.scenario_events.add(event = EventType.request, year = 8, month = Month.september,
            resource = Resource.fish, amount = 13, months = 12, point = 11, point_range = int2(10, 12),
            subtype = EventSubtype.famine, city = 4, ok = 9, refused = 7, late = 7)
        t.scenario_events.add(event = EventType.locusts, year = 9, month = Month.may, resource = Resource.grain,
            amount = 8, months = 12, point = 1, city = 4, ok = 16)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 26, months = 12, point = 8,
            city = 8)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 10, month = Month.february,
            resource = Resource.gems, amount = 6, months = 12, point = 7, city = 8, ok = 18,
            ok_reason = EventReason.incidentally)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 0,
            month = Month.january, resource = Resource.luxury_goods, amount = 6, months = 9, point = 7, city = 4,
            ok = 19, ok_reason = EventReason.incidentally, refused = 20, late = 19)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.gems, amount = 8, months = 12, point = 7, city = 6)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.gems, amount = 8, months = 12, point = 7, city = 5)
        t.scenario_events.add(event = EventType.city_status_change, year = 10, month = Month.april,
            resource = Resource.grain, amount = 8, months = 12, point = 10, subtype = EventSubtype.new_trade_route,
            city = 4, ok = 22, ok_reason = EventReason.no_cause)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 11,
            month = Month.december, resource = Resource.linen, amount = 9, months = 12, point = 6, city = 8, ok = 2,
            refused = 23, late = 3)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 6,
            subtype = EventSubtype.lost_trade_route, city = 8)
        t.scenario_events.add(event = EventType.request, year = 12, month = Month.may, resource = Resource.troops,
            amount = 23, months = 6, point = 11, subtype = EventSubtype.distant_battle, city = 6, ok = 6,
            refused = 7, late = 8)
        t.scenario_events.add(event = EventType.locusts, year = 19, month = Month.may, resource = Resource.grain,
            amount = 8, months = 12, point = 1, city = 7, ok = 16)
        t.scenario_events.add(event = EventType.request, year = 16, month = Month.march, resource = Resource.troops,
            amount = 25, months = 5, point = 16, subtype = EventSubtype.distant_battle, city = 7, ok = 9,
            refused = 7)
        t.scenario_events.add(event = EventType.wage_increase, year = 6, month = Month.july,
            resource = Resource.grain, amount = 2, months = 12, point = 1, city = 4)
        t.scenario_events.add(event = EventType.wage_increase, year = 13, month = Month.march,
            resource = Resource.grain, amount = 1, months = 12, point = 1, city = 4)
        t.scenario_events.add(event = EventType.wage_increase, year = 21, month = Month.november,
            resource = Resource.grain, amount = 2, months = 12, point = 1, city = 8)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 15,
            month = Month.february, resource = Resource.beer, amount = 10, months = 9, point = 8,
            subtype = EventSubtype.festival, city = 5, ok = 31, refused = 32, late = 33)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.linen, amount = 6, months = 12, point = 8,
            city = 4)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 8,
            city = 6)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.barley, amount = 4, months = 12, point = 8,
            city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 14, month = Month.april,
            resource = Resource.marble, amount = 29, months = 12, point = 4, city = 7, ok = 35,
            ok_reason = EventReason.incidentally)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 0,
            month = Month.january, resource = Resource.papyrus, amount = 12, months = 12, point = 4, city = 5,
            ok = 36, refused = 38, late = 37)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.marble, amount = 10, months = 12, point = 4,
            city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 4, month = Month.january, resource = Resource.marble, amount = 7, months = 12, point = 4,
            city = 6)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.marble, amount = 8, months = 12, point = 4,
            city = 8)
        t.scenario_events.add()
        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 0, month = Month.july,
            resource = Resource.chickpeas, amount = 10, months = 12, point = 8, city = 7, ok = 41,
            ok_reason = EventReason.incidentally, refused = 7, refused_reason = EventReason.direct_result)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 10,
            month = Month.january, resource = Resource.papyrus, amount = 5, months = 10, point = 8, city = 7,
            ok = 9, refused = 7)
        t.scenario_events.add(event = EventType.city_status_change, year = 4, month = Month.april,
            resource = Resource.grain, amount = 8, months = 12, point = 9, subtype = EventSubtype.new_trade_route,
            city = 4)

        t.raids.add(key = "i39", id = 39, size = 0, months = 12, point_range = int2(9, 10), warships = 2)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 1005 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i39", 6)
        }
    }
}
