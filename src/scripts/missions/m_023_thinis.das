module m_023_thinis

require mission_base

// Mission 23 — Thinis, "Civil War". Rank 9 (Vizier).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The Temple Complex of Osiris and the family mansion stand on the map and cannot be rebuilt: they are not in the
//   list of buildings. Losing them does not fail the mission. The altar and the oracle stay in the list to upgrade
//   the complex.
// - The briefing is message_mission_thinis, not thinis_2 and not gold_and_crime of mission 1.
// - 1 and 2 are the land points, 9 and up the sea points, 13 goes round to the first of them.
[mission(id = 23)]
struct Thinis : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Thinis"
        m.map_file = "data/maps/m_023_thinis.map"
        m.briefing_speech = "Voice/Mission/223_mission.mp3"
        m.victory_speech = "Voice/Mission/223_victory.mp3"

        m.choice_title = int2(144, 52)
        m.choice.add(id = 25, name = "Kebet", tooltip = int2(144, 53), pos = int2(620, 420))
        m.choice.add(id = 26, name = "Menat Khufu", tooltip = int2(144, 54), pos = int2(640, 480))

        m.player_rank = 9
        m.initial_funds.set(16052, 8026, 8026, 8026, 6019)
        m.rescue_loans.set(8400, 5600, 4200, 2800, 2200)
        m.debt_interest.set(10, 15, 20, 25, 30)
        m.reset_personal_savings = true

        m.goals.population = 4500
        m.goals.culture = 25
        m.goals.prosperity = 35
        m.goals.kingdom = 90
        m.goals.housing_count = 10
        m.goals.housing_level = 10
        m.start_ratings.culture = 5

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.mortuary,
            BuildingType.dentist, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.hunting_lodge,
            BuildingType.work_camp, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.bricklayers_guild, BuildingType.small_statue, BuildingType.medium_statue,
            BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.jewels_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.clay_pit,
            BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.granite_quarry,
            BuildingType.gold_mine, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.fishing_wharf, BuildingType.cattle_ranch, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school, BuildingType.library,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_complex_altar_amon,
            BuildingType.temple_complex_oracle_thoth, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_ptah, BuildingType.shrine_ptah
        ])

        m.entry_point = int2(204, 131)
        m.exit_point = int2(8, 105)
        m.river_entry_point = int2(211, 124)
        m.river_exit_point = int2(23, 90)
        m.disembark_points.set([(30, 102), (71, 71), (177, 108)])
        m.invasion_points_land.set([(10, 22), (54, 212)])
        m.invasion_points_sea.set([(103, 91), (59, 123)])
        m.prey.add(tile = int2(162, 169))
        m.prey.add(tile = int2(198, 96))

        m.map_buildings.add(hint = "granary by the hunting lodge", kind = BuildingType.granary,
            tile = int2(141, 152), stored = [(Resource.gamemeat, 500)])
        m.map_buildings.add(hint = "hunting lodge by the granary", kind = BuildingType.hunting_lodge,
            tile = int2(145, 154), progress = 200, stored = [(Resource.gamemeat, 300)])
        m.map_buildings.add(hint = "medium statue by the granary", kind = BuildingType.medium_statue,
            tile = int2(141, 149), orientation = 3, variation = 0)
        m.map_buildings.add(hint = "medium statue by the hunting lodge", kind = BuildingType.medium_statue,
            tile = int2(145, 149), orientation = 1, variation = 1)
        m.map_buildings.add(hint = "medium statue by the hunting lodge", kind = BuildingType.medium_statue,
            tile = int2(145, 151), orientation = 1, variation = 1)
        m.map_buildings.add(hint = "rough cottage 2x2 by the bazaar", kind = BuildingType.house_rough_cottage,
            tile = int2(145, 140), size = 2, population = 35, stored = [(Resource.gamemeat, 185)],
            water_supply = 82, temple_osiris = 88, house_happiness = 70)
        m.map_buildings.add(hint = "gate in the left wall", kind = BuildingType.decorative_gatehouse,
            tile = int2(138, 170), orientation = 0)
        m.map_buildings.add(hint = "left wall, above the gate", kind = BuildingType.tower, tile = int2(138, 160))
        m.map_buildings.add(hint = "left wall, below the gate", kind = BuildingType.tower, tile = int2(146, 177))
        m.map_buildings.add(hint = "rough cottage 1x1 by the police station",
            kind = BuildingType.house_rough_cottage, tile = int2(145, 142), population = 13,
            stored = [(Resource.gamemeat, 75)], water_supply = 81, temple_osiris = 88, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 1x1 by the police station",
            kind = BuildingType.house_rough_cottage, tile = int2(146, 142), population = 13,
            stored = [(Resource.gamemeat, 75)], water_supply = 81, temple_osiris = 88, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 2x2 by the police station",
            kind = BuildingType.house_rough_cottage, tile = int2(145, 143), size = 2, population = 35,
            stored = [(Resource.gamemeat, 185)], water_supply = 81, temple_osiris = 89, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 2x2 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(135, 177), size = 2, population = 20, house_happiness = 55)
        m.map_buildings.add(hint = "rough cottage 2x2 by the police station",
            kind = BuildingType.house_rough_cottage, tile = int2(145, 145), size = 2, population = 38,
            stored = [(Resource.gamemeat, 208)], water_supply = 96, temple_osiris = 89, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(132, 173), population = 5, house_happiness = 55)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(133, 173), population = 5, house_happiness = 55)
        m.map_buildings.add(hint = "rough cottage 2x2 by the hunting lodge",
            kind = BuildingType.house_rough_cottage, tile = int2(145, 147), size = 2, population = 34,
            stored = [(Resource.gamemeat, 185)], water_supply = 96, temple_osiris = 90, house_happiness = 61)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(132, 174), population = 5, house_happiness = 55)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(133, 174), population = 5, house_happiness = 55)
        m.map_buildings.add(hint = "crude hut 2x2 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(132, 170), size = 2, population = 20, house_happiness = 55)
        m.map_buildings.add(hint = "rough cottage 2x2 by the bazaar", kind = BuildingType.house_rough_cottage,
            tile = int2(141, 140), size = 2, population = 34, stored = [(Resource.gamemeat, 185)],
            water_supply = 85, temple_osiris = 86, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 1x1 by the bazaar", kind = BuildingType.house_rough_cottage,
            tile = int2(141, 142), population = 13, stored = [(Resource.gamemeat, 75)], water_supply = 85,
            temple_osiris = 52, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 1x1 by the bazaar", kind = BuildingType.house_rough_cottage,
            tile = int2(142, 142), population = 13, stored = [(Resource.gamemeat, 75)], water_supply = 85,
            temple_osiris = 52, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 2x2 by the bazaar", kind = BuildingType.house_rough_cottage,
            tile = int2(141, 143), size = 2, population = 33, stored = [(Resource.gamemeat, 155)],
            water_supply = 85, temple_osiris = 52, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 2x2 by the granary", kind = BuildingType.house_rough_cottage,
            tile = int2(141, 145), size = 2, population = 29, stored = [(Resource.gamemeat, 156)],
            water_supply = 86, temple_osiris = 53, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 1x1 by the granary", kind = BuildingType.house_rough_cottage,
            tile = int2(141, 147), population = 13, stored = [(Resource.gamemeat, 75)], water_supply = 86,
            temple_osiris = 53, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 1x1 by the granary", kind = BuildingType.house_rough_cottage,
            tile = int2(142, 147), population = 13, stored = [(Resource.gamemeat, 74)], water_supply = 86,
            temple_osiris = 53, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 1x1 by the granary", kind = BuildingType.house_rough_cottage,
            tile = int2(141, 148), population = 13, stored = [(Resource.gamemeat, 75)], water_supply = 87,
            temple_osiris = 54, house_happiness = 70)
        m.map_buildings.add(hint = "rough cottage 1x1 by the granary", kind = BuildingType.house_rough_cottage,
            tile = int2(142, 148), population = 13, stored = [(Resource.gamemeat, 74)], water_supply = 87,
            temple_osiris = 54, house_happiness = 70)
        m.map_buildings.add(hint = "bazaar by the firehouse", kind = BuildingType.bazaar, tile = int2(143, 140),
            stored = [(Resource.gamemeat, 33)])
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(148, 140))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(148, 141))
        m.map_buildings.add(hint = "police station by the architect post", kind = BuildingType.police_station,
            tile = int2(148, 142))
        m.map_buildings.add(hint = "large statue by the bazaar", kind = BuildingType.large_statue,
            tile = int2(144, 136), orientation = 2, variation = 0)
        m.map_buildings.add(hint = "large statue by the bazaar", kind = BuildingType.large_statue,
            tile = int2(140, 136), orientation = 2, variation = 0)
        m.map_buildings.add(hint = "temple complex osiris by the bazaar", kind = BuildingType.temple_complex_osiris,
            tile = int2(135, 138), orientation = 2)
        m.map_buildings.add(hint = "family mansion by the water supply", kind = BuildingType.family_mansion,
            tile = int2(149, 159))
        m.map_buildings.add(hint = "water supply by the family mansion", kind = BuildingType.water_supply,
            tile = int2(149, 157))
        m.map_buildings.add(hint = "small statue by the granary", kind = BuildingType.small_statue,
            tile = int2(136, 173), orientation = 3, variation = 1)
        m.map_buildings.add(hint = "small statue by the granary", kind = BuildingType.small_statue,
            tile = int2(136, 171), orientation = 3, variation = 1)
        m.map_buildings.add(hint = "altar amon of the temple complex osiris",
            kind = BuildingType.temple_complex_altar_amon, tile = int2(136, 144))
        m.map_buildings.add(hint = "oracle thoth of the temple complex osiris",
            kind = BuildingType.temple_complex_oracle_thoth, tile = int2(135, 140))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Thinis", kind = EmpireCity.ours, idx = 11, pos = int2(687, 871),
            produces = [Resource.chickpeas, Resource.gamemeat, Resource.clay, Resource.pottery, Resource.barley,
                Resource.beer, Resource.stone], buys = [(Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(811, 968), route = 1,
            cost_to_open = 240,
            sells = [(Resource.clay, 4000), (Resource.pottery, 2500), (Resource.stone, 1500),
                (Resource.limestone, 1500), (Resource.granite, 1500), (Resource.copper, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(545, 487),
            route = 2, cost_to_open = 840, by_sea = true,
            sells = [(Resource.chickpeas, 4000), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 4000), (Resource.barley, 4000),
                (Resource.beer, 2500), (Resource.luxury_goods, 4000)])
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(795, 1191),
            route = 3, cost_to_open = 475,
            sells = [(Resource.gamemeat, 1500), (Resource.gems, 2500), (Resource.timber, 2500),
                (Resource.granite, 2500), (Resource.sandstone, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 4000), (Resource.beer, 2500), (Resource.reeds, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(534, 626),
            route = 4, cost_to_open = 580, by_sea = true,
            sells = [(Resource.figs, 4000), (Resource.clay, 4000), (Resource.beer, 2500), (Resource.flax, 2500)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(792, 1018), route = 5,
            cost_to_open = 280,
            sells = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.flax, 2500),
                (Resource.linen, 2500)], buys = [(Resource.papyrus, 2500)])
        m.cities.add(name = "Sauty", kind = EmpireCity.egyptian_trading, idx = 10, pos = int2(627, 801), route = 8,
            cost_to_open = 140, sells = [(Resource.pomegranates, 2500)], buys = [(Resource.chickpeas, 2500)])
        m.cities.add(name = "Khmun", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(577, 758), route = 9,
            cost_to_open = 180, sells = [(Resource.linen, 2500), (Resource.stone, 2500)],
            buys = [(Resource.pottery, 4000), (Resource.timber, 1500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian, idx = 5, pos = int2(628, 1116), route = 6)
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 0, pos = int2(349, 1037), route = 7)
        m.cities.add(name = "Kerma", kind = EmpireCity.egyptian, idx = 4, pos = int2(732, 1491), route = 10)
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 3, pos = int2(896, 233), route = 11,
            by_sea = true)

        m.routes.add(route = 1, points = [
            (804, 961), (779, 947), (769, 945), (754, 935), (744, 929), (730, 924), (721, 919), (708, 898),
            (710, 890)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (568, 508), (584, 523), (587, 532), (589, 543), (593, 556), (590, 559), (592, 578), (594, 589),
            (601, 595), (601, 611), (586, 630), (584, 645), (572, 669), (570, 682), (570, 709), (565, 718),
            (573, 731), (584, 738), (587, 754), (595, 795), (613, 813), (624, 814), (655, 835), (656, 842),
            (676, 853), (678, 863), (710, 889)
        ])
        m.routes.add(route = 3, points = [
            (817, 1206), (839, 1197), (855, 1188), (866, 1178), (874, 1164), (877, 1142), (870, 1119), (870, 1108),
            (874, 1102), (869, 1094), (868, 1086), (870, 1070), (866, 1062), (860, 1056), (854, 1050), (855, 1040),
            (849, 1031), (846, 1026), (844, 1016), (828, 1002), (809, 966), (796, 958), (778, 947), (769, 946),
            (750, 932), (734, 926), (726, 924), (722, 919), (707, 897), (708, 891)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (554, 645), (562, 661), (558, 671), (558, 685), (559, 696), (561, 705), (556, 716), (559, 725),
            (567, 734), (573, 753), (583, 772), (591, 783), (596, 796), (607, 807), (623, 813), (642, 819),
            (656, 845), (670, 852), (682, 864), (688, 885), (708, 892)
        ])
        m.routes.add(route = 5, points = [
            (810, 1036), (803, 1004), (801, 976), (794, 957), (781, 948), (770, 946), (745, 930), (726, 925),
            (717, 913), (704, 896)
        ])
        m.routes.add(route = 6, points = [(128, 844), (127, 920)])
        m.routes.add(route = 7, points = [(153, 846), (152, 916), (152, 916)])
        m.routes.add(route = 8, points = [
            (645, 820), (659, 836), (665, 842), (675, 847), (677, 857), (688, 870), (704, 884), (711, 894)
        ])
        m.routes.add(route = 9, points = [
            (603, 780), (620, 798), (626, 814), (639, 824), (654, 834), (657, 844), (674, 853), (683, 864),
            (700, 881), (711, 894)
        ])
        m.routes.add(route = 10, points = [
            (865, 1357), (868, 1323), (869, 1306), (877, 1289), (881, 1275), (894, 1248), (897, 1235), (899, 1223),
            (885, 1212), (885, 1203), (889, 1196), (888, 1181), (879, 1165), (873, 1158), (877, 1141), (871, 1117),
            (870, 1108), (874, 1102), (868, 1088), (868, 1068), (861, 1057), (844, 1047), (810, 1037)
        ])
        m.routes.add(route = 11, by_sea = true, points = [
            (893, 1351), (872, 1307), (882, 1275), (895, 1246), (899, 1224), (885, 1213), (887, 1203), (890, 1194),
            (877, 1162), (878, 1137), (872, 1109), (874, 1106), (875, 1103), (870, 1093), (870, 1068), (855, 1042),
            (845, 1027), (832, 1003), (826, 984)
        ])

        m.ornaments.add(pos = int2(534, 423), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(414, 645), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(483, 512), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(777, 1338), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(519, 489), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(596, 441), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(825, 889), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(723, 912), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(842, 1086), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(507, 553), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(571, 595), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(514, 526), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(597, 531), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(777, 1198), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(381, 1037), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(621, 546), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_thinis"
        t.image_packs.set([Pack.enemy_nubian, Pack.enemy_egyptian])
        t.empire_map = 23
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_59(t)
        self.events_60_to_64(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.gift(0, Resource.copper, amount_range = int2(10, 12), year = 2, month = Month.february, city = "Waset")
        t.gift(1, Resource.beer, amount_range = int2(8, 10), year = 2, month = Month.may, city = "Henen-nesw")
        t.request(2, Resource.chickpeas, 10, or_resources = [Resource.gamemeat], year = 5, month = Month.february,
            months = 10, subtype = EventSubtype.famine, city = "Waset", ok = 3, refused = 4, late = 5)
        t.reputation(3, 2, delay = 11)
        t.reputation(4, -5, delay = 11, ok = 6)
        t.reputation(5, -2, delay = 35, ok = 6)
        t.gift(6, Resource.copper, 16, delay = 1, city = "Henen-nesw")
        t.request(7, Resource.deben, amount_range = int2(100, 150), year = 6, months = 2,
            subtype = EventSubtype.city_generic_trouble, city = "Henen-nesw", ok = 26,
            ok_reason = EventReason.direct_result, refused = 25, refused_reason = EventReason.direct_result,
            late = 26)
        t.city_status(8, EventSubtype.lost_trade_route, delay = 2, city = "Henen-nesw", ok = 9)
        t.city_status(9, EventSubtype.lost_trade_route, delay = 1, city = "Sauty", ok = 10)
        t.city_status(10, EventSubtype.lost_trade_route, delay = 1, city = "Khmun", ok = 19)
        t.city_status(11, EventSubtype.lost_trade_route, delay = 1, city = "Waset", ok = 12)
        t.city_status(12, EventSubtype.lost_trade_route, delay = 2, city = "Men-nefer", ok = 13)
        t.city_status(13, EventSubtype.lost_trade_route, delay = 1, city = "Dunqul Oasis", ok = 14)
        t.request(14, Resource.beer, or_resources = [Resource.pottery], amount_range = int2(16, 24), delay = 3,
            months = 10, city = "Waset", ok = 15, refused = 18, late = 64)
        t.city_status(15, EventSubtype.new_trade_route, delay = 11, city = "Waset", ok = 16)
        t.city_status(16, EventSubtype.new_trade_route, delay = 1, city = "Men-nefer", ok = 17)
        t.city_status(17, EventSubtype.new_trade_route, delay = 1, city = "Dunqul Oasis", ok = 19)
        t.reputation(18, -10, delay_range = int2(9, 11), ok = 14)
        t.invasion(19, EventInvader.egypt, amount_range = int2(32, 48), delay = 1, months = 4, point = 1, ok = 27)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.invasion(20, EventInvader.enemy, amount_range = int2(24, 32), year = 7, months = 10, point = 10,
            warships = 1, ok = 28)
        t.request(21, Resource.troops, 120, year = 1, month = Month.august, months = 2,
            subtype = EventSubtype.distant_battle, city = "Nekhen", ok = 22, refused = 22, late = 22, defeat = 22)
        t.city_status(22, EventSubtype.city_fell_to_enemy, delay = 1, city = "Nekhen", ok = 23)
        t.city_status(23, EventSubtype.lost_trade_route, delay = 1, city = "Nekhen")
        t.reputation(24, -5, delay = 1)
        t.reputation(25, amount_range = int2(5, 8), delay = 3, ok = 8)
        t.reputation(26, amount_range = int2(-11, -7), delay = 3, ok = 11)
        t.reputation(27, 10, delay = 1, ok = 30)
        t.reputation(28, 5, delay = 1)
        t.reputation(29, 5, delay = 1, ok = 30)
        t.request(30, Resource.beer, or_resources = [Resource.pottery], amount_range = int2(20, 40), delay = 1,
            months = 12, city = "Waset", ok = 31, refused = 32, late = 33)
        t.reputation(31, 5, delay = 13)
        t.reputation(32, amount_range = int2(-24, -14), delay = 13)
        t.reputation(33, amount_range = int2(-9, -4), delay = 37)
        t.city_status(34, EventSubtype.city_under_siege, year = 10, month = Month.april, months = 4,
            city = "Men-nefer", ok = 35)
        t.request(35, Resource.troops, 48, months = 6, subtype = EventSubtype.city_asks_for_troops,
            city = "Men-nefer", ok = 36, refused = 39, late = 41, defeat = 41)
        t.city_status(36, EventSubtype.new_trade_route, delay = 2, city = "Men-nefer", ok = 37)
        t.reputation(37, 5, ok = 38)
        t.invasion(38, EventInvader.enemy, amount_range = int2(16, 32), delay = 1, months = 4, point = 10,
            warships = 2, ok = 43)
        t.reputation(39, -20, delay = 2, ok = 40, ok_reason = EventReason.direct_result)
    }

    function events_40_to_59(var t : mission_timeline_t) {
        t.invasion(40, EventInvader.egypt, 72, delay = 3, months = 2, point = 10, warships = 4, ok = 42)
        t.reputation(41, -10, delay = 3, ok = 35)
        t.request(42, Resource.copper, 30, or_resources = [Resource.weapons], delay = 10, months = 4,
            subtype = EventSubtype.city_generic_trouble, city = "Henen-nesw", ok = 40, refused = 38, late = 43)
        t.invasion(43, EventInvader.egypt, amount_range = int2(32, 48), delay = 1, months = 4, point = 9,
            warships = 4, ok = 44)
        t.reputation(44, 5, delay = 1)
        t.reputation(45, -5, delay = 1)
        t.request(46, Resource.troops, 60, year = 14, month = Month.may, months = 3,
            subtype = EventSubtype.distant_battle, city = "Men-nefer", ok = 47, refused = 50, late = 54, defeat = 54)
        t.invasion(47, EventInvader.egypt, 32, delay = 4, months = 1, point = 2, ok = 48)
        t.invasion(48, EventInvader.enemy, 48, delay = 1, months = 2, point = 10, warships = 3, ok = 49)
        t.reputation(49, 5, delay = 1)
        t.reputation(50, -25, delay = 4, ok = 51)
        t.invasion(51, EventInvader.egypt, 72, delay = 1, months = 2, point = 9, warships = 5, ok = 52)
        t.invasion(52, EventInvader.enemy, 48, delay = 1, months = 2, point = 13, warships = 3, ok = 53)
        t.reputation(53, 5)
        t.reputation(54, -12, delay = 4)
        t.request(55, Resource.troops, 48, year = 17, recurring = true, months = 6,
            subtype = EventSubtype.city_asks_for_troops, city = "Dunqul Oasis", ok = 56, refused = 57)
        t.reputation(56, 5, delay = 7)
        t.reputation(57, -22, delay = 7)
        t.reputation(58, -12, year = 7, recurring = true)
        t.city_status(59, EventSubtype.city_fell_to_enemy, year = 3, city = "Kerma")
    }

    function events_60_to_64(var t : mission_timeline_t) {
        t.demand_rises(60, Resource.pottery, year = 3, month = Month.august, city = "Men-nefer")
        t.invasion(61, EventInvader.enemy, amount_range = int2(16, 32), year = 5, recurring = true, months = 5,
            point = 3, point_range = int2(3, 4))
        t.invasion(62, EventInvader.egypt, 50, by_favour = true, months = 9, point = 2, ok = 63,
            ok_reason = EventReason.specific)
        t.invasion(63, EventInvader.egypt, 50, point = 3)
        t.reputation(64, -5, delay = 6, ok = 14)
    }
}
