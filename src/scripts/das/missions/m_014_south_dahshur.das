module m_014_south_dahshur

require mission_base

// Mission 14 — South Dahshur, "Snofru's Bent Pyramid". Rank 5 (Royal Mayor).
//
// - The original's four clay pit floods are dated year 24 and are left out.
// - The scenario enemy is Libyan, but no Libyan army is sent.
// - Seven links of the original's ladder of money requests are missing here (20 to 3, 21 to 4, 22 to 5, 3 and 6 to 7,
//   4 and 7 to 8), so requests 3, 5, 7 and 8 never come; 6 comes when 2 is late, 4 when 6 is met.
// - Tags: 1000 + i chained events and requests, 2000 + i calendar events, 3000 + i * 100 + year yearly events,
//   7000 + i Pharaoh's army; i is the event index of the original scenario.
[mission(id = 14)]
struct SouthDahshur : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "South Dahshur"
        m.map_file = "data/maps/m_014_south_dahshur.map"
        m.briefing_speech = "Voice/Mission/214_mission.mp3"
        m.victory_speech = "Voice/Mission/214_victory.mp3"
        m.next_mission = 15

        m.player_rank = 5
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(7000, 4700, 3500, 2300, 1900)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 3500
        m.goals.prosperity = 25
        m.goals.monuments = 21
        m.goals.kingdom = 50
        m.goals.housing_level = 19

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.mortuary,
            BuildingType.water_lift, BuildingType.irrigation_ditch, BuildingType.stonemasons_guild,
            BuildingType.carpenters_guild, BuildingType.bricklayers_guild, BuildingType.village_palace,
            BuildingType.hunting_lodge, BuildingType.work_camp, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.bricks_workshop, BuildingType.jewels_workshop, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.papyrus_workshop, BuildingType.weaver_workshop,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.temple_osiris, BuildingType.shrine_osiris,
            BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.grain_farm, BuildingType.figs_farm, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.clay_pit, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.small_bent_pyramid, BuildingType.medium_bent_pyramid, BuildingType.small_mastaba,
            BuildingType.medium_mastaba, BuildingType.library, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])
        m.burial_provisions.set([(Resource.granite, 32)])

        m.entry_point = int2(41, 28)
        m.exit_point = int2(116, 93)
        m.river_entry_point = int2(123, 84)
        m.river_exit_point = int2(126, 80)
        m.disembark_points.set([(81, 34)])
        m.invasion_points_land.set([(43, 54)])
        m.invasion_points_sea.set([(28, 17)])
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Dahshur", kind = EmpireCity.ours, idx = 4, pos = int2(568, 521),
            produces = [Resource.grain, Resource.barley, Resource.limestone],
            buys = [(Resource.bricks, NO_LIMIT), (Resource.gems, NO_LIMIT), (Resource.limestone, NO_LIMIT),
                (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian_trading, idx = 13, pos = int2(611, 1358),
            route = 1, cost_to_open = 900, sells = [(Resource.luxury_goods, 1500), (Resource.timber, 4000)],
            buys = [(Resource.pottery, 1500), (Resource.beer, 1500), (Resource.linen, 1500),
                (Resource.papyrus, 1500), (Resource.copper, 1500)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(869, 1150), route = 2,
            cost_to_open = 650, by_sea = true,
            sells = [(Resource.grain, 1500), (Resource.flax, 2500), (Resource.linen, 1500), (Resource.gems, 2500),
                (Resource.granite, 2500)], buys = [(Resource.pottery, 1500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(572, 592), route = 3,
            cost_to_open = 300, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.clay, 2500), (Resource.timber, 1500), (Resource.reeds, 2500),
                (Resource.papyrus, 1500), (Resource.stone, 4000)],
            buys = [(Resource.barley, 1500), (Resource.beer, 1500), (Resource.linen, 2500),
                (Resource.limestone, 4000)])
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(801, 552),
            route = 4, cost_to_open = 800,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 1500), (Resource.copper, 2500)],
            buys = [(Resource.grain, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 9, pos = int2(524, 469), route = 5)
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian, idx = 1, pos = int2(372, 654))
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 2, pos = int2(766, 1345))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 3, pos = int2(891, 68))
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign, idx = 5, pos = int2(679, 49))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 6, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 7, pos = int2(22, 341))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 11, pos = int2(797, 1011))
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 12, pos = int2(523, 539))

        m.routes.add(route = 1, points = [
            (579, 566), (551, 596), (510, 624), (422, 670), (410, 687), (401, 705), (393, 753), (387, 912),
            (406, 1062), (467, 1212), (623, 1377)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (884, 1160), (888, 1138), (878, 1114), (882, 1099), (877, 1091), (876, 1063), (865, 1050), (864, 1035),
            (853, 1025), (843, 1018), (834, 1013), (826, 1001), (816, 991), (815, 983), (819, 970), (817, 962),
            (828, 942), (824, 924), (812, 908), (800, 919), (785, 930), (772, 935), (758, 924), (757, 913),
            (746, 916), (723, 900), (719, 888), (701, 884), (677, 859), (671, 851), (652, 838), (651, 830),
            (641, 821), (631, 821), (627, 817), (613, 812), (596, 795), (596, 777), (584, 759), (585, 749),
            (582, 736), (570, 730), (565, 720), (571, 709), (570, 677), (571, 667), (583, 644), (584, 632),
            (593, 589), (591, 555)
        ])
        m.routes.add(route = 3, by_sea = true, points = [(596, 597), (597, 581), (596, 560)])
        m.routes.add(route = 4, points = [
            (805, 566), (773, 560), (759, 558), (746, 550), (739, 541), (721, 503), (704, 490), (689, 490),
            (658, 511), (647, 524), (631, 533), (611, 545)
        ])
        m.routes.add(route = 5, deviation = 60, points = [(568, 521), (524, 469)])

        m.ornaments.add(pos = int2(497, 486), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(500, 538), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(562, 577), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(715, 919), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(837, 1089), image = "pharaoh_general/empire_bits_00119")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_south_dahshur"
        t.image_packs.set([Pack.mastaba, Pack.bent_pyramid, Pack.enemy_libian, Pack.enemy_egyptian])
        t.empire_map = 13
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.libian

        t.invasion(0, EventInvader.pharaoh, 49, tag = 7037, by_favour = true, amount_range = int2(40, 50),
            months = 6, point = 1, ok = 1, ok_reason = EventReason.specific)
        t.invasion(1, EventInvader.pharaoh, 21, tag = 7038, amount_range = int2(20, 30), point = 9)

        t.chained_group("grain_kr_leaves_wired")
        t.chained.reputation(1017, 8)
        t.chained.reputation(1018, -8)
        t.chained.reputation(1019, -4)

        t.chained_group("limestone_gift_leaves_wired")
        t.chained.reputation(1014, 8, ok = 1034)
        t.chained.reputation(1015, -15, ok = 1035)
        t.chained.reputation(1016, -5, ok = 1036)
        t.chained.gift(1034, Resource.stone, 64, city = "Meidum")
        t.chained.demand_falls(1035, Resource.stone, city = "Meidum")
        t.chained.gift(1036, Resource.stone, 32, city = "Meidum")

        t.chained_group("oil_ladder_leaves_wired")
        t.chained.reputation(1020, 6)
        t.chained.reputation(1021, 10)
        t.chained.reputation(1022, 12)
        t.chained.reputation(1023, 16, ok = 1028)
        t.chained.reputation(1024, -20, ok = 1028)
        t.chained.reputation(1025, -15, ok = 1028)
        t.chained.reputation(1026, -10, ok = 1028)
        t.chained.reputation(1027, -5, ok = 1028)
        t.chained.city_status(1028, EventSubtype.city_under_siege, months = 2, city = "Serabit Khadim", ok = 1029)
        t.chained.city_status(1029, EventSubtype.city_fell_to_enemy, city = "Serabit Khadim", ok = 1030)
        t.chained.price(1030, Resource.copper, 100, ok = 1031)
        t.chained.price(1031, Resource.gems, 87, ok = 1032)
        t.chained.demand_falls(1032, Resource.copper, city = "Serabit Khadim", ok = 1033)
        t.chained.demand_falls(1033, Resource.gems, city = "Serabit Khadim")
        t.chained.request(1003, Resource.deben, 1000, months = 12, city = "Serabit Khadim",
            sender = EventSender.city, ok = 1021, refused = 1025)
        t.chained.request(1004, Resource.deben, 2000, months = 12, city = "Serabit Khadim",
            sender = EventSender.city, ok = 1022, refused = 1026)
        t.chained.request(1005, Resource.deben, 4000, months = 12, city = "Serabit Khadim",
            sender = EventSender.city, ok = 1023, refused = 1027, late = 1028)
        t.chained.request(1006, Resource.deben, 2000, months = 12, city = "Serabit Khadim",
            sender = EventSender.city, ok = 1004, refused = 1025)
        t.chained.request(1007, Resource.deben, 4000, months = 12, city = "Serabit Khadim",
            sender = EventSender.city, ok = 1005, refused = 1026)
        t.chained.request(1008, Resource.deben, 8000, months = 12, city = "Serabit Khadim",
            sender = EventSender.city, ok = 1023, refused = 1027, late = 1028)

        t.calendar.request(2002, Resource.deben, 500, year = 1, month = Month.july, or_later = true, months = 12,
            city = "Serabit Khadim", sender = EventSender.city, ok = 1020, refused = 1024, late = 1006,
            done = "event2_oil_done")
        t.calendar.request(3900, Resource.grain, 10, year = 2, month = Month.november, every_year = true,
            or_later = true, months = 24, city = "Men-nefer", sender = EventSender.pharaoh, ok = 1017,
            refused = 1018, late = 1019, gate = "grain_recurring", done = "event9_grain_last_year")
        t.calendar.request(2010, Resource.limestone, 32, year = 4, month = Month.september, or_later = true,
            months = 24, subtype = EventSubtype.construction_project, city = "Meidum", sender = EventSender.city,
            ok = 1014, refused = 1015, late = 1016, done = "event10_limestone_done")
        t.calendar.wages(4100, -1, year = 5, month = Month.january, every_year = true, or_later = true,
            done = "event11_wage_decrease_last_year")
    }
}
