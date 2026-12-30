module m_010_saqqara

require mission_base

// Mission 10 — Saqqara, "The First Pyramid". Rank 1 (Village Noble).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - Request 12 comes from a city that is not on the map; its messages name Abu, as in the original. An empty name in
//   cities stands for such a city.
[mission(id = 10)]
struct Saqqara : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Saqqara"
        m.map_file = "data/maps/m_010_saqqara.map"
        m.briefing_speech = "Voice/Mission/210_mission.mp3"
        m.victory_speech = "Voice/Mission/210_victory.mp3"

        m.choice_title = int2(144, 28)
        m.choice.add(id = 11, name = "Serabit Khadim", tooltip = int2(144, 29), pos = int2(620, 420))
        m.choice.add(id = 12, name = "Meidum", tooltip = int2(144, 30), pos = int2(640, 480))

        m.player_rank = 1
        m.initial_funds.set(24000, 12000, 12000, 12000, 9000)
        m.rescue_loans.set(10400, 7000, 5200, 3500, 2800)
        m.debt_interest.set(4, 6, 8, 10, 12)
        m.env.hide_nilometer = true

        m.goals.population = 3500
        m.goals.prosperity = 15
        m.goals.monuments = 19
        m.goals.kingdom = 50
        m.goals.housing_level = 10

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
            BuildingType.fort_charioteers, BuildingType.fort_archers, BuildingType.fort_infantry,
            BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_bast, BuildingType.shrine_bast, BuildingType.temple_complex_seth,
            BuildingType.temple_complex_altar_anubis, BuildingType.temple_complex_oracle_sekhmet,
            BuildingType.pomegranates_farm, BuildingType.stone_quarry, BuildingType.gold_mine, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.medium_stepped_pyramid,
            BuildingType.small_mastaba, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])

        m.entry_point = int2(130, 123)
        m.exit_point = int2(41, 44)
        m.river_entry_point = int2(159, 94)
        m.river_exit_point = int2(157, 96)
        m.predators.add(tile = int2(81, 152), animal = FigureType.hyena, count = 5, radius = 16)
        m.prey.add(tile = int2(50, 73), animal = FigureType.ostrich, count = 5, radius = 16)
        m.prey.add(tile = int2(93, 116), animal = FigureType.ostrich, count = 5, radius = 16)
        m.prey.add(tile = int2(138, 96), animal = FigureType.ostrich, count = 5, radius = 16)
        m.prey.add(tile = int2(154, 77), animal = FigureType.ostrich, count = 5, radius = 16)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Saqqara", kind = EmpireCity.ours, idx = 8, pos = int2(523, 539),
            produces = [Resource.pomegranates, Resource.gamemeat, Resource.stone],
            buys = [(Resource.clay, NO_LIMIT), (Resource.bricks, NO_LIMIT), (Resource.pottery, NO_LIMIT),
                (Resource.timber, NO_LIMIT), (Resource.reeds, NO_LIMIT), (Resource.papyrus, NO_LIMIT),
                (Resource.limestone, NO_LIMIT)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 5, pos = int2(552, 467),
            route = 1, cost_to_open = 150, sells = [(Resource.pottery, 4000), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 4000),
                (Resource.beer, 1500), (Resource.luxury_goods, 4000)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(618, 1362),
            route = 2, cost_to_open = 645, sells = [(Resource.luxury_goods, 4000), (Resource.timber, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 1500),
                (Resource.papyrus, 2500), (Resource.copper, 4000)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(726, 1493), route = 3,
            cost_to_open = 780, by_sea = true, sells = [(Resource.luxury_goods, 4000)],
            buys = [(Resource.linen, 4000), (Resource.luxury_goods, 4000)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 4,
            cost_to_open = 500,
            sells = [(Resource.grain, 2500), (Resource.straw, 4000), (Resource.flax, 2500), (Resource.linen, 4000),
                (Resource.gems, 2500), (Resource.granite, 1500), (Resource.sandstone, 2500)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.reeds, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Abedju", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(696, 907), route = 5,
            cost_to_open = 350, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.barley, 2500), (Resource.beer, 1500), (Resource.linen, 4000),
                (Resource.stone, 2500)],
            buys = [(Resource.gamemeat, 1500), (Resource.clay, 1500), (Resource.bricks, 1500),
                (Resource.timber, 1500), (Resource.papyrus, 2500), (Resource.limestone, 1500),
                (Resource.granite, 2500), (Resource.sandstone, 1500)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(837, 1072), route = 6,
            cost_to_open = 400, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500),
                (Resource.reeds, 1500), (Resource.papyrus, 2500), (Resource.granite, 4000)],
            buys = [(Resource.bricks, 4000), (Resource.linen, 2500), (Resource.gems, 2500),
                (Resource.luxury_goods, 4000), (Resource.timber, 2500)])
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 4, pos = int2(22, 341))
        m.cities.add(name = "Nubt", kind = EmpireCity.egyptian, idx = 7, pos = int2(800, 933))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 10, pos = int2(891, 68))

        m.routes.add(route = 1, points = [
            (568, 512), (585, 527), (587, 540), (590, 557), (583, 570), (573, 567), (546, 569)
        ])
        m.routes.add(route = 2, points = [
            (634, 1382), (643, 1337), (638, 1253), (637, 1190), (438, 1090), (384, 1074), (361, 1015), (350, 848),
            (361, 779), (400, 704), (496, 587), (527, 571), (543, 570)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (750, 1509), (732, 1489), (732, 1485), (709, 1483), (704, 1471), (695, 1463), (718, 1455), (731, 1442),
            (790, 1385), (791, 1373), (802, 1351), (843, 1308), (863, 1319), (882, 1298), (890, 1262), (903, 1248),
            (905, 1227), (889, 1216), (889, 1187), (887, 1142), (875, 1117), (855, 1089), (867, 1052), (855, 1022),
            (830, 1008), (812, 989), (820, 954), (792, 924), (771, 934), (761, 922), (761, 912), (744, 914),
            (716, 900), (716, 888), (701, 884), (679, 860), (674, 851), (656, 841), (649, 828), (613, 816),
            (596, 791), (600, 777), (584, 757), (585, 740), (565, 719), (576, 662), (586, 644), (587, 630),
            (601, 609), (542, 558)
        ])
        m.routes.add(route = 4, points = [
            (889, 1177), (879, 1156), (887, 1140), (878, 1116), (880, 1103), (857, 1087), (861, 1051), (861, 1031),
            (845, 1017), (833, 1013), (821, 996), (818, 979), (817, 957), (786, 932), (773, 937), (759, 915),
            (752, 914), (717, 929), (722, 892), (714, 887), (677, 864), (669, 852), (648, 840), (640, 825),
            (592, 796), (595, 776), (587, 758), (564, 721), (559, 704), (566, 651), (571, 624), (569, 612),
            (581, 601), (563, 592), (544, 565)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (711, 927), (705, 888), (679, 867), (675, 856), (652, 842), (651, 833), (636, 826), (625, 823),
            (622, 820), (600, 805), (592, 795), (575, 767), (573, 752), (566, 736), (567, 712), (570, 686),
            (570, 663), (584, 643), (585, 626), (596, 609), (598, 598), (591, 588), (589, 573), (547, 566)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (856, 1089), (876, 1068), (863, 1051), (848, 1029), (835, 1014), (825, 994), (811, 987), (818, 964),
            (788, 928), (761, 934), (758, 918), (745, 916), (721, 898), (721, 891), (713, 886), (704, 886),
            (676, 851), (656, 839), (655, 831), (641, 821), (623, 816), (598, 797), (599, 777), (588, 759),
            (588, 738), (564, 719), (560, 707), (562, 697), (560, 668), (572, 630), (569, 616), (580, 602),
            (547, 569)
        ])

        m.ornaments.add(pos = int2(507, 492), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(669, 889), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(844, 1098), image = "pharaoh_general/empire_bits_00119")

        m.add_region_labels()
        m.move_label("#canaan", int2(853, 327))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_history_saqqara"
        t.image_packs.set([Pack.mastaba, Pack.stepped_pyramid, Pack.temple_seth, Pack.enemy_egyptian])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open

        t.reputation(0, amount_range = int2(5, 12), delay_range = int2(1, 8))
        t.reputation(1, amount_range = int2(-11, -3), delay_range = int2(1, 6))
        t.wages(2, amount_range = int2(5, 14), delay = 2)
        t.wages(3, amount_range = int2(-13, -4), delay = 2)
        t.price(4, Resource.luxury_goods, amount_range = int2(8, 12), delay = 6)
        t.price(5, Resource.chickpeas, amount_range = int2(-9, -5), delay = 2)
        t.demand_rises(6, Resource.luxury_goods, delay = 2, city = "Men-nefer")
        t.demand_falls(7, Resource.luxury_goods, delay = 1, city = "Men-nefer")
        t.demand_rises(8, Resource.luxury_goods, delay_range = int2(2, 5), city = "Kerma")
        t.demand_falls(9, Resource.luxury_goods, delay_range = int2(1, 5), city = "Kerma")
        t.demand_rises(10, Resource.luxury_goods, delay_range = int2(2, 4))
        t.demand_falls(11, Resource.luxury_goods, delay_range = int2(2, 4))
        t.request(12, Resource.luxury_goods, amount_range = int2(2, 5), year_range = int2(8, 15), month = Month.may,
            recurring = true, months = 9, ok = 10, refused = 11, late = 11)
        t.request(13, Resource.deben, amount_range = int2(500, 800), year = 4, month = Month.november, months = 2,
            city = "Men-nefer", sender = EventSender.pharaoh, ok = 0, refused = 1)
        t.request(14, Resource.stone, amount_range = int2(6, 12), year = 10, month = Month.july, recurring = true,
            months = 6, city = "Men-nefer", sender = EventSender.pharaoh, ok = 0, refused = 1, late = 0)
        t.request(15, Resource.gamemeat, amount_range = int2(3, 6), year_range = int2(12, 20), month = Month.october,
            recurring = true, months = 3, cities = ["Men-nefer", "Selima Oasis", "Kerma", "Abu", "Abedju", "Behdet"],
            sender = EventSender.pharaoh, ok = 0, refused = 1, late = 0)
        t.request(16, Resource.stone, amount_range = int2(8, 11), year_range = int2(20, 22), month = Month.february,
            months = 5, cities = ["Men-nefer", "Selima Oasis", "Kerma", "Abu", "Abedju", "Behdet", ""],
            sender = EventSender.pharaoh, ok = 0, refused = 1, late = 1)
        t.event(17, EventType.gold_mine_collapse, year_range = int2(4, 8), recurring = true,
            amount_range = int2(5, 10))
        t.gift(18, Resource.pomegranates, amount_range = int2(10, 20), year_range = int2(2, 8), city = "Selima Oasis",
            ok = 20, refused = 19, late = 1)
        t.demand_falls(19, Resource.timber, delay_range = int2(1, 5), city = "Selima Oasis")
        t.demand_rises(20, Resource.timber, delay = 1, city = "Selima Oasis")
        t.request(21, Resource.gamemeat, amount_range = int2(5, 8), year = 1, month = Month.december, months = 4,
            city = "Men-nefer", sender = EventSender.pharaoh, ok = 0, refused = 1, late = 0)
        t.wages(22, amount_range = int2(5, 12), year_range = int2(25, 27), month = Month.june)
        t.wages(23, amount_range = int2(-4, -1), year_range = int2(1, 10), recurring = true)
        t.event(24, EventType.contaminated_water, delay_range = int2(1, 6))
        t.event(25, EventType.gold_mine_collapse, year_range = int2(12, 20), month = Month.november, recurring = true,
            amount_range = int2(5, 10), ok = 24)
        t.event(26, EventType.land_trade_problem, year_range = int2(6, 8), recurring = true)
        t.request(27, Resource.gamemeat, 5, year_range = int2(30, 35), recurring = true, months = 3,
            cities = ["Men-nefer", "Selima Oasis", "Kerma", "Abu", "Abedju"], ok = 0, refused = 1, late = 1)
        t.request(28, Resource.luxury_goods, amount_range = int2(5, 10), year_range = int2(25, 45),
            month = Month.september, recurring = true, months = 6, city = "Kerma", ok = 8, refused = 9, late = 1)
        t.request(29, Resource.luxury_goods, amount_range = int2(5, 12), year_range = int2(36, 48), month = Month.may,
            recurring = true, months = 6, city = "Men-nefer", ok = 6, refused = 7, late = 1)
        t.invasion(30, EventInvader.pharaoh, amount_range = int2(45, 70), by_favour = true, months = 9, point = 3,
            point_range = int2(1, 8))
    }
}
