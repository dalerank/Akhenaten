module m_045_pi_yer

require mission_base

// Mission 45 — Pi-Yer, "The Sea People Land". Rank 4 (Royal Judge).
//
// - The original allows almost no buildings; the list follows the briefing (warships, copper and timber imports).
// - Only the answers to requests send raids, the delays are those of the original. Point 9 is the first sea point.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 3000 + i * 100 + year yearly
//   requests; i and the raid ids are event indices of the original scenario.
// - In the original 1006 goes on to 1007 and 1011, 1007 to 1011, 1013 to 1017, 1014 to 1016, 1015 to 1018 and 1020 to
//   1022; here these links have never worked.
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

        t.empty_event_list = true

        t.chained_group("chain_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.gift_from_pharaoh, resource = Resource.weapons, amount = 6,
            months = 12)
        t.chained.add(tag = 1002, event = EventType.price_increase, resource = Resource.luxury_goods, amount = 5,
            months = 12)
        t.chained.add(tag = 1003, event = EventType.gift_from_pharaoh, resource = Resource.timber, amount = 3,
            months = 12)
        t.chained.add(tag = 1006, event = EventType.request, resource = Resource.weapons, amount = 9, months = 5,
            subtype = EventSubtype.city_generic_trouble, city = "Kyrene", sender = EventSender.city,
            ok_reason = EventReason.incidentally, refused_reason = EventReason.direct_result,
            late_reason = EventReason.in_spite_of)
        t.chained.add(tag = 1007, event = EventType.request, resource = Resource.weapons, amount = 23, months = 4,
            subtype = EventSubtype.city_generic_trouble, city = "Gaza", sender = EventSender.city,
            ok_reason = EventReason.in_spite_of, refused_reason = EventReason.direct_result,
            late_reason = EventReason.in_spite_of)
        t.chained.add(tag = 1011, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.lost_trade_route, city = "Farafra Oasis")
        t.chained.add(tag = 1010, event = EventType.city_status_change, amount = 8, months = 9,
            subtype = EventSubtype.lost_trade_route, city = "Kyrene")
        t.chained.add(tag = 1013, event = EventType.reputation_increase, amount = 14, months = 12)
        t.chained.add(tag = 1017, event = EventType.gift_from_pharaoh, resource = Resource.weapons, amount = 11,
            months = 12)
        t.chained.add(tag = 1014, event = EventType.message, amount = 6, months = 12,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Gaza")
        t.chained.add(tag = 1015, event = EventType.reputation_increase, amount = 9, months = 12)
        t.chained.add(tag = 1018, event = EventType.gift_from_pharaoh, resource = Resource.luxury_goods, amount = 7,
            months = 12)
        t.chained.add(tag = 1016, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.lost_trade_route, city = "Jericho")
        t.chained.add(tag = 1020, event = EventType.gift_from_pharaoh, resource = Resource.timber, amount = 9,
            months = 12)
        t.chained.add(tag = 1021, event = EventType.reputation_decrease, amount = 7, months = 12)
        t.chained.add(tag = 1022, event = EventType.reputation_increase, amount = 5, months = 12)
        t.chained.add(tag = 1024, event = EventType.gift_from_pharaoh, resource = Resource.copper, amount = 9,
            months = 12)
        t.chained.add(tag = 1025, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.lost_trade_route, city = "Kyrene")
        t.chained.add(tag = 1026, event = EventType.gift_from_pharaoh, resource = Resource.timber, amount = 7,
            months = 12)
        t.chained.add(tag = 1028, event = EventType.reputation_decrease, amount = 10, months = 12)
        t.chained.add(tag = 1031, event = EventType.gift_from_pharaoh, resource = Resource.pottery, amount = 11,
            months = 12)
        t.chained.add(tag = 1032, event = EventType.gift_from_pharaoh, resource = Resource.pottery, amount = 5,
            months = 12)
        t.chained.add(tag = 1035, event = EventType.reputation_increase, amount = 2, months = 12)
        t.chained.add(tag = 1038, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.new_trade_route, city = "Kyrene")

        t.gates.add(name = "chickpeas_recurring", resource = Resource.chickpeas)
        t.gates.add(name = "papyrus_recurring", resource = Resource.papyrus)

        t.calendar.add(tag = 3000, event = EventType.request, year = 3, month = Month.march, every_year = true,
            resource = Resource.chickpeas, amount = 6, months = 10, city = "Farafra Oasis",
            sender = EventSender.city, ok = 1001, refused = 1002, late = 1003, gate = "chickpeas_recurring",
            done = "event0_chickpeas_last_year")
        t.calendar.add(tag = 2005, event = EventType.request, year = 1, month = Month.march, or_later = true,
            resource = Resource.copper, amount = 9, months = 7, subtype = EventSubtype.city_generic_trouble,
            city = "Gaza", sender = EventSender.city, ok = 1006, ok_reason = EventReason.direct_result,
            refused = 1011, refused_reason = EventReason.direct_result, late = 1006,
            late_reason = EventReason.no_cause, done = "event5_copper_done")
        t.calendar.add(tag = 2008, event = EventType.message, year = 3, month = Month.august, or_later = true,
            amount = 8, months = 12, subtype = EventSubtype.msg_distant_battle_lost, city = "Farafra Oasis",
            ok = 1010, ok_reason = EventReason.direct_result, done = "event8_message_done")
        t.calendar.add(tag = 2012, event = EventType.request, year = 2, month = Month.july, or_later = true,
            resource = Resource.troops, amount = 11, months = 10, subtype = EventSubtype.distant_battle,
            city = "Men-nefer", sender = EventSender.pharaoh, ok = 1013, refused = 1014, late = 1015, defeat = 1016,
            done = "event12_troops_done")
        t.calendar.add(tag = 2019, event = EventType.request, year = 8, month = Month.april, or_later = true,
            resource = Resource.papyrus, amount = 8, months = 10, city = "Jericho", sender = EventSender.city,
            ok = 1020, refused = 1021, late = 1022, done = "event19_papyrus_done")
        t.calendar.add(tag = 2023, event = EventType.request, year = 11, month = Month.september, or_later = true,
            resource = Resource.grain, amount = 11, months = 7, subtype = EventSubtype.famine, city = "Gaza",
            sender = EventSender.city, ok = 1024, refused = 1025, late = 1026, done = "event23_grain_done")
        t.calendar.add(tag = 2027, event = EventType.request, year = 13, month = Month.january, or_later = true,
            resource = Resource.troops, amount = 12, months = 5, subtype = EventSubtype.city_asks_for_troops,
            city = "Gaza", sender = EventSender.pharaoh, ok = 1013, refused = 1028, late = 1021,
            late_reason = EventReason.in_spite_of, done = "event27_troops_done")
        t.calendar.add(tag = 6000, event = EventType.request, year = 14, month = Month.january, every_year = true,
            resource = Resource.papyrus, amount = 6, months = 8, city = "Men-nefer", sender = EventSender.city,
            ok = 1031, refused = 1021, late = 1032, gate = "papyrus_recurring", done = "event30_papyrus_last_year")
        t.calendar.add(tag = 2033, event = EventType.wage_increase, year = 15, month = Month.may, or_later = true,
            amount = 3, done = "event33_wage_done")
        t.calendar.add(tag = 2034, event = EventType.request, year = 21, month = Month.march, or_later = true,
            resource = Resource.bricks, amount = 19, months = 12, subtype = EventSubtype.construction_project,
            city = "Men-nefer", sender = EventSender.pharaoh, ok = 1022, refused = 1021, late = 1035,
            done = "event34_bricks_done")
        t.calendar.add(tag = 2036, event = EventType.request, year = 24, month = Month.november, or_later = true,
            resource = Resource.grain, amount = 9, months = 8, subtype = EventSubtype.famine,
            city = "Farafra Oasis", sender = EventSender.city, ok = 1031, refused = 1021, late = 1022,
            done = "event36_grain_done")
        t.calendar.add(tag = 2037, event = EventType.request, year = 7, month = Month.november, or_later = true,
            resource = Resource.bricks, amount = 8, months = 10, subtype = EventSubtype.construction_project,
            city = "Farafra Oasis", sender = EventSender.city, ok = 1038,
            refused_reason = EventReason.no_cause, late = 1038, late_reason = EventReason.in_spite_of,
            done = "event37_bricks_done")

        t.raids.add(key = "i4", id = 4, size = 17, months = 8, point = 9, target = EventAttack.best_buildings,
            warships = 3, next = "i9", next_delay = 1)
        t.raids.add(key = "i9", id = 9, size = 13, months = 2, point = 1, target = EventAttack.food)
        t.raids.add(key = "i29", id = 29, invader = EventInvader.pharaoh, size = 12, months = 12, point = 2,
            target = EventAttack.best_buildings)
        t.raids.add(key = "i39", id = 39, size = 27, months = 6, point = 9, warships = 3)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        let refused = outcome == RequestOutcome.refused
        if (tag == 2005 && refused || tag == 1006 && outcome != RequestOutcome.ok || tag == 1007) {
            self.schedule_raid("i4", 1, 1011)
        } elif (tag == 2027 && refused) {
            self.schedule_raid("i29", 4, 1028)
        } elif (tag == 2037 && refused) {
            self.schedule_raid("i39", 11)
        }
    }
}
