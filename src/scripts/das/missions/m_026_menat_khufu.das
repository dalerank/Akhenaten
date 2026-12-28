module m_026_menat_khufu

require mission_base

// Mission 26 — Menat Khufu (Beni Hasan), "Reunification". Rank 9 (Vizier).
//
// - The map has no invasion points: Pharaoh's army enters at the map exit. No Nubian army is sent.
// - The original's messages about the requests (i = 1, 4, 8, 11, 14, 17, 21, 24, 27, 30, 33, 36) are left out.
// - Tags: 1000 + i chained rating changes, 2000 + i calendar events, 7000 + i Pharaoh's army; i is the event index of
//   the original scenario.
[mission(id = 26)]
struct MenatKhufu : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Menat Khufu"
        m.map_file = "data/maps/m_026_menat_khufu.map"
        m.briefing_speech = "Voice/Mission/226_mission.mp3"
        m.victory_speech = "Voice/Mission/226_victory.mp3"
        m.next_mission = 27

        m.player_rank = 9
        m.initial_funds.set(15998, 7999, 7999, 7999, 5999)
        m.rescue_loans.set(5000, 3300, 2500, 1700, 1300)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 7000
        m.goals.culture = 60
        m.goals.prosperity = 50
        m.goals.monuments = 21
        m.goals.kingdom = 75
        m.goals.housing_level = 10
        m.start_ratings.monument = 13

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace,
            BuildingType.hunting_lodge, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm,
            BuildingType.pomegranates_farm, BuildingType.figs_farm, BuildingType.stone_quarry, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.small_obelisk, BuildingType.small_mudbrick_pyramid,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_bast, BuildingType.shrine_bast, BuildingType.temple_complex_osiris,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_bast, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library
        ])
        m.burial_provisions.set([
            (Resource.pottery, 8), (Resource.beer, 32), (Resource.linen, 32), (Resource.papyrus, 8),
            (Resource.granite, 32)
        ])

        m.entry_point = int2(128, 125)
        m.exit_point = int2(30, 55)
        m.river_entry_point = int2(117, 134)
        m.river_exit_point = int2(20, 66)
        m.disembark_points.set([(-1, -1), (-1, -1), (53, 70)])

        m.map_buildings.add(hint = "small mudbrick pyramid, finished", kind = BuildingType.small_mudbrick_pyramid,
            tile = int2(45, 110))
        m.map_buildings.add(hint = "sturdy hut 2x2 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 93), size = 2, population = 19, water_supply = 93, house_happiness = 60)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(45, 118), orientation = 2, variation = 1)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the architect post", kind = BuildingType.house_sturdy_hut,
            tile = int2(56, 93), population = 7, stored = [(Resource.pomegranates, 14)], water_supply = 92,
            house_happiness = 60)
        m.map_buildings.add(hint = "meager shanty 1x1 by the architect post",
            kind = BuildingType.house_meager_shanty, tile = int2(57, 93), population = 9,
            stored = [(Resource.pomegranates, 13)], water_supply = 92, house_happiness = 60)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(52, 118), orientation = 2, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(48, 118), orientation = 2, variation = 0)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the architect post", kind = BuildingType.house_sturdy_hut,
            tile = int2(56, 94), size = 2, population = 19, stored = [(Resource.pomegranates, 72)],
            water_supply = 92, house_happiness = 60)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(49, 118), orientation = 2, variation = 0)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 95), size = 2, population = 20, water_supply = 94, house_happiness = 60)
        m.map_buildings.add(hint = "crude hut 1x1 by the architect post", kind = BuildingType.house_crude_hut,
            tile = int2(56, 96), population = 5, water_supply = 58, house_happiness = 60)
        m.map_buildings.add(hint = "crude hut 1x1 by the architect post", kind = BuildingType.house_crude_hut,
            tile = int2(57, 96), population = 5, water_supply = 58, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 97), population = 7, water_supply = 94, house_happiness = 60)
        m.map_buildings.add(hint = "crude hut 2x2 by the water supply", kind = BuildingType.house_crude_hut,
            tile = int2(55, 97), size = 2, population = 15, water_supply = 95, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the architect post", kind = BuildingType.house_sturdy_hut,
            tile = int2(57, 97), population = 7, water_supply = 59, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the firehouse", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 98), population = 7, water_supply = 95, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the architect post", kind = BuildingType.house_sturdy_hut,
            tile = int2(57, 98), population = 7, water_supply = 59, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 99), population = 7, water_supply = 95, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(55, 99), size = 2, population = 10, water_supply = 95, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the architect post", kind = BuildingType.house_sturdy_hut,
            tile = int2(57, 99), population = 7, water_supply = 59, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 100), population = 7, water_supply = 95, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the architect post", kind = BuildingType.house_sturdy_hut,
            tile = int2(57, 100), population = 7, water_supply = 60, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 101), size = 2, population = 15, water_supply = 96, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(56, 101), size = 2, population = 15, water_supply = 60, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(54, 103), size = 2, population = 15, water_supply = 96, house_happiness = 60)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(56, 103), size = 2, population = 15, water_supply = 62, house_happiness = 60)
        m.map_buildings.add(hint = "ferry by the ferry", kind = BuildingType.ferry, tile = int2(44, 70),
            orientation = 2)
        m.map_buildings.add(hint = "ferry by the granary", kind = BuildingType.ferry, tile = int2(49, 79),
            orientation = 0)
        m.map_buildings.add(hint = "water supply by the firehouse", kind = BuildingType.water_supply,
            tile = int2(55, 90))
        m.map_buildings.add(hint = "firehouse by the water supply", kind = BuildingType.firehouse,
            tile = int2(54, 91))
        m.map_buildings.add(hint = "architect post by the water supply", kind = BuildingType.architect_post,
            tile = int2(57, 91))
        m.map_buildings.add(hint = "work camp by the work camp", kind = BuildingType.work_camp, tile = int2(54, 88))
        m.map_buildings.add(hint = "work camp by the work camp", kind = BuildingType.work_camp, tile = int2(56, 88))
        m.map_buildings.add(hint = "pomegranates farm by the figs farm", kind = BuildingType.pomegranates_farm,
            tile = int2(62, 84), progress = 351)
        m.map_buildings.add(hint = "figs farm by the pomegranates farm", kind = BuildingType.figs_farm,
            tile = int2(63, 88), progress = 38)
        m.map_buildings.add(hint = "roadblock by the work camp", kind = BuildingType.roadblock, tile = int2(59, 87))
        m.map_buildings.add(hint = "granary by the work camp", kind = BuildingType.granary, tile = int2(49, 88))
        m.map_buildings.add(hint = "bazaar by the pyramid", kind = BuildingType.bazaar, tile = int2(51, 103))
        m.map_buildings.add(hint = "bazaar by the architect post", kind = BuildingType.bazaar, tile = int2(59, 93))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.ours, idx = 10, pos = int2(578, 720),
            produces = [Resource.pomegranates, Resource.figs, Resource.barley, Resource.flax, Resource.stone],
            buys = [(Resource.bricks, NO_LIMIT), (Resource.limestone, NO_LIMIT), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Waset", kind = EmpireCity.pharaoh_trading, idx = 12, pos = int2(811, 968), route = 1,
            cost_to_open = 600, by_sea = true,
            sells = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.linen, NO_LIMIT),
                (Resource.stone, 2500), (Resource.limestone, 2500), (Resource.granite, 2500),
                (Resource.copper, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(545, 487),
            route = 2, cost_to_open = 400, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(349, 1037),
            route = 3, cost_to_open = 400, sells = [(Resource.bricks, 2500), (Resource.timber, 2500)],
            buys = [(Resource.meat, 2500), (Resource.linen, 1500), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 2500), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 0, pos = int2(766, 1345))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 1, pos = int2(891, 68))
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian, idx = 3, pos = int2(795, 1191))
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian, idx = 4, pos = int2(534, 626))
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 5, pos = int2(896, 233))
        m.cities.add(name = "Kebet", kind = EmpireCity.egyptian, idx = 6, pos = int2(829, 900))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 7, pos = int2(732, 1491))
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.foreign, idx = 8, pos = int2(630, 1130))

        m.routes.add(route = 1, by_sea = true, points = [
            (587, 745), (585, 756), (597, 776), (597, 793), (598, 800), (612, 813), (625, 816), (630, 822),
            (638, 822), (653, 833), (653, 841), (662, 849), (675, 852), (676, 863), (692, 872), (699, 884),
            (719, 888), (722, 898), (732, 907), (743, 915), (745, 916), (756, 914), (759, 922), (768, 927),
            (773, 934), (787, 928), (792, 921), (800, 919), (807, 915), (812, 905), (819, 912), (823, 923),
            (830, 943), (821, 950), (815, 963), (823, 991), (838, 1002)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (594, 729), (570, 729), (569, 712), (571, 682), (571, 664), (583, 651), (585, 629), (598, 611),
            (601, 594), (592, 587), (591, 560), (586, 542), (588, 526), (565, 504)
        ])
        m.routes.add(route = 3, points = [
            (368, 1055), (411, 1053), (429, 1054), (445, 1044), (457, 1032), (460, 997), (446, 931), (442, 854),
            (452, 823), (466, 808), (477, 797), (480, 795), (493, 787), (505, 784), (516, 778), (530, 774),
            (544, 770), (551, 767), (559, 766), (565, 765), (566, 765), (568, 765), (569, 765), (582, 757),
            (594, 742)
        ])

        m.ornaments.add(pos = int2(533, 417), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(419, 639), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(498, 516), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(382, 1042), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(783, 1328), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(595, 450), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(518, 486), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(819, 886), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(775, 1196), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(695, 900), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(844, 1085), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(615, 548), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(497, 554), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(567, 604), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(853, 983), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(861, 997), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(523, 534), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(593, 532), image = "pharaoh_general/empire_bits_00114")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_beni_hasan"
        t.image_packs.set([
            Pack.enemy_nubian, Pack.enemy_egyptian, Pack.obelisk_extra, Pack.obelisk_x3_a, Pack.obelisk_x3_b,
            Pack.obelisk_x3_c, Pack.obelisk_x3_d
        ])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        t.scenario_events.add(tag = 7038, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 40, months = 9, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7039, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 40, point = 1)

        t.chained_group("shared_kr_leaves_wired")
        t.chained.add(tag = 1002, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1003, event = EventType.reputation_decrease, amount = 13, months = 2)
        t.chained.add(tag = 1005, event = EventType.reputation_increase, amount = 5, months = 2)

        t.chained_group("figs_i7_leaves_wired")
        t.chained.add(tag = 1009, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1010, event = EventType.reputation_decrease, amount = 18, months = 2)
        t.chained.add(tag = 1012, event = EventType.reputation_increase, amount = 9, months = 2)

        t.chained_group("pome_i13_leaves_wired")
        t.chained.add(tag = 1015, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1016, event = EventType.reputation_decrease, amount = 13, months = 2)
        t.chained.add(tag = 1018, event = EventType.reputation_increase, amount = 2, months = 2)

        t.chained_group("pome_i20_leaves_wired")
        t.chained.add(tag = 1022, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1023, event = EventType.reputation_decrease, amount = 12, months = 2)
        t.chained.add(tag = 1025, event = EventType.reputation_increase, amount = 5, months = 2)

        t.chained_group("pome_i26_leaves_wired")
        t.chained.add(tag = 1028, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1029, event = EventType.reputation_decrease, amount = 11, months = 2)
        t.chained.add(tag = 1031, event = EventType.reputation_increase, amount = 6, months = 2)

        t.chained_group("pome_i32_leaves_wired")
        t.chained.add(tag = 1034, event = EventType.reputation_increase, amount = 7, months = 2)
        t.chained.add(tag = 1035, event = EventType.reputation_decrease, amount = 22, months = 2)
        t.chained.add(tag = 1037, event = EventType.reputation_increase, amount = 5, months = 2)

        t.calendar.add(tag = 2000, event = EventType.request, year = 1, month = Month.march,
            resource = Resource.pomegranates, amount = 11, months = 7, subtype = EventSubtype.famine,
            city = "Jericho", sender = EventSender.city, ok = 1002, refused = 1003, late = 1005,
            done = "event0_pome_done")
        t.calendar.add(tag = 2040, event = EventType.request, year = 2, month = Month.october,
            resource = Resource.figs, amount = 20, months = 7, subtype = EventSubtype.famine, city = "Kebet",
            sender = EventSender.city, ok = 1002, refused = 1003, late = 1005, done = "event40_figs_done")
        t.calendar.add(tag = 2041, event = EventType.request, year = 4, month = Month.january,
            resource = Resource.pomegranates, amount = 20, months = 9, subtype = EventSubtype.famine,
            city = "Dunqul Oasis", sender = EventSender.city, ok = 1002, refused = 1003, late = 1005,
            done = "event41_pome_done")
        t.calendar.add(tag = 2007, event = EventType.request, year = 6, month = Month.july,
            resource = Resource.figs, amount = 24, months = 24, subtype = EventSubtype.famine, city = "Jericho",
            sender = EventSender.city, ok = 1009, refused = 1010, late = 1012, done = "event7_figs_done")
        t.calendar.add(tag = 2013, event = EventType.request, year = 11, month = Month.december,
            resource = Resource.pomegranates, amount = 7, months = 12, subtype = EventSubtype.famine,
            city = "Kerma", sender = EventSender.city, ok = 1015, refused = 1016, late = 1018,
            done = "event13_pome_done")
        t.calendar.add(tag = 2019, event = EventType.demand_increase, year = 12, month = Month.january,
            resource = Resource.linen, amount = 7, city = "Dakhla Oasis", done = "event19_linen_demand_done")
        t.calendar.add(tag = 2020, event = EventType.request, year = 14, month = Month.march,
            resource = Resource.pomegranates, amount = 19, months = 18, subtype = EventSubtype.famine,
            city = "Henen-nesw", sender = EventSender.city, ok = 1022, refused = 1023, late = 1025,
            done = "event20_pome_done")
        t.calendar.add(tag = 2026, event = EventType.request, year = 18, month = Month.july,
            resource = Resource.pomegranates, amount = 11, months = 12, subtype = EventSubtype.famine,
            city = "Jericho", sender = EventSender.city, ok = 1028, refused = 1029, late = 1031,
            done = "event26_pome_done")
        t.calendar.add(tag = 2032, event = EventType.request, year = 21, month = Month.october,
            resource = Resource.pomegranates, amount = 24, months = 24, subtype = EventSubtype.famine,
            city = "Jericho", sender = EventSender.pharaoh, ok = 1034, refused = 1035, late = 1037,
            done = "event32_pome_done")
    }
}
