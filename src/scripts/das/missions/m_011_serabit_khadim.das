module m_011_serabit_khadim

require mission_base

// Mission 11 — Serabit Khadim, "The Bedouin of the East". Rank 5 (Royal Mayor).
//
// - A yearly request adds 10 per year to its tag. The copper and luxury requests never stack (gates).
// - The outcomes 21 to 30 keep the event index of the original. They are made by the first request that fires.
// - The rows 800 to 804 are the clay pits that flood together every January.
// - Left out from the original: a clay pit flood dated year 100 and a follow-up of the +6 reward that points at a missing
//   event.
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

        t.scenario_events.add(tag = 7031, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 51,
            amount_range = int2(45, 80), months = 8, point = 2, point_range = int2(1, 8))

        t.chained.add(tag = 800, event = EventType.clay_pit_flood, amount = 6)
        t.chained.add(tag = 801, event = EventType.clay_pit_flood, amount = 6)
        t.chained.add(tag = 802, event = EventType.clay_pit_flood, amount = 8)
        t.chained.add(tag = 803, event = EventType.clay_pit_flood, amount = 9)
        t.chained.add(tag = 804, event = EventType.clay_pit_flood, amount = 7)
        t.chained_group("shared_request_leaves_wired")
        t.chained.add(tag = 21, event = EventType.reputation_increase, amount = 5, months = 2, city = "Men-nefer")
        t.chained.add(tag = 23, event = EventType.reputation_decrease, amount = 10, months = 2, city = "Kerma")
        t.chained.add(tag = 24, event = EventType.reputation_decrease, amount = 5, months = 2, city = "Kyrene")
        t.chained.add(tag = 26, event = EventType.reputation_increase, amount = 6, months = 2,
            subtype = EventSubtype.msg_acknowledgement, city = "Nekhen")
        t.chained.add(tag = 25, event = EventType.reputation_decrease, amount = 8, months = 2, city = "Nekhen")
        t.chained.add(tag = 28, event = EventType.demand_decrease, resource = Resource.copper, amount = 7,
            months = 2, city = "Men-nefer", ok = 25)
        t.chained.add(tag = 27, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.city_under_siege, city = "Kerma", ok = 29)
        t.chained.add(tag = 29, event = EventType.reputation_decrease, amount = 8, months = 2, city = "Nekhen",
            ok = 30)
        t.chained.add(tag = 30, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Nekhen")

        t.gates.add(name = "pharaoh_copper_recurring", resource = Resource.copper)
        t.gates.add(name = "pharaoh_luxury_recurring", resource = Resource.luxury_goods)

        t.calendar.add(tag = 200, event = EventType.gift_from_pharaoh, year = 1, month = Month.august,
            or_later = true, resource = Resource.chickpeas, amount = 32, months = 14, city = "Saqqara",
            sender = EventSender.pharaoh, done = "pharaoh_gift_chickpeas_done")
        t.calendar.add(tag = 1000, event = EventType.request, year = 1, month = Month.august, every_year = true,
            resource = Resource.copper, amount = 8, months = 18, ok = 21, refused = 23, late = 24,
            gate = "pharaoh_copper_recurring", done = "pharaoh_copper_recurring_last_year")
        t.calendar.add(tag = 2, event = EventType.request, year = 3, month = Month.may, or_later = true,
            resource = Resource.copper, amount = 11, months = 18, sender = EventSender.city, ok = 26, refused = 28,
            late = 25, done = "pharaoh_requested_copper2")
        t.calendar.add(tag = 300, event = EventType.land_trade_problem, year = 3, month = Month.may,
            or_later = true, amount = 8, months = 14, city = "Saqqara", done = "land_trade_problem_done")
        t.calendar.add(tag = 800, year = 1, month = Month.january, every_year = true,
            done = "clay_pit_flood_last_year")
        t.calendar.add(tag = 3, event = EventType.request, year = 5, month = Month.october, or_later = true,
            resource = Resource.weapons, amount = 13, months = 18, sender = EventSender.city, ok = 26, refused = 28,
            late = 25, done = "pharaoh_requested_weapons1")
        t.calendar.add(tag = 2000, event = EventType.request, year = 7, month = Month.january, every_year = true,
            resource = Resource.luxury_goods, amount = 16, months = 24, ok = 21, refused = 23, late = 24,
            gate = "pharaoh_luxury_recurring", done = "pharaoh_luxury_recurring_last_year")
        t.calendar.add(tag = 5, event = EventType.request, year = 8, month = Month.march, or_later = true,
            resource = Resource.weapons, amount = 21, months = 12, sender = EventSender.city, ok = 26, refused = 27,
            late = 25, done = "pharaoh_requested_weapons2")

        t.raids.add(key = "i5", id = 5, year = 2, month = Month.may, invader = EventInvader.beduins, size = 16,
            point_range = int2(1, 4), recurring = true)
        t.raids.add(key = "i6", id = 6, year = 1, month = Month.november, enemy = EnemyType.canaanite, size = 8,
            months = 24, point = 4, target = EventAttack.vaults)
        t.raids.add(key = "i8", id = 8, year = 3, month = Month.april, enemy = EnemyType.canaanite, size = 12,
            months = 12, point = 3, target = EventAttack.best_buildings)
        t.raids.add(key = "i9", id = 9, year = 4, month = Month.september, enemy = EnemyType.canaanite, size = 20,
            months = 24, point = 4, target = EventAttack.food)
        t.raids.add(key = "i12", id = 12, year = 6, month = Month.january, enemy = EnemyType.canaanite, size = 28,
            months = 24, point = 1, target = EventAttack.vaults)
        t.raids.add(key = "i14", id = 14, year = 8, month = Month.july, enemy = EnemyType.canaanite, size = 28,
            months = 18, point = 2)
        t.raids.add(key = "i15", id = 15, year = 10, month = Month.february, enemy = EnemyType.canaanite, size = 32,
            months = 24, point_range = int2(3, 4), target = EventAttack.best_buildings)
    }

    function create_groups() {
    }

    function run_event(row : mission_event_t; tag : int) {
        if (row.event != EventType.request) {
            super.run_event(row, tag)
            return
        }
        let year = tag - row.tag
        super.create_groups()
        super.run_event(row, row.tag + year * 10)
    }

    function on_due(tag : int) {
        let year = tag - 800
        for (i in 0..plan.first_grouped()) {
            self.run_event(plan.chained[i], plan.chained[i].tag + year * 10)
        }
    }
}
