module m_015_north_dahshur

require mission_base

// Mission 15 — North Dahshur, "The True Pyramid". Rank 6 (Royal Governor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The original dates the clay pit floods, rows 0 and 1, at year 24; here they come every year (on_due). A flood
//   hits the given percent of the clay pits.
// - The two Libyan raids 8 and 9 bring each other without end, as in the original.
// - The map has no invasion points, so raids come in by the map exit.
// - Tags of the clay pit floods: 4000 + year * 20 + wave * 10 + n.
[mission(id = 15)]
struct NorthDahshur : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "North Dahshur"
        m.map_file = "data/maps/m_015_north_dahshur.map"
        m.briefing_speech = "Voice/Mission/215_mission.mp3"
        m.victory_speech = "Voice/Mission/215_victory.mp3"

        m.choice_title = int2(144, 37)
        m.choice.add(id = 16, name = "Iunet", tooltip = int2(144, 38), pos = int2(620, 420))
        m.choice.add(id = 17, name = "On", tooltip = int2(144, 39), pos = int2(640, 480))

        m.player_rank = 6
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(8000, 5300, 4000, 2700, 2100)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 3000
        m.goals.culture = 20
        m.goals.prosperity = 30
        m.goals.monuments = 32
        m.goals.kingdom = 55
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.village_palace, BuildingType.hunting_lodge, BuildingType.work_camp,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.bricks_workshop, BuildingType.jewels_workshop,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.papyrus_workshop,
            BuildingType.weaver_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.temple_seth, BuildingType.shrine_seth, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.figs_farm,
            BuildingType.henna_farm, BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.clay_pit,
            BuildingType.wood_cutters, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.small_stepped_pyramid, BuildingType.medium_stepped_pyramid, BuildingType.large_pyramid,
            BuildingType.small_mastaba, BuildingType.medium_mastaba, BuildingType.library,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])

        m.entry_point = int2(53, 16)
        m.exit_point = int2(96, 113)
        m.river_entry_point = int2(120, 87)
        m.river_exit_point = int2(89, 21)
        m.disembark_points.set([(-1, -1), (-1, -1), (87, 36)])
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Dahshur", kind = EmpireCity.ours, idx = 4, pos = int2(568, 521),
            produces = [Resource.grain, Resource.barley, Resource.limestone],
            buys = [(Resource.bricks, NO_LIMIT), (Resource.gems, NO_LIMIT), (Resource.limestone, NO_LIMIT),
                (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian_trading, idx = 13, pos = int2(608, 1355),
            route = 1, cost_to_open = 1500, sells = [(Resource.luxury_goods, 2500), (Resource.timber, 1500)],
            buys = [(Resource.pottery, 2500), (Resource.beer, 1500), (Resource.linen, 1500),
                (Resource.papyrus, 1500), (Resource.copper, 2500)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 2,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.flax, 1500), (Resource.linen, 1500), (Resource.gems, 2500)],
            buys = [(Resource.clay, 1500), (Resource.bricks, 2500), (Resource.pottery, 2500),
                (Resource.papyrus, 1500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(891, 68), route = 3,
            cost_to_open = 1200, by_sea = true,
            sells = [(Resource.luxury_goods, 1500), (Resource.timber, 4000), (Resource.copper, 1500)],
            buys = [(Resource.gems, 1500), (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(572, 592), route = 4,
            cost_to_open = 300, by_sea = true,
            sells = [(Resource.grain, 1500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.timber, 1500), (Resource.reeds, 1500), (Resource.papyrus, 1500), (Resource.stone, 4000)],
            buys = [(Resource.barley, 4000), (Resource.beer, 2500), (Resource.linen, 1500),
                (Resource.limestone, 4000)])
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(801, 552),
            route = 5, cost_to_open = 600,
            sells = [(Resource.gems, 1500), (Resource.luxury_goods, 1500), (Resource.copper, 1500)],
            buys = [(Resource.grain, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 9, pos = int2(558, 463), route = 6)
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign, idx = 1, pos = int2(372, 654))
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 2, pos = int2(766, 1345))
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign, idx = 5, pos = int2(679, 49))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 6, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 7, pos = int2(22, 341))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 11, pos = int2(797, 1011))
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 12, pos = int2(523, 539))

        m.routes.add(route = 1, points = [
            (619, 1375), (490, 1238), (399, 1120), (365, 1046), (339, 899), (337, 830), (353, 741), (376, 728),
            (409, 677), (518, 604), (553, 585), (565, 576), (578, 555)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (885, 1162), (882, 1155), (885, 1138), (878, 1109), (882, 1098), (877, 1091), (879, 1076), (875, 1059),
            (864, 1050), (864, 1034), (848, 1020), (835, 1015), (824, 997), (815, 992), (814, 987), (818, 972),
            (816, 960), (828, 945), (819, 914), (812, 905), (801, 920), (788, 922), (774, 935), (759, 923),
            (757, 914), (743, 919), (720, 897), (720, 888), (704, 884), (676, 863), (676, 853), (655, 840),
            (655, 836), (639, 824), (631, 824), (624, 815), (612, 813), (596, 794), (596, 776), (584, 761),
            (584, 737), (570, 728), (565, 720), (571, 710), (571, 685), (572, 663), (583, 650), (592, 589),
            (591, 557)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (888, 93), (867, 117), (869, 139), (855, 205), (843, 286), (832, 305), (804, 319), (776, 338),
            (725, 341), (697, 358), (680, 363), (668, 364), (642, 356), (623, 378), (613, 388), (602, 397),
            (589, 400), (589, 417), (586, 421), (580, 429), (573, 432), (568, 441), (563, 462), (582, 539)
        ])
        m.routes.add(route = 4, by_sea = true, points = [(600, 605), (594, 550)])
        m.routes.add(route = 5, points = [
            (804, 554), (777, 527), (738, 501), (707, 492), (682, 499), (652, 509), (605, 533)
        ])
        m.routes.add(route = 6, points = [(597, 536), (588, 497)])

        m.ornaments.add(pos = int2(525, 494), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(503, 535), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(563, 575), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(730, 921), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(842, 1094), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(783, 1328), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(619, 553), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_north_dahshur"
        t.image_packs.set([
            Pack.enemy_libian, Pack.enemy_egyptian, Pack.mastaba, Pack.stepped_pyramid, Pack.pyramid
        ])
        t.empire_map = 14
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.libian

        t.request(2, Resource.grain, or_resources = [Resource.straw, Resource.barley], amount_range = int2(8, 16),
            year_range = int2(2, 5), recurring = true, months = 18, city = "Men-nefer", sender = EventSender.pharaoh,
            ok = 20, refused = 21, late = 22)
        t.gift(3, Resource.stone, 48, year_range = int2(12, 14), month = Month.april, recurring = true,
            city = "Meidum", ok = 4)
        t.request(4, Resource.limestone, 24, delay = 1, months = 24, subtype = EventSubtype.construction_project,
            city = "Meidum", ok = 17, refused = 18, late = 19)
        t.request(5, Resource.grain, amount_range = int2(16, 24), year = 17, month = Month.may, recurring = true,
            months = 18, subtype = EventSubtype.famine, city = "Selima Oasis", ok = 25, refused = 26, late = 27)
        t.invasion(6, EventInvader.beduins, amount_range = int2(8, 12), year_range = int2(4, 8),
            month = Month.september, recurring = true, months = 2, point = 2, point_range = int2(1, 3))
        t.invasion(7, EventInvader.enemy, amount_range = int2(3, 6), year = 3, month = Month.december, months = 18,
            point = 1, point_range = int2(1, 2), target = EventAttack.food, ok = 8)
        t.invasion(8, EventInvader.enemy, amount_range = int2(4, 8), delay_range = int2(36, 54), months = 24,
            point = 1, point_range = int2(1, 2), target = EventAttack.best_buildings, ok = 9)
        t.invasion(9, EventInvader.enemy, amount_range = int2(6, 10), delay_range = int2(40, 60), months = 24,
            point = 1, point_range = int2(1, 2), target = EventAttack.food, ok = 8)
        t.invasion(10, EventInvader.enemy, amount_range = int2(6, 12), year = 20, month = Month.august, months = 24,
            point = 1, point_range = int2(1, 2), target = EventAttack.vaults)
        t.request(11, Resource.troops, amount_range = int2(8, 16), year = 24, month = Month.february, months = 24,
            subtype = EventSubtype.distant_battle, sender = EventSender.pharaoh, ok = 12, refused = 13, late = 14,
            defeat = 15)
        t.message(12, EventSubtype.msg_battle_won, delay = 2, ok = 16)
        t.reputation(13, -40, ok = 30)
        t.reputation(14, -20, delay = 1, ok = 30)
        t.message(15, EventSubtype.msg_distant_battle_lost, delay = 2)
        t.reputation(16, 25)
        t.reputation(17, 6, delay = 1)
        t.reputation(18, -12, delay = 1, ok = 24)
        t.reputation(19, -1, delay = 1)
        t.reputation(20, 5, delay = 1, ok = 23)
        t.reputation(21, -10, delay = 1)
        t.gift(22, Resource.stone, 24, delay = 2, city = "Meidum", sender = EventSender.pharaoh)
        t.gift(23, Resource.stone, 48, city = "Meidum", sender = EventSender.pharaoh)
        t.demand_falls(24, Resource.stone, city = "Meidum")
        t.reputation(25, 3, delay = 2, ok = 28)
        t.reputation(26, -15, delay = 2, ok = 29)
        t.reputation(27, -5, delay = 2)
        t.gift(28, Resource.copper, 24, city = "Selima Oasis")
        t.city_status(29, EventSubtype.lost_trade_route, city = "Selima Oasis")
        t.invasion(30, EventInvader.enemy, amount_range = int2(10, 16), delay = 36, months = 30, point = 1,
            point_range = int2(1, 2), target = EventAttack.best_buildings)
        t.invasion(31, EventInvader.pharaoh, amount_range = int2(60, 80), by_favour = true, months = 2, point = 4,
            point_range = int2(1, 8))

        t.chained.event(1000, EventType.clay_pit_flood, amount = 8)
        t.chained.event(1001, EventType.clay_pit_flood, amount = 8)
        t.calendar.due(4000, year = 1, month = Month.january, every_year = true, done = "clay_pit_flood_last_year")
    }

    function on_due(tag : int) {
        self.flood_clay_pits(tag - 4000)
    }

    function flood_clay_pits(year : int) {
        for (wave in 0..2) {
            let flood & = unsafe(plan.chained[wave])
            let pits = city_count_total_buildings(int(BuildingType.clay_pit))
            for (i in 0..(pits * flood.amount + 99) / 100) {
                self.run_event(flood, 4000 + year * 20 + wave * 10 + i)
            }
        }
    }
}
