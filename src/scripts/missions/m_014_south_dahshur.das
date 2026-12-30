module m_014_south_dahshur

require mission_base

// Mission 14 — South Dahshur, "Snofru's Bent Pyramid". Rank 5 (Royal Mayor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The scenario enemy is Libyan, but no Libyan army is sent.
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
            BuildingType.limestone_quarry, BuildingType.clay_pit, BuildingType.dock, BuildingType.low_bridge,
            BuildingType.ferry, BuildingType.small_bent_pyramid, BuildingType.medium_bent_pyramid,
            BuildingType.small_mastaba, BuildingType.medium_mastaba, BuildingType.library,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school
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

        self.events_0_to_19(t)
        self.events_20_to_38(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.event(0, EventType.clay_pit_flood, delay = 24, amount_range = int2(5, 10))
        t.event(1, EventType.clay_pit_flood, year = 24, amount_range = int2(5, 10))
        t.request(2, Resource.deben, 500, year = 1, month = Month.july, months = 12, city = "Serabit Khadim", ok = 20,
            refused = 24, late = 6)
        t.request(3, Resource.deben, 1000, delay = 24, months = 12, city = "Serabit Khadim", ok = 21, refused = 25,
            late = 7)
        t.request(4, Resource.deben, 2000, delay = 24, months = 12, city = "Serabit Khadim", ok = 22, refused = 26,
            late = 8)
        t.request(5, Resource.deben, 4000, delay = 24, months = 12, city = "Serabit Khadim", ok = 23, refused = 27,
            late = 28)
        t.request(6, Resource.deben, 2000, delay_range = int2(12, 18), months = 12, city = "Serabit Khadim", ok = 4,
            refused = 25, late = 7)
        t.request(7, Resource.deben, 4000, delay_range = int2(12, 18), months = 12, city = "Serabit Khadim", ok = 5,
            refused = 26, late = 8)
        t.request(8, Resource.deben, 8000, delay_range = int2(12, 18), months = 12, city = "Serabit Khadim", ok = 23,
            refused = 27, late = 28)
        t.request(9, Resource.grain, or_resources = [Resource.beer, Resource.barley], amount_range = int2(8, 12),
            year_range = int2(2, 4), month = Month.november, recurring = true, months = 24, city = "Men-nefer",
            sender = EventSender.pharaoh, ok = 17, refused = 18, late = 19)
        t.request(10, Resource.limestone, 32, year = 4, month = Month.september, months = 24,
            subtype = EventSubtype.construction_project, city = "Meidum", ok = 14, refused = 15, late = 16)
        t.wages(11, -1, year_range = int2(3, 6), recurring = true)
        t.event(12, EventType.clay_pit_flood, delay = 24, amount_range = int2(5, 10))
        t.event(13, EventType.clay_pit_flood, delay = 24, amount_range = int2(5, 10))
        t.reputation(14, 8, delay = 2, ok = 34)
        t.reputation(15, -15, delay = 2, ok = 35)
        t.reputation(16, -5, delay = 2, ok = 36)
        t.reputation(17, 8, delay = 1)
        t.reputation(18, -8, delay = 2)
        t.reputation(19, -4, delay = 1)
    }

    function events_20_to_38(var t : mission_timeline_t) {
        t.reputation(20, 6, delay = 1, ok = 3)
        t.reputation(21, 10, delay = 1, ok = 4)
        t.reputation(22, 12, delay = 1, ok = 5)
        t.reputation(23, 16, delay = 1, ok = 28)
        t.reputation(24, -20, delay = 1, ok = 28)
        t.reputation(25, -15, delay = 1, ok = 28)
        t.reputation(26, -10, delay = 1, ok = 28)
        t.reputation(27, -5, delay = 1, ok = 28)
        t.city_status(28, EventSubtype.city_under_siege, delay = 4, months = 2, city = "Serabit Khadim", ok = 29)
        t.city_status(29, EventSubtype.city_fell_to_enemy, delay = 12, city = "Serabit Khadim", ok = 30)
        t.price(30, Resource.copper, amount_range = int2(100, 140), ok = 31)
        t.price(31, Resource.gems, amount_range = int2(80, 100), ok = 32)
        t.demand_falls(32, Resource.copper, city = "Serabit Khadim", ok = 33)
        t.demand_falls(33, Resource.gems, city = "Serabit Khadim")
        t.gift(34, Resource.stone, 64, city = "Meidum", late = 0)
        t.demand_falls(35, Resource.stone, city = "Meidum")
        t.gift(36, Resource.stone, 32, city = "Meidum", late = 0)
        t.invasion(37, EventInvader.pharaoh, amount_range = int2(40, 50), by_favour = true, months = 6, point = 1,
            ok = 38, ok_reason = EventReason.specific)
        t.invasion(38, EventInvader.pharaoh, amount_range = int2(20, 30), point = 9)
    }
}
