module m_011_serabit_khadim

require mission_base

// Mission 11 — Serabit Khadim, "The Bedouin of the East". Rank 5 (Royal Mayor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The map has no invasion points, so raids come in by the map exit.
[mission(id = 11)]
struct SerabitKhadim : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Serabit Khadim"
        m.map_file = "data/maps/m_011_serabit_khadim.map"
        m.briefing_speech = "Voice/Mission/211_mission.mp3"
        m.victory_speech = "Voice/Mission/211_victory.mp3"

        m.choice_title = int2(144, 31)
        m.choice.add(id = 13, name = "Buhen", tooltip = int2(144, 32), pos = int2(620, 420))
        m.choice.add(id = 14, name = "Dahshur", tooltip = int2(144, 33), pos = int2(640, 480))

        m.player_rank = 5
        m.initial_funds.set(15000, 7500, 7500, 7500, 5625)
        m.rescue_loans.set(7000, 4700, 3500, 2300, 1900)
        m.debt_interest.set(10, 15, 20, 25, 30)
        m.env.hide_nilometer = true

        m.goals.population = 2000
        m.goals.kingdom = 80
        m.goals.housing_level = 4

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician,
            BuildingType.village_palace, BuildingType.hunting_lodge, BuildingType.work_camp,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.clay_pit, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.temple_seth, BuildingType.shrine_seth, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school, BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.mud_wall,
            BuildingType.decorative_gatehouse, BuildingType.mud_tower
        ])

        m.entry_point = int2(28, 84)
        m.exit_point = int2(83, 84)
        m.predators.add(tile = int2(74, 25), animal = FigureType.hyena, count = 5, radius = 16)
        m.prey.add(tile = int2(28, 43), animal = FigureType.ostrich, count = 5, radius = 16)

        m.map_buildings.add(hint = "gate on the road", kind = BuildingType.decorative_gatehouse,
            tile = int2(37, 75), orientation = 1)
        m.map_buildings.add(hint = "large statue", kind = BuildingType.large_statue, tile = int2(53, 57),
            orientation = 1, variation = 1)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.ours, idx = 10, pos = int2(801, 552),
            produces = [Resource.gamemeat, Resource.gems, Resource.copper],
            buys = [(Resource.grain, NO_LIMIT), (Resource.clay, NO_LIMIT)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 5, pos = int2(545, 487),
            route = 1, cost_to_open = 350,
            sells = [(Resource.chickpeas, 4000), (Resource.pottery, 2500), (Resource.papyrus, 1500)],
            buys = [(Resource.bricks, 1500), (Resource.beer, 1500), (Resource.gems, 2500),
                (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(614, 1359),
            route = 2, cost_to_open = 1100, sells = [(Resource.luxury_goods, 1500), (Resource.timber, 2500)],
            buys = [(Resource.pottery, 1500), (Resource.beer, 1500), (Resource.linen, 1500),
                (Resource.papyrus, 1500), (Resource.copper, 4000)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 4,
            cost_to_open = 540,
            sells = [(Resource.grain, 1500), (Resource.straw, 1500), (Resource.flax, 1500), (Resource.linen, 2500),
                (Resource.gems, 1500)], buys = [(Resource.pottery, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(797, 1011), route = 6,
            cost_to_open = 400,
            sells = [(Resource.pottery, 1500), (Resource.beer, 1500), (Resource.flax, 2500),
                (Resource.linen, 1500)], buys = [(Resource.papyrus, 1500)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(836, 1069), route = 7,
            cost_to_open = 500,
            sells = [(Resource.fish, 4000), (Resource.clay, 2500), (Resource.pottery, 1500), (Resource.beer, 1500),
                (Resource.reeds, 2500), (Resource.papyrus, 1500)],
            buys = [(Resource.bricks, 1500), (Resource.linen, 1500), (Resource.gems, 2500),
                (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 2, pos = int2(891, 68))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 3, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 4, pos = int2(22, 341))
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 8, pos = int2(512, 534), route = 8)

        m.routes.add(route = 1, points = [
            (585, 503), (612, 474), (634, 453), (666, 428), (690, 430), (706, 444), (713, 454), (736, 479),
            (780, 516), (800, 534), (812, 558)
        ])
        m.routes.add(route = 2, points = [
            (625, 1378), (667, 1365), (706, 1358), (746, 1345), (785, 1328), (829, 1307), (846, 1297), (878, 1266),
            (896, 1227), (908, 1205), (1000, 1191), (1050, 1148), (1061, 1092), (1011, 978), (975, 908), (934, 853),
            (899, 811), (845, 740), (832, 710), (758, 650), (714, 610), (695, 579), (681, 531), (687, 499),
            (702, 496), (716, 500), (730, 524), (747, 549), (766, 561), (784, 571), (806, 581)
        ])
        m.routes.add(route = 4, points = [
            (890, 1159), (894, 1136), (886, 1115), (887, 1087), (881, 1051), (874, 1041), (862, 1017), (826, 986),
            (825, 960), (833, 935), (821, 902), (821, 873), (811, 859), (808, 835), (801, 825), (788, 780),
            (780, 750), (766, 721), (700, 617), (668, 513), (671, 498), (682, 491), (714, 489), (732, 506),
            (749, 526), (767, 548), (807, 569)
        ])
        m.routes.add(route = 6, points = [
            (815, 1019), (798, 979), (791, 972), (751, 927), (734, 918), (712, 900), (607, 819), (566, 774),
            (549, 691), (554, 644), (618, 494), (649, 457), (656, 446), (667, 439), (680, 437), (693, 447),
            (716, 470), (793, 541), (808, 558)
        ])
        m.routes.add(route = 7, points = [
            (859, 1071), (851, 1032), (822, 1002), (811, 988), (811, 968), (814, 919), (799, 868), (764, 763),
            (707, 660), (655, 504), (655, 490), (662, 480), (676, 477), (699, 482), (723, 485), (756, 519),
            (783, 546), (807, 563)
        ])
        m.routes.add(route = 8, deviation = 40, points = [(801, 552), (512, 534)])

        m.ornaments.add(pos = int2(710, 921), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(841, 1097), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(519, 496), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(486, 535), image = "pharaoh_general/empire_bits_00117")

        m.add_region_labels()
        m.move_label("#eastern_desert", int2(611, 766))
        m.move_label("#lower_egypt", int2(442, 451))
        m.move_label("#sinai", int2(739, 445))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_serabit_khadim"
        t.image_packs.set([Pack.enemy_canaanite, Pack.enemy_egyptian])
        t.empire_map = 8
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.canaanite

        t.event(0, EventType.clay_pit_flood, year = 100, month = Month.may, amount = 8)
        t.event(1, EventType.clay_pit_flood, year = 100, month = Month.may, amount = 8)
        t.request(2, Resource.copper, or_resources = [Resource.gems], amount_range = int2(8, 16), year = 1,
            month = Month.august, recurring = true, months = 18, city = "Men-nefer", sender = EventSender.pharaoh,
            ok = 21, refused = 23, late = 24)
        t.gift(3, Resource.chickpeas, 32, year = 1, month = Month.august, city = "Men-nefer",
            sender = EventSender.pharaoh)
        t.event(4, EventType.land_trade_problem, year_range = int2(2, 9), month = Month.may)
        t.invasion(5, EventInvader.beduins, amount_range = int2(12, 20), year_range = int2(1, 3), month = Month.may,
            recurring = true, point = 1, point_range = int2(1, 4))
        t.invasion(6, EventInvader.enemy, 8, year = 1, month = Month.november, months = 24, point = 4,
            target = EventAttack.vaults)
        t.request(7, Resource.copper, amount_range = int2(10, 15), year = 3, month = Month.may, months = 18,
            city = "Selima Oasis", ok = 26, refused = 28, late = 25)
        t.invasion(8, EventInvader.enemy, 12, year = 3, month = Month.april, months = 12, point = 3,
            target = EventAttack.best_buildings)
        t.invasion(9, EventInvader.enemy, amount_range = int2(20, 24), year = 4, month = Month.september, months = 24,
            point = 4, target = EventAttack.food)
        t.request(10, Resource.copper, or_resources = [Resource.copper, Resource.weapons],
            amount_range = int2(12, 16), year = 5, month = Month.october, months = 18, city = "Selima Oasis", ok = 26,
            refused = 28, late = 25)
        t.request(11, Resource.luxury_goods, 16, year = 7, recurring = true, months = 24, city = "Men-nefer",
            sender = EventSender.pharaoh, ok = 21, refused = 23, late = 24)
        t.invasion(12, EventInvader.enemy, amount_range = int2(24, 30), year = 6, months = 24, point = 1,
            target = EventAttack.vaults)
        t.request(13, Resource.weapons, or_resources = [Resource.weapons, Resource.copper],
            amount_range = int2(20, 28), year = 8, month = Month.march, months = 12, city = "Selima Oasis", ok = 26,
            refused = 27, late = 25)
        t.invasion(14, EventInvader.enemy, 28, year_range = int2(7, 9), month = Month.july, months = 18, point = 2)
        t.invasion(15, EventInvader.enemy, 32, year = 10, month = Month.february, months = 24, point = 3,
            point_range = int2(3, 4), target = EventAttack.best_buildings)
        t.event(16, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(17, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(18, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(19, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(20, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.reputation(21, 5, delay = 1)
        t.reputation(22, 6)
        t.reputation(23, -10, delay = 1)
        t.reputation(24, -5, delay = 1)
        t.reputation(25, -8, delay = 2)
        t.reputation(26, 6, delay = 2)
        t.city_status(27, EventSubtype.city_under_siege, delay = 2, months = 2, city = "Selima Oasis", ok = 29)
        t.demand_falls(28, Resource.copper, delay = 2, city = "Selima Oasis", ok = 25)
        t.reputation(29, -8, ok = 30)
        t.city_status(30, EventSubtype.new_trade_route, delay = 24, city = "Selima Oasis")
        t.invasion(31, EventInvader.pharaoh, amount_range = int2(45, 80), by_favour = true, months = 8, point = 2,
            point_range = int2(1, 8))
    }
}
