module m_012_meidum

require mission_base

// Mission 12 — Meidum, "A Royal Necropolis". Rank 4 (Royal Judge).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - Requests and gifts without a city come from cities that are not on the map; their messages name Abu, as in the
//   original. An empty name in cities stands for such a city.
[mission(id = 12)]
struct Meidum : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Meidum"
        m.map_file = "data/maps/m_012_meidum.map"
        m.briefing_speech = "Voice/Mission/212_mission.mp3"
        m.victory_speech = "Voice/Mission/212_victory.mp3"

        m.choice_title = int2(144, 31)
        m.choice.add(id = 13, name = "Buhen", tooltip = int2(144, 32), pos = int2(620, 420))
        m.choice.add(id = 14, name = "Dahshur", tooltip = int2(144, 33), pos = int2(640, 480))

        m.player_rank = 4
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1600)
        m.debt_interest.set(4, 6, 8, 10, 12)

        m.goals.population = 3000
        m.goals.culture = 25
        m.goals.prosperity = 25
        m.goals.monuments = 39
        m.goals.kingdom = 40
        m.goals.housing_level = 11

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
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.fort_charioteers,
            BuildingType.fort_archers, BuildingType.fort_infantry, BuildingType.warship_wharf,
            BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.grain_farm, BuildingType.figs_farm, BuildingType.stone_quarry,
            BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.wood_cutters, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.small_stepped_pyramid,
            BuildingType.stepped_pyramid_complex, BuildingType.small_mastaba, BuildingType.medium_mastaba,
            BuildingType.library, BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school,
            BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])

        m.entry_point = int2(111, 141)
        m.exit_point = int2(32, 54)
        m.river_entry_point = int2(130, 122)
        m.river_exit_point = int2(78, 8)
        m.invasion_points_land.set([(114, 79)])
        m.invasion_points_sea.set([(31, 7)])
        m.predators.add(tile = int2(90, 11))
        m.predators.add(tile = int2(129, 109))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Meidum", kind = EmpireCity.ours, idx = 5, pos = int2(572, 592),
            produces = [Resource.grain, Resource.clay, Resource.timber, Resource.reeds, Resource.stone],
            buys = [(Resource.barley, NO_LIMIT), (Resource.beer, NO_LIMIT), (Resource.linen, NO_LIMIT),
                (Resource.limestone, NO_LIMIT)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 4,
            cost_to_open = 1050, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.straw, 2500), (Resource.flax, 2500), (Resource.linen, 2500),
                (Resource.gems, 2500), (Resource.granite, 2500), (Resource.sandstone, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.reeds, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(836, 1069), route = 9,
            cost_to_open = 700, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500),
                (Resource.reeds, 2500), (Resource.papyrus, 2500), (Resource.granite, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.linen, 2500), (Resource.gems, 2500),
                (Resource.luxury_goods, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(797, 1011), route = 6,
            cost_to_open = 650, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.flax, 2500),
                (Resource.linen, 2500)], buys = [(Resource.papyrus, 2500)])
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(523, 539), route = 5,
            cost_to_open = 200, sells = [(Resource.luxury_goods, 2500), (Resource.stone, 2500)],
            buys = [(Resource.clay, 2500), (Resource.bricks, 2500), (Resource.pottery, 2500),
                (Resource.timber, 2500), (Resource.reeds, 2500), (Resource.papyrus, 2500),
                (Resource.limestone, 2500)])
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.egyptian_trading, idx = 11, pos = int2(801, 552),
            route = 2, cost_to_open = 350,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 2500), (Resource.copper, 2500)],
            buys = [(Resource.grain, 2500), (Resource.clay, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 6, pos = int2(539, 472), route = 1)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 2, pos = int2(891, 68))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 3, pos = int2(732, 1491))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 4, pos = int2(22, 341))
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.foreign, idx = 10, pos = int2(614, 1363))

        m.routes.add(route = 1, points = [(569, 516), (591, 613)])
        m.routes.add(route = 2, points = [
            (820, 571), (760, 563), (741, 553), (725, 524), (724, 513), (704, 495), (686, 506), (684, 542),
            (694, 563), (711, 570), (597, 614)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (892, 1179), (881, 1157), (886, 1137), (877, 1111), (877, 1095), (879, 1068), (863, 1036), (841, 1016),
            (812, 987), (815, 963), (828, 944), (824, 927), (814, 911), (775, 934), (758, 914), (732, 907),
            (718, 887), (700, 882), (673, 852), (654, 842), (643, 826), (631, 821), (612, 814), (597, 797),
            (595, 776), (584, 762), (582, 739), (568, 727), (566, 713), (571, 688), (576, 664), (587, 641),
            (587, 624)
        ])
        m.routes.add(route = 5, points = [(543, 562), (566, 576), (564, 589), (591, 617)])
        m.routes.add(route = 6, by_sea = true, points = [
            (816, 1026), (834, 1013), (826, 997), (814, 984), (819, 969), (821, 957), (828, 941), (823, 924),
            (810, 908), (790, 922), (771, 931), (758, 914), (758, 915), (744, 918), (732, 908), (722, 898),
            (717, 887), (702, 875), (690, 869), (676, 860), (667, 852), (650, 838), (650, 828), (630, 824),
            (613, 813), (599, 797), (594, 769), (585, 757), (583, 738), (569, 726), (568, 710), (571, 667),
            (583, 644), (587, 617)
        ])
        m.routes.add(route = 9, by_sea = true, points = [
            (859, 1088), (876, 1076), (870, 1056), (865, 1048), (861, 1027), (846, 1024), (850, 1021), (836, 1013),
            (812, 987), (819, 969), (817, 962), (829, 943), (822, 920), (814, 907), (801, 921), (793, 921),
            (773, 936), (759, 923), (759, 915), (748, 917), (718, 900), (722, 889), (703, 884), (678, 863),
            (674, 853), (663, 849), (654, 842), (654, 833), (639, 822), (627, 822), (620, 817), (611, 813),
            (596, 795), (597, 778), (584, 762), (586, 741), (565, 725), (568, 704), (571, 666), (587, 627),
            (593, 617)
        ])

        m.ornaments.add(pos = int2(514, 491), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(502, 536), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(724, 926), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(841, 1095), image = "pharaoh_general/empire_bits_00119")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_meidum"
        t.image_packs.set([Pack.enemy_libian, Pack.enemy_egyptian, Pack.mastaba, Pack.stepped_pyramid])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.libian

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_59(t)
        self.events_60_to_72(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.request(0, Resource.timber, amount_range = int2(8, 12), year = 3, month = Month.may, months = 6,
            city = "Byblos", sender = EventSender.pharaoh, ok = 27, refused = 30, late = 29)
        t.request(1, Resource.reeds, or_resources = [Resource.grain], amount_range = int2(6, 11),
            year_range = int2(4, 6), month = Month.august, months = 4, city = "Serabit Khadim", ok = 27, refused = 28,
            late = 29)
        t.request(2, Resource.grain, or_resources = [Resource.pottery, Resource.timber], amount_range = int2(4, 8),
            year_range = int2(6, 12), month = Month.october, recurring = true, months = 5, city = "Men-nefer",
            ok = 27, refused = 28, late = 29)
        t.request(3, Resource.stone, amount_range = int2(8, 12), year_range = int2(12, 15), month = Month.april,
            months = 6, city = "Byblos", sender = EventSender.pharaoh, ok = 27, refused = 28, late = 29)
        t.request(4, Resource.papyrus, amount_range = int2(10, 15), year = 12, month = Month.december, months = 12,
            ok = 27, refused = 28, late = 30)
        t.event(5, EventType.contaminated_water, delay = 10)
        t.request(6, Resource.pottery, amount_range = int2(8, 15), year = 13, month = Month.september, months = 6)
        t.request(7, Resource.pottery, amount_range = int2(6, 12), year = 8, month = Month.february, recurring = true,
            months = 2, city = "Abu", ok = 8, refused = 9, late = 9)
        t.demand_rises(8, Resource.clay, delay_range = int2(2, 8), city = "Abu")
        t.demand_falls(9, Resource.clay, delay = 1, city = "Abu", ok = 10)
        t.request(10, Resource.clay, amount_range = int2(5, 8), delay_range = int2(28, 36), months = 6, city = "Abu",
            ok = 8, refused = 11, late = 30)
        t.demand_falls(11, Resource.clay, delay = 2, city = "Abu", ok = 5)
        t.request(12, Resource.grain, amount_range = int2(5, 15), year_range = int2(13, 15), month = Month.june,
            recurring = true, months = 4, ok = 27, refused = 28, late = 29)
        t.request(13, Resource.papyrus, amount_range = int2(10, 20), year = 15, month = Month.november, months = 4,
            city = "Byblos", sender = EventSender.pharaoh, ok = 27, refused = 28, late = 29)
        t.wages(14, amount_range = int2(-7, -4), year = 5, month = Month.april)
        t.price(15, Resource.stone, amount_range = int2(6, 12), year = 14, month = Month.may, recurring = true)
        t.event(16, EventType.failed_flood, year = 16, month = Month.october)
        t.event(17, EventType.clay_pit_flood, year_range = int2(12, 24), month = Month.may, recurring = true,
            amount_range = int2(5, 10))
        t.wages(18, amount_range = int2(4, 8), year = 15, month = Month.august, recurring = true)
        t.request(19, Resource.timber, amount_range = int2(10, 15), year = 16, month = Month.august, recurring = true,
            months = 5, city = "Behdet", ok = 20, refused = 21, late = 30)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.demand_rises(20, Resource.timber, delay = 2, city = "Behdet")
        t.demand_falls(21, Resource.timber, delay = 1, city = "Behdet", ok = 22)
        t.request(22, Resource.timber, amount_range = int2(5, 12), delay_range = int2(12, 36), months = 2,
            city = "Behdet", ok = 24, refused = 25, late = 30)
        t.wages(23, amount_range = int2(10, 12), delay_range = int2(5, 8))
        t.demand_rises(24, Resource.timber, delay = 2, city = "Behdet")
        t.demand_falls(25, Resource.timber, delay = 3, city = "Behdet", ok = 23)
        t.request(26, Resource.grain, amount_range = int2(22, 30), year = 18, month = Month.april, months = 2,
            subtype = EventSubtype.festival, city = "Byblos", sender = EventSender.pharaoh, ok = 27, refused = 28,
            late = 29)
        t.reputation(27, amount_range = int2(5, 10), delay = 1)
        t.reputation(28, amount_range = int2(-9, -4), delay = 1)
        t.reputation(29, amount_range = int2(2, 5), delay_range = int2(1, 3))
        t.reputation(30, amount_range = int2(-4, -1), delay_range = int2(1, 3))
        t.request(31, Resource.grain, or_resources = [Resource.pottery, Resource.papyrus], amount_range = int2(5, 15),
            year_range = int2(20, 25), month = Month.may, recurring = true, months = 6, cities = ["Abu", "Saqqara"],
            ok = 29, refused = 30, late = 30)
        t.request(32, Resource.pottery, amount_range = int2(10, 12), year = 23, month = Month.may, months = 5,
            cities = ["Men-nefer", "Serabit Khadim", "", "Abu", "Saqqara", "Nekhen", ""],
            sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
        t.request(33, Resource.stone, amount_range = int2(25, 35), year = 29, month = Month.september, months = 12,
            city = "Byblos", sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
        t.event(34, EventType.clay_pit_flood, year_range = int2(33, 45), recurring = true, amount_range = int2(5, 10))
        t.request(35, Resource.pottery, amount_range = int2(8, 12), year_range = int2(38, 40), month = Month.june,
            months = 8, cities = ["Men-nefer", "Serabit Khadim", "", "Abu", "Saqqara", "Nekhen", ""],
            sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
        t.event(36, EventType.failed_flood, year_range = int2(29, 35), month = Month.september)
        t.price(37, Resource.bricks, or_resources = [Resource.clay, Resource.luxury_goods],
            amount_range = int2(-19, -11), year = 41, recurring = true)
        t.request(38, Resource.grain, amount_range = int2(12, 24), year = 44, month = Month.april, recurring = true,
            months = 8, subtype = EventSubtype.festival, cities = ["Saqqara", "Nekhen", ""], ok = 29, refused = 30)
        t.event(39, EventType.perfect_flood, year_range = int2(45, 50), month = Month.september, recurring = true)
    }

    function events_40_to_59(var t : mission_timeline_t) {
        t.request(40, Resource.pottery, amount_range = int2(10, 12), year = 52, month = Month.may, recurring = true,
            months = 8, ok = 27, refused = 28, late = 30)
        t.request(41, Resource.grain, amount_range = int2(15, 25), year = 56, month = Month.december,
            recurring = true, months = 6, city = "Serabit Khadim", ok = 42, refused = 43)
        t.demand_rises(42, Resource.grain, delay_range = int2(2, 4), city = "Serabit Khadim")
        t.demand_falls(43, Resource.grain, delay = 1, city = "Serabit Khadim", ok = 44)
        t.price(44, Resource.grain, amount_range = int2(-11, -4), delay_range = int2(6, 9), ok = 45)
        t.wages(45, amount_range = int2(5, 15), delay_range = int2(12, 15))
        t.reputation(46, amount_range = int2(5, 8), delay_range = int2(5, 9))
        t.event(47, EventType.sea_trade_problem, year_range = int2(60, 62), month = Month.june, recurring = true)
        t.request(48, Resource.papyrus, amount_range = int2(25, 30), year_range = int2(62, 65), month = Month.march,
            months = 12, city = "Byblos", sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
        t.request(49, Resource.stone, amount_range = int2(8, 15), year_range = int2(67, 70), month = Month.august,
            months = 2, subtype = EventSubtype.construction_project, ok = 50, refused = 28, late = 29)
        t.gift(50, Resource.luxury_goods, 25, delay_range = int2(6, 12))
        t.price(51, Resource.clay, amount_range = int2(25, 35), year = 72, month = Month.september)
        t.request(52, Resource.clay, amount_range = int2(30, 45), year_range = int2(73, 75), month = Month.august,
            months = 10, cities = ["Byblos", "Men-nefer", "Serabit Khadim", "", "Abu", "Saqqara", "Nekhen", ""],
            sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
        t.request(53, Resource.papyrus, amount_range = int2(35, 40), year_range = int2(78, 80), month = Month.march,
            months = 10, city = "Nekhen", ok = 54, refused = 56)
        t.demand_rises(54, Resource.papyrus, delay = 4, city = "Nekhen", ok = 55)
        t.demand_rises(55, Resource.papyrus, delay = 1, city = "Nekhen")
        t.price(56, Resource.papyrus, amount_range = int2(-24, -1), delay_range = int2(5, 7), ok = 57)
        t.request(57, Resource.papyrus, amount_range = int2(20, 25), delay_range = int2(83, 85), months = 12,
            city = "Nekhen", ok = 55)
        t.price(58, Resource.papyrus, amount_range = int2(-14, -11), delay_range = int2(6, 10))
        t.request(59, Resource.timber, amount_range = int2(20, 30), year = 82, month = Month.february,
            recurring = true, months = 2,
            cities = ["Men-nefer", "Serabit Khadim", "", "Abu", "Saqqara", "Nekhen", ""],
            sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
    }

    function events_60_to_72(var t : mission_timeline_t) {
        t.request(60, Resource.grain, amount_range = int2(25, 35), year = 85, month = Month.october, recurring = true,
            months = 2, subtype = EventSubtype.festival, ok = 61, refused = 30, late = 29)
        t.gift(61, Resource.luxury_goods, amount_range = int2(25, 35), delay_range = int2(8, 15))
        t.request(62, Resource.pottery, amount_range = int2(15, 25), year_range = int2(88, 91),
            month = Month.september, months = 10,
            cities = ["Men-nefer", "Serabit Khadim", "", "Abu", "Saqqara", "Nekhen", ""],
            sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
        t.request(63, Resource.stone, amount_range = int2(12, 18), year_range = int2(94, 96), month = Month.august,
            recurring = true, months = 12, subtype = EventSubtype.construction_project, ok = 64, refused = 28,
            late = 30)
        t.gift(64, Resource.deben, amount_range = int2(15, 25), delay_range = int2(5, 10), city = "Byblos")
        t.event(65, EventType.failed_flood, year_range = int2(99, 102), month = Month.september, recurring = true)
        t.request(66, Resource.timber, or_resources = [Resource.reeds], amount_range = int2(27, 32), year = 98,
            month = Month.february, months = 2,
            cities = ["Men-nefer", "Serabit Khadim", "", "Abu", "Saqqara", "Nekhen", ""],
            sender = EventSender.pharaoh, ok = 27, refused = 28, late = 30)
        t.wages(67, amount_range = int2(10, 12), year = 101, month = Month.may)
        t.request(68, Resource.papyrus, 100, year = 120, month = Month.august, recurring = true, months = 8,
            city = "Byblos", sender = EventSender.pharaoh, ok = 69, refused = 28, late = 30)
        t.gift(69, Resource.luxury_goods, amount_range = int2(120, 200), delay_range = int2(8, 18),
            cities = ["Men-nefer", "Serabit Khadim", "", "Abu", "Saqqara", "Nekhen", ""],
            sender = EventSender.pharaoh)
        t.invasion(70, EventInvader.enemy, amount_range = int2(16, 24), year_range = int2(4, 10), month = Month.july,
            recurring = true, months = 12, point = 1)
        t.invasion(71, EventInvader.pharaoh, 25, by_favour = true, months = 9, point = 1, ok = 72,
            ok_reason = EventReason.specific)
        t.invasion(72, EventInvader.pharaoh, 60, point = 2)
    }
}
