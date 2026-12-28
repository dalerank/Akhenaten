module m_051_alexandria_3

require mission_base

// Mission 51 — Cleopatra's Alexandria, "The Legacy of a Queen". Rank 10 (Pharaoh).
//
// - ok, refused, late and defeat are the first number of an event row.
// - The raid is the invasion 39 of the original, its number is left out. It comes once for every
//   refused request 1005; the map has no sea invasion point, so the ships come in by the exit.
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

        t.gift(0, Resource.timber, 6, year = 0, month = Month.september, city = "Gaza", ok = 1)
        t.request(1, Resource.grain, 10, delay_range = int2(4, 6), months = 12, city = "Gaza", ok = 2, late = 3)
        t.gift(2, Resource.luxury_goods, 6, delay_range = int2(3, 7), city = "Gaza", ok = 4)
        t.gift(3, Resource.luxury_goods, 8, delay_range = int2(6, 9), city = "Gaza", ok = 4)
        t.request(4, Resource.grain, 7, delay_range = int2(6, 9), months = 10, city = "Gaza")
        t.request(5, Resource.luxury_goods, 5, tag = 1005, year_range = int2(3, 6), month = Month.august,
            recurring = true, months = 11, city = "Rome", ok = 6, refused = 39, late = 8)
        t.gift(6, Resource.weapons, 7, delay_range = int2(3, 6), city = "Rome", ok = 9,
            ok_reason = EventReason.incidentally)
        t.reputation(7, -4, delay = 1)
        t.gift(8, Resource.weapons, 5, delay_range = int2(3, 5), city = "Rome")
        t.reputation(9, 4)
        t.request(10, Resource.beer, 7, year = 5, month = Month.april, months = 8, city = "Athens", ok = 11,
            refused = 12, late = 11)
        t.demand_rises(11, Resource.grain, delay_range = int2(1, 3), city = "Athens")
        t.demand_falls(12, Resource.grain, delay = 2, city = "Athens")
        t.request(13, Resource.troops, 6, year = 7, month = Month.october, months = 7,
            subtype = EventSubtype.distant_battle, ok = 9, ok_reason = EventReason.incidentally, refused = 7)
        t.request(14, Resource.fish, 13, year = 8, month = Month.september, months = 12,
            subtype = EventSubtype.famine, city = "Bahariya Oasis", routes = int2(10, 12), ok = 9, refused = 7,
            late = 7)
        t.event(15, EventType.locusts, year = 9, month = Month.may, ok = 16)
        t.gift(16, Resource.grain, 26, delay = 1, city = "Men-nefer")
        t.gift(17, Resource.gems, 6, year = 10, month = Month.february, city = "Serabit Khadim", ok = 18,
            ok_reason = EventReason.incidentally)
        t.request(18, Resource.luxury_goods, 6, months = 9, city = "Serabit Khadim", ok = 19,
            ok_reason = EventReason.incidentally, refused = 20, late = 19)
        t.demand_rises(19, Resource.gems, delay_range = int2(2, 4), city = "Serabit Khadim")
        t.demand_falls(20, Resource.gems, delay_range = int2(2, 4), city = "Serabit Khadim")
        t.city_status(21, EventSubtype.new_trade_route, year = 10, month = Month.april, city = "Meidum", ok = 22,
            ok_reason = EventReason.no_cause)
        t.request(22, Resource.linen, 9, delay_range = int2(10, 12), months = 12, city = "Gaza", ok = 2, refused = 23,
            late = 3)
        t.city_status(23, EventSubtype.lost_trade_route, delay_range = int2(2, 4), city = "Gaza")
        t.request(24, Resource.troops, 23, year = 12, month = Month.may, months = 6,
            subtype = EventSubtype.distant_battle, city = "Bahariya Oasis", ok = 6, refused = 7, late = 8)
        t.event(25, EventType.locusts, year = 19, month = Month.may, ok = 16)
        t.request(26, Resource.troops, 25, year = 16, month = Month.march, months = 5,
            subtype = EventSubtype.distant_battle, ok = 9, refused = 7)
        t.wages(27, 2, year = 6, month = Month.july)
        t.wages(28, 1, year = 13, month = Month.march)
        t.wages(29, 2, year = 21, month = Month.november)
        t.request(30, Resource.beer, 10, year_range = int2(14, 19), month = Month.february, recurring = true,
            months = 9, subtype = EventSubtype.festival, city = "Men-nefer", ok = 31, refused = 32, late = 33)
        t.gift(31, Resource.linen, 6, delay = 1, city = "Men-nefer")
        t.demand_falls(32, Resource.grain, delay = 1, city = "Men-nefer")
        t.gift(33, Resource.barley, 4, delay_range = int2(3, 5), city = "Men-nefer")
        t.gift(34, Resource.marble, 29, year = 14, month = Month.april, city = "Enkomi", ok = 35,
            ok_reason = EventReason.incidentally)
        t.request(35, Resource.papyrus, 12, months = 12, city = "Enkomi", ok = 36, refused = 38, late = 37)
        t.gift(36, Resource.marble, 10, delay = 3, city = "Enkomi")
        t.gift(37, Resource.marble, 7, delay = 4, city = "Enkomi")
        t.demand_falls(38, Resource.marble, delay = 2, city = "Enkomi")
        t.gift(40, Resource.chickpeas, 10, year = 0, month = Month.july, city = "Men-nefer", ok = 41,
            ok_reason = EventReason.incidentally, refused = 7, refused_reason = EventReason.direct_result)
        t.request(41, Resource.papyrus, 5, delay_range = int2(9, 12), months = 10, city = "Men-nefer", ok = 9,
            refused = 7)
        t.city_status(42, EventSubtype.new_trade_route, year = 4, month = Month.april, city = "On")

        t.raid(39, EventInvader.enemy, 0, months = 12, point_range = int2(9, 10), warships = 2)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 1005 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i39", 6)
        }
    }
}
