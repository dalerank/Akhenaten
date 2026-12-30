module m_013_buhen

require mission_base

// Mission 13 — Buhen, "Expansion to Nubia". Rank 5 (Royal Mayor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The map has no invasion points, so raids come in by the map exit.
// - Sending the troops starts a distant battle; refusing or arriving late skips it.
[mission(id = 13)]
struct Buhen : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Buhen"
        m.map_file = "data/maps/m_013_buhen.map"
        m.briefing_speech = "Voice/Mission/213_mission.mp3"
        m.victory_speech = "Voice/Mission/213_victory.mp3"
        m.next_mission = 15

        m.player_rank = 5
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(10000, 6700, 5000, 3300, 2700)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 3000
        m.goals.culture = 25
        m.goals.prosperity = 25
        m.goals.monuments = 6
        m.goals.kingdom = 75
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
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright,
            BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.grain_farm, BuildingType.figs_farm, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.clay_pit, BuildingType.dock, BuildingType.low_bridge,
            BuildingType.ferry, BuildingType.small_obelisk, BuildingType.library, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])

        m.entry_point = int2(22, 33)
        m.exit_point = int2(43, 12)
        m.river_entry_point = int2(56, 3)
        m.river_exit_point = int2(57, 3)
        m.disembark_points.set([(-1, -1), (-1, -1), (71, 49)])
        m.prey.add(tile = int2(76, 29))
        m.prey.add(tile = int2(93, 53))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Buhen", kind = EmpireCity.ours, idx = 2, pos = int2(766, 1345),
            produces = [Resource.chickpeas, Resource.gamemeat, Resource.barley, Resource.limestone],
            buys = [(Resource.timber, NO_LIMIT), (Resource.granite, NO_LIMIT), (Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(860, 1161), route = 3,
            cost_to_open = 600,
            sells = [(Resource.grain, 2500), (Resource.straw, 2500), (Resource.flax, 1500), (Resource.linen, 2500),
                (Resource.gems, 1500), (Resource.granite, 1500)],
            buys = [(Resource.pottery, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian_trading, idx = 13, pos = int2(609, 1358),
            route = 2, cost_to_open = 300, sells = [(Resource.luxury_goods, 1500), (Resource.timber, 2500)],
            buys = [(Resource.pottery, 1500), (Resource.beer, 1500), (Resource.linen, 1500),
                (Resource.papyrus, 1500), (Resource.copper, 2500)])
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(564, 582), route = 4,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.clay, 2500), (Resource.pottery, 1500),
                (Resource.timber, 1500), (Resource.reeds, 2500), (Resource.papyrus, 1500)],
            buys = [(Resource.barley, 1500), (Resource.beer, 4000), (Resource.linen, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 9, pos = int2(545, 487),
            route = 1, cost_to_open = 800, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 4000)],
            buys = [(Resource.bricks, 1500), (Resource.barley, 1500), (Resource.beer, 2500)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 5, pos = int2(679, 49), route = 5,
            cost_to_open = 1580, by_sea = true, sells = [(Resource.fish, 1500), (Resource.copper, 1500)],
            buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(801, 552),
            route = 6, cost_to_open = 1250,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 1500), (Resource.copper, 1500)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian, idx = 1, pos = int2(836, 1069))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 3, pos = int2(891, 68))
        m.cities.add(name = "Dahshur", kind = EmpireCity.egyptian, idx = 4, pos = int2(591, 550), route = 7)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 6, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 7, pos = int2(22, 341))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 11, pos = int2(797, 1011))
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 12, pos = int2(523, 539))

        m.routes.add(route = 1, by_sea = true, points = [
            (582, 536), (591, 551), (598, 606), (575, 664), (568, 726), (598, 799), (776, 934), (815, 913),
            (830, 943), (813, 987), (857, 1033), (867, 1052), (880, 1093), (899, 1244), (878, 1300), (865, 1322),
            (845, 1305), (801, 1352)
        ])
        m.routes.add(route = 2, points = [(621, 1379), (661, 1364), (690, 1357), (746, 1359), (769, 1362)])
        m.routes.add(route = 3, points = [
            (793, 1357), (784, 1346), (798, 1328), (805, 1297), (834, 1255), (846, 1232), (868, 1186)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (795, 1350), (846, 1300), (865, 1320), (879, 1303), (881, 1279), (899, 1246), (908, 1232), (895, 1208),
            (892, 1182), (883, 1099), (877, 1063), (863, 1036), (817, 995), (827, 941), (806, 914), (793, 921),
            (778, 930), (775, 936), (603, 792), (576, 729), (575, 701), (583, 658), (588, 634), (584, 598)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (706, 66), (749, 81), (769, 95), (807, 123), (850, 154), (856, 165), (858, 191), (848, 240), (842, 278),
            (820, 303), (771, 329), (703, 351), (676, 357), (654, 354), (605, 332), (586, 334), (571, 365),
            (561, 380), (564, 390), (558, 404), (556, 420), (567, 437), (560, 484), (591, 549), (598, 590),
            (576, 667), (569, 700), (568, 710), (571, 728), (603, 798), (775, 934), (814, 911), (827, 945),
            (824, 987), (867, 1050), (881, 1093), (898, 1186), (901, 1246), (875, 1305), (863, 1321), (846, 1304),
            (819, 1324), (802, 1365)
        ])
        m.routes.add(route = 6, points = [
            (816, 565), (760, 549), (739, 532), (719, 502), (709, 495), (693, 491), (683, 499), (673, 525),
            (682, 573), (751, 734), (788, 858), (798, 882), (801, 984), (844, 1126), (844, 1142), (840, 1164),
            (833, 1181), (795, 1271), (786, 1298), (789, 1352)
        ])
        m.routes.add(route = 7, deviation = 60, points = [(766, 1345), (591, 550)])

        m.ornaments.add(pos = int2(840, 1094), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(706, 914), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(521, 498), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(501, 536), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(556, 566), image = "pharaoh_general/empire_bits_00116")

        m.add_region_labels()
        m.move_label("#lower_egypt", int2(408, 458))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_buhen"
        t.image_packs.set([
            Pack.enemy_nubian, Pack.enemy_egyptian, Pack.obelisk_extra, Pack.obelisk_x3_a, Pack.obelisk_x3_b,
            Pack.obelisk_x3_c, Pack.obelisk_x3_d
        ])
        t.empire_map = 13
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_50(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.event(0, EventType.clay_pit_flood, year = 100, amount_range = int2(10, 20))
        t.event(1, EventType.clay_pit_flood, year = 100, amount_range = int2(10, 20))
        t.request(2, Resource.limestone, 8, year = 1, month = Month.july, months = 24,
            subtype = EventSubtype.construction_project, city = "Dahshur", ok = 30, refused = 32, late = 31)
        t.request(3, Resource.beer, amount_range = int2(6, 10), year_range = int2(2, 4), month = Month.october,
            recurring = true, months = 24, city = "Selima Oasis", sender = EventSender.pharaoh, ok = 30, refused = 32,
            late = 31)
        t.request(4, Resource.limestone, 16, year = 3, month = Month.march, months = 20,
            subtype = EventSubtype.construction_project, city = "Dahshur", ok = 30, refused = 32, late = 31)
        t.request(5, Resource.limestone, 25, year = 4, month = Month.november, months = 24,
            subtype = EventSubtype.construction_project, city = "Dahshur", ok = 30, refused = 32, late = 31)
        t.request(6, Resource.troops, 60, year = 4, month = Month.august, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Serabit Khadim", ok = 33, refused = 34, late = 34,
            defeat = 36)
        t.demand_rises(7, Resource.granite, year = 5, month = Month.february, city = "Abu")
        t.request(8, Resource.deben, 2000, year = 6, month = Month.february, months = 6,
            subtype = EventSubtype.construction_project, city = "Dahshur", ok = 30, refused = 32, late = 31)
        t.invasion(9, EventInvader.enemy, 8, year = 6, month = Month.june, months = 24, point = 1,
            target = EventAttack.best_buildings)
        t.request(10, Resource.limestone, 32, year = 7, month = Month.march, months = 24,
            subtype = EventSubtype.construction_project, city = "Dahshur", ok = 30, refused = 32, late = 31)
        t.request(11, Resource.beer, amount_range = int2(12, 16), year = 7, month = Month.may, months = 8,
            subtype = EventSubtype.festival, city = "Abu", ok = 35, refused = 32, late = 40)
        t.request(12, Resource.limestone, 20, year = 9, month = Month.december, months = 12,
            subtype = EventSubtype.construction_project, city = "Dahshur", ok = 30, refused = 32, late = 31)
        t.demand_rises(13, Resource.granite, year = 10, city = "Abu")
        t.invasion(14, EventInvader.enemy, 16, year = 10, month = Month.july, months = 24, point = 2,
            target = EventAttack.best_buildings)
        t.request(15, Resource.limestone, amount_range = int2(10, 12), year = 11, month = Month.august, months = 18,
            subtype = EventSubtype.construction_project, city = "Dahshur", ok = 30, refused = 32, late = 31)
        t.invasion(16, EventInvader.enemy, 16, year = 12, month = Month.september, months = 24, point = 3)
        t.invasion(17, EventInvader.enemy, 24, year = 13, month = Month.april, months = 24, point = 2)
        t.invasion(18, EventInvader.enemy, 24, year = 15, month = Month.june, months = 24, point = 1,
            target = EventAttack.vaults)
        t.invasion(19, EventInvader.enemy, 32, year = 17, month = Month.february, months = 24, point = 3,
            target = EventAttack.food)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.invasion(20, EventInvader.enemy, 32, year = 18, month = Month.february, months = 24, point = 2,
            target = EventAttack.best_buildings)
        t.invasion(21, EventInvader.enemy, 36, year = 20, month = Month.september, months = 18, point = 2,
            point_range = int2(1, 3))
        t.event(22, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(23, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(24, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(25, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(26, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(27, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(28, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.event(29, EventType.clay_pit_flood, year = 1, recurring = true, amount_range = int2(5, 10))
        t.reputation(30, 6, delay = 3)
        t.reputation(31, -4, delay = 3)
        t.reputation(32, -8, delay = 3)
        t.message(33, EventSubtype.msg_city_saved, city = "Serabit Khadim", ok = 37)
        t.city_status(34, EventSubtype.city_fell_to_enemy, city = "Serabit Khadim", ok = 41)
        t.gift(35, Resource.granite, 12, delay = 4, city = "Abu", ok = 39)
        t.city_status(36, EventSubtype.city_fell_to_enemy, city = "Serabit Khadim", ok = 47)
        t.reputation(37, 30, ok = 38)
        t.request(38, Resource.troops, 400, delay = 48, months = 12, subtype = EventSubtype.city_asks_for_troops,
            city = "Serabit Khadim", ok = 33, refused = 34, late = 34, defeat = 36)
        t.reputation(39, amount_range = int2(8, 10))
    }

    function events_40_to_50(var t : mission_timeline_t) {
        t.gift(40, Resource.granite, 6, delay = 4, city = "Abu")
        t.reputation(41, -35, ok = 43)
        t.city_status(42, EventSubtype.city_fell_to_enemy, city = "Serabit Khadim", ok = 43)
        t.price(43, Resource.copper, amount_range = int2(180, 250), ok = 44)
        t.price(44, Resource.gems, amount_range = int2(80, 100), ok = 45)
        t.demand_falls(45, Resource.copper, city = "Serabit Khadim", ok = 46)
        t.demand_falls(46, Resource.gems, city = "Serabit Khadim")
        t.reputation(47, -15, ok = 43)
        t.invasion(48, EventInvader.pharaoh, amount_range = int2(20, 30), by_favour = true, months = 9, point = 1,
            ok = 49, ok_reason = EventReason.specific)
        t.invasion(49, EventInvader.pharaoh, amount_range = int2(20, 30), point = 2, ok = 50,
            ok_reason = EventReason.specific)
        t.invasion(50, EventInvader.pharaoh, amount_range = int2(20, 30), point = 3)
    }
}
