module m_045_pi_yer

require mission_base

// Mission 45 — Pi-Yer, "The Sea People Land". Rank 4 (Royal Judge).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The original allows almost no buildings; the list follows the briefing (warships, copper and timber imports).
// - Only the answers to requests send raids. Point 9 is the first sea point.
[mission(id = 45)]
struct PiYer : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Pi-Yer"
        m.map_file = "data/maps/m_045_pi_yer.map"
        m.briefing_speech = "Voice/Mission/C45_mission.mp3"
        m.victory_speech = "Voice/Mission/C45_victory.mp3"
        m.next_mission = 46

        m.player_rank = 4
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1600)
        m.debt_interest.set(4, 5, 7, 9, 11)

        m.goals.population = 2500
        m.goals.culture = 25
        m.goals.prosperity = 30
        m.goals.kingdom = 45
        m.goals.housing_count = 5
        m.goals.housing_level = 8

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
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.clay_pit, BuildingType.reed_gatherer,
            BuildingType.stone_quarry, BuildingType.sandstone_quarry, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_seth, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library
        ])

        m.entry_point = int2(65, 11)
        m.exit_point = int2(94, 72)
        m.river_entry_point = int2(25, 30)
        m.river_exit_point = int2(84, 81)
        m.disembark_points.set([(46, 59), (51, 63), (56, 67)])
        m.invasion_points_land.set([(21, 27)])
        m.invasion_points_sea.set([(75, 28)])
        m.predators.add(tile = int2(21, 46))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Pi-Yer", kind = EmpireCity.ours, idx = 12, pos = int2(496, 444),
            produces = [Resource.grain, Resource.chickpeas, Resource.clay, Resource.reeds],
            buys = [(Resource.gems, NO_LIMIT), (Resource.copper, NO_LIMIT), (Resource.sandstone, NO_LIMIT)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(679, 49), route = 1,
            cost_to_open = 970, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 2500),
                (Resource.copper, 4000)],
            buys = [(Resource.chickpeas, 4000), (Resource.figs, 2500), (Resource.beer, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 0, pos = int2(888, 65), route = 2,
            cost_to_open = 880, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.figs, 2500)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign_trading, idx = 17, pos = int2(877, 121), route = 3,
            cost_to_open = 810, by_sea = true, sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500)],
            buys = [(Resource.grain, 2500), (Resource.linen, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(540, 497),
            route = 4, cost_to_open = 150, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.chickpeas, 2500), (Resource.pottery, 2500)],
            buys = [(Resource.barley, 2500), (Resource.beer, 2500), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign_trading, idx = 42, pos = int2(426, 653),
            route = 5, cost_to_open = 215,
            sells = [(Resource.grain, 2500), (Resource.figs, 2500), (Resource.bricks, 2500)],
            buys = [(Resource.fish, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Siwi Oasis", kind = EmpireCity.foreign_trading, idx = 40, pos = int2(84, 551),
            route = 6, cost_to_open = 440, sells = [(Resource.figs, 2500), (Resource.barley, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.copper, 4000)])
        m.cities.add(name = "Farafra Oasis", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(324, 828),
            route = 7, cost_to_open = 475, sells = [(Resource.figs, 2500), (Resource.luxury_goods, 2500)],
            buys = [(Resource.pottery, 1500), (Resource.timber, 2500)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 18, pos = int2(816, 958), route = 8,
            cost_to_open = 950, by_sea = true, sells = [(Resource.clay, 2500), (Resource.barley, 2500)],
            buys = [(Resource.figs, 2500), (Resource.pottery, 2500)])
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign_trading, idx = 6, pos = int2(19, 339), route = 9,
            cost_to_open = 590, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.clay, 2500), (Resource.luxury_goods, 2500)],
            buys = [(Resource.chickpeas, 2500), (Resource.straw, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Djedu", kind = EmpireCity.egyptian, idx = 1, pos = int2(535, 389))
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 4, pos = int2(846, 280))
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 5, pos = int2(896, 233))
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 8, pos = int2(587, 721))
        m.cities.add(name = "On", kind = EmpireCity.egyptian, idx = 10, pos = int2(572, 454))
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign, idx = 11, pos = int2(962, 10))
        m.cities.add(name = "Sauty", kind = EmpireCity.egyptian, idx = 13, pos = int2(636, 790))
        m.cities.add(name = "Sawu", kind = EmpireCity.foreign, idx = 14, pos = int2(907, 834))
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.foreign, idx = 15, pos = int2(796, 563))
        m.cities.add(name = "Timna", kind = EmpireCity.foreign, idx = 16, pos = int2(912, 459))
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 38, pos = int2(785, 1298))
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 39, pos = int2(893, 1160))

        m.routes.add(route = 1, by_sea = true, points = [
            (713, 72), (739, 89), (857, 192), (849, 277), (824, 310), (731, 340), (604, 333), (512, 343), (458, 369),
            (475, 399), (497, 419), (506, 438), (516, 448)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (885, 89), (867, 122), (854, 177), (841, 270), (816, 304), (730, 334), (603, 326), (511, 338),
            (462, 360), (460, 376), (479, 407), (501, 424), (513, 447)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (878, 144), (865, 165), (862, 192), (854, 277), (828, 312), (730, 345), (604, 337), (512, 348),
            (465, 371), (470, 395), (497, 420), (513, 447)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (587, 528), (575, 518), (571, 505), (556, 498), (535, 489), (526, 477), (521, 469)
        ])
        m.routes.add(route = 5, points = [(451, 661), (458, 616), (488, 588), (506, 529), (512, 473)])
        m.routes.add(route = 6, points = [
            (122, 570), (250, 575), (312, 548), (361, 486), (395, 451), (453, 447), (500, 459)
        ])
        m.routes.add(route = 7, points = [
            (354, 835), (357, 781), (343, 744), (358, 681), (409, 647), (408, 599), (443, 562), (496, 523),
            (505, 473)
        ])
        m.routes.add(route = 8, by_sea = true, points = [
            (819, 971), (826, 943), (812, 906), (774, 937), (757, 916), (748, 919), (719, 897), (719, 887),
            (703, 883), (670, 851), (651, 832), (615, 813), (597, 793), (594, 771), (585, 760), (582, 737),
            (571, 726), (571, 677), (584, 642), (584, 629), (598, 610), (598, 595), (593, 585), (585, 527),
            (570, 506), (533, 488), (523, 472)
        ])
        m.routes.add(route = 9, by_sea = true, points = [
            (60, 346), (80, 347), (83, 375), (163, 398), (308, 437), (378, 435), (406, 403), (430, 394), (445, 417),
            (479, 425), (506, 445)
        ])

        m.ornaments.add(pos = int2(561, 552), image = "pharaoh_general/empire_bits_00114", expanded_image_id = 4)
        m.ornaments.add(pos = int2(507, 490), image = "pharaoh_general/empire_bits_00119", expanded_image_id = 9)
        m.ornaments.add(pos = int2(405, 636), image = "pharaoh_general/empire_bits_00120", expanded_image_id = 10)

        m.add_region_labels()
        m.move_label("#greece", int2(5, 44))
        m.move_label("#lower_egypt", int2(426, 481))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_pi_yer"
        t.image_packs.set([Pack.enemy_seapeople, Pack.enemy_egyptian])
        t.start_year = -1235
        t.monuments.set([GoalMonument.none, GoalMonument.none, GoalMonument.none])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.seapeople


        self.events_0_to_19(t)
        self.events_20_to_39(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.request(0, Resource.grain, or_resources = [Resource.chickpeas, Resource.grain], amount_range = int2(5, 7),
            year_range = int2(1, 5), month = Month.march, recurring = true, months = 10,
            cities = ["Enkomi", "Byblos"], ok = 1, ok_reason = EventReason.direct_result, refused = 2,
            refused_reason = EventReason.incidentally, late = 3, late_reason = EventReason.in_spite_of)
        t.gift(1, Resource.weapons, or_resources = [Resource.timber, Resource.copper], amount_range = int2(5, 7),
            delay_range = int2(2, 5), city = "Enkomi")
        t.price(2, Resource.timber, or_resources = [Resource.luxury_goods], amount_range = int2(5, 8), delay = 2)
        t.gift(3, Resource.weapons, or_resources = [Resource.timber], amount_range = int2(3, 5),
            delay_range = int2(4, 8), city = "Enkomi")
        t.invasion(4, EventInvader.enemy, amount_range = int2(17, 24), delay = 1, months = 8, point = 9,
            target = EventAttack.best_buildings, warships = 3, ok = 9, ok_reason = EventReason.cyclical)
        t.request(5, Resource.copper, amount_range = int2(8, 11), year = 1, month = Month.march, months = 7,
            subtype = EventSubtype.city_generic_trouble, city = "Kyrene", ok = 6,
            ok_reason = EventReason.direct_result, refused = 11, refused_reason = EventReason.direct_result, late = 6,
            late_reason = EventReason.no_cause)
        t.request(6, Resource.weapons, amount_range = int2(9, 14), delay_range = int2(2, 4), months = 5,
            subtype = EventSubtype.city_generic_trouble, city = "Kyrene", ok = 7,
            ok_reason = EventReason.incidentally, refused = 11, refused_reason = EventReason.direct_result, late = 11,
            late_reason = EventReason.in_spite_of)
        t.request(7, Resource.weapons, amount_range = int2(20, 24), delay = 2, months = 4,
            subtype = EventSubtype.city_generic_trouble, city = "Kyrene", ok = 11,
            ok_reason = EventReason.in_spite_of, refused = 11, refused_reason = EventReason.direct_result, late = 11,
            late_reason = EventReason.in_spite_of)
        t.message(8, EventSubtype.msg_distant_battle_lost, year = 3, month = Month.august, city = "Siwi Oasis",
            ok = 10, ok_reason = EventReason.direct_result)
        t.invasion(9, EventInvader.enemy, amount_range = int2(11, 14), delay = 1, months = 2, point = 1,
            target = EventAttack.food)
        t.city_status(10, EventSubtype.lost_trade_route, delay = 1, city = "Siwi Oasis")
        t.city_status(11, EventSubtype.lost_trade_route, delay = 1, city = "Kyrene", ok = 4)
        t.request(12, Resource.troops, amount_range = int2(10, 15), year = 2, month = Month.july, months = 10,
            subtype = EventSubtype.distant_battle, city = "Farafra Oasis", sender = EventSender.pharaoh, ok = 13,
            ok_reason = EventReason.direct_result, refused = 14, late = 15, late_reason = EventReason.in_spite_of,
            defeat = 16)
        t.reputation(13, amount_range = int2(12, 15), delay = 2, ok = 17, ok_reason = EventReason.incidentally)
        t.message(14, EventSubtype.msg_distant_battle_lost, delay = 3, city = "Farafra Oasis", ok = 16)
        t.reputation(15, amount_range = int2(6, 10), delay_range = int2(3, 5), ok = 18,
            ok_reason = EventReason.incidentally)
        t.city_status(16, EventSubtype.lost_trade_route, delay = 1, city = "Farafra Oasis")
        t.gift(17, Resource.luxury_goods, or_resources = [Resource.luxury_goods, Resource.weapons],
            amount_range = int2(8, 12), delay = 1, city = "Enkomi", sender = EventSender.pharaoh)
        t.gift(18, Resource.luxury_goods, or_resources = [Resource.luxury_goods, Resource.weapons],
            amount_range = int2(6, 9), delay = 1, city = "Enkomi", sender = EventSender.pharaoh)
        t.request(19, Resource.papyrus, or_resources = [Resource.chickpeas, Resource.pottery],
            amount_range = int2(6, 9), year_range = int2(7, 9), month = Month.april, months = 10, city = "Tyre",
            ok = 20, refused = 21, late = 22)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.gift(20, Resource.timber, or_resources = [Resource.luxury_goods, Resource.copper],
            amount_range = int2(5, 10), delay = 3, city = "Tyre", ok = 22)
        t.reputation(21, amount_range = int2(-9, -4), delay_range = int2(1, 3))
        t.reputation(22, amount_range = int2(4, 6), delay_range = int2(2, 4))
        t.request(23, Resource.grain, or_resources = [Resource.fish, Resource.grain], amount_range = int2(8, 12),
            year = 11, month = Month.september, months = 7, subtype = EventSubtype.famine, city = "Byblos", ok = 24,
            ok_reason = EventReason.direct_result, refused = 25, refused_reason = EventReason.direct_result,
            late = 26, late_reason = EventReason.in_spite_of)
        t.gift(24, Resource.luxury_goods, or_resources = [Resource.copper], amount_range = int2(7, 10), delay = 2,
            city = "Byblos")
        t.city_status(25, EventSubtype.lost_trade_route, delay = 2, city = "Byblos")
        t.gift(26, Resource.timber, or_resources = [Resource.copper], amount_range = int2(5, 8), delay = 3,
            city = "Byblos")
        t.request(27, Resource.troops, amount_range = int2(8, 14), year = 13, months = 5,
            subtype = EventSubtype.city_asks_for_troops, city = "Enkomi", sender = EventSender.pharaoh, ok = 13,
            ok_reason = EventReason.direct_result, refused = 28, refused_reason = EventReason.direct_result,
            late = 21, late_reason = EventReason.in_spite_of)
        t.reputation(28, amount_range = int2(-11, -7), delay = 1, ok = 29)
        t.invasion(29, EventInvader.pharaoh, amount_range = int2(12, 16), delay_range = int2(4, 6), months = 12,
            point = 2, target = EventAttack.best_buildings)
        t.request(30, Resource.papyrus, amount_range = int2(6, 8), year_range = int2(14, 18), recurring = true,
            months = 8, city = "Waset", ok = 31, refused = 21, late = 32)
        t.gift(31, Resource.barley, or_resources = [Resource.clay, Resource.pottery], amount_range = int2(8, 12),
            delay = 3, city = "Waset")
        t.gift(32, Resource.clay, or_resources = [Resource.barley, Resource.pottery], amount_range = int2(5, 7),
            delay = 5, city = "Waset")
        t.wages(33, amount_range = int2(2, 5), year_range = int2(13, 20), month = Month.may)
        t.request(34, Resource.bricks, amount_range = int2(16, 22), year_range = int2(18, 22), month = Month.march,
            months = 12, subtype = EventSubtype.construction_project, city = "Men-nefer",
            sender = EventSender.pharaoh, ok = 22, refused = 21, late = 35)
        t.reputation(35, 2, delay = 1)
        t.request(36, Resource.grain, or_resources = [Resource.chickpeas], amount_range = int2(6, 10),
            year_range = int2(23, 26), month = Month.november, months = 8, subtype = EventSubtype.famine,
            city = "Waset", ok = 31, refused = 21, late = 22)
        t.request(37, Resource.bricks, amount_range = int2(8, 10), year = 7, month = Month.november, months = 10,
            subtype = EventSubtype.construction_project, city = "Siwi Oasis", ok = 38,
            ok_reason = EventReason.direct_result, refused = 39, refused_reason = EventReason.no_cause, late = 38,
            late_reason = EventReason.in_spite_of)
        t.city_status(38, EventSubtype.new_trade_route, delay = 2, city = "Siwi Oasis")
        t.invasion(39, EventInvader.enemy, amount_range = int2(24, 28), delay_range = int2(9, 15), months = 6,
            point = 9, warships = 3)
    }
}
