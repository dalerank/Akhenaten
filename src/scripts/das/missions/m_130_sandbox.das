module m_130_sandbox

require mission_base

// Mission 130 — Sandbox (Cleopatra map Sandbox.map), "Just city-building", custom mission. Rank 9 (Vizier).
//
// - Open play: no goals, no win check, the kingdom rating stays fixed.
// - The building list is what the original's building menu enables for this map: the map's editor flags (no walls,
//   towers, gatehouses, recruiter, forts, academy, chariot maker, warship or transport wharf), the goods Menat Khufu
//   sells and rank 9 (city palace, dynasty mansion). No guilds: the original shows them only for a monument.
// - The events are the map's own (tag = index in the map) and replace the ones saved in it. An event finds its city
//   by the route in "point". Years and the good of the last one are the values saved in the map; the original rolls
//   them again at the start (y12 from 9..12, y18 15..18, y25 19..28, y30 29..38, y45 39..48, y54 50..74, chickpeas
//   7..9, granite 9..13; the good is limestone or granite).
[mission(id = 130)]
struct Sandbox : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Sandbox"

        m.player_rank = 9
        m.initial_funds.set(40000, 26667, 20000, 13333, 10667)
        m.rescue_loans.set(20000, 13333, 10000, 6667, 5333)
        m.debt_interest.set(20, 20, 20, 20, 20)

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.city_palace, BuildingType.dynasty_mansion, BuildingType.well, BuildingType.water_supply,
            BuildingType.apothecary, BuildingType.physician, BuildingType.dentist, BuildingType.mortuary,
            BuildingType.water_lift, BuildingType.irrigation_ditch, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.chickpeas_farm, BuildingType.cattle_ranch,
            BuildingType.clay_pit, BuildingType.gemstone_mine, BuildingType.gold_mine, BuildingType.wood_cutters,
            BuildingType.reed_gatherer, BuildingType.fishing_wharf, BuildingType.shipwright,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.jewels_workshop, BuildingType.bricks_workshop,
            BuildingType.weaponsmith, BuildingType.work_camp, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.dock, BuildingType.temple_osiris, BuildingType.shrine_osiris,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_bast, BuildingType.shrine_bast, BuildingType.temple_complex_osiris,
            BuildingType.temple_complex_altar_amon, BuildingType.temple_complex_oracle_thoth,
            BuildingType.festival_square, BuildingType.scribal_school, BuildingType.library, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.zoo, BuildingType.gardens,
            BuildingType.plaza, BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue
        ])

        m.entry_point = int2(112, 222)
        m.exit_point = int2(205, 131)
        m.river_entry_point = int2(214, 122)
        m.river_exit_point = int2(4, 110)
        m.fishing_points.set([
            (203, 120), (188, 119), (171, 118), (153, 117), (134, 115), (115, 114), (91, 113), (66, 112)
        ])
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 0, pos = int2(874, 1158), route = 10,
            cost_to_open = 675, sells = [(Resource.grain, 4000), (Resource.flax, 4000)],
            buys = [(Resource.clay, 4000), (Resource.pottery, 4000), (Resource.linen, 4000), (Resource.reeds, 4000),
                (Resource.papyrus, 4000)])
        m.cities.add(name = "Abedju", kind = EmpireCity.egyptian, idx = 1, pos = int2(696, 907), route = 6,
            cost_to_open = 225,
            sells = [(Resource.fish, 4000), (Resource.barley, 4000), (Resource.beer, 4000), (Resource.linen, 4000)],
            buys = [(Resource.clay, 4000), (Resource.bricks, 4000), (Resource.pottery, 0), (Resource.timber, 4000),
                (Resource.papyrus, 4000)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian, idx = 2, pos = int2(836, 1069), route = 9,
            cost_to_open = 450,
            sells = [(Resource.fish, 4000), (Resource.clay, 4000), (Resource.pottery, 4000), (Resource.beer, 4000),
                (Resource.reeds, 4000), (Resource.papyrus, 4000)],
            buys = [(Resource.bricks, 4000), (Resource.linen, 4000), (Resource.gems, 4000),
                (Resource.luxury_goods, 4000), (Resource.timber, 4000)])
        m.cities.add(name = "Buhen", kind = EmpireCity.foreign, idx = 3, pos = int2(766, 1345))
        m.cities.add(name = "Byblos", kind = EmpireCity.egyptian, idx = 4, pos = int2(891, 68), route = 3,
            cost_to_open = 950, by_sea = true,
            sells = [(Resource.luxury_goods, 4000), (Resource.timber, 4000), (Resource.copper, 4000)],
            buys = [(Resource.meat, 0)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian, idx = 5, pos = int2(349, 1037), route = 8,
            cost_to_open = 400, sells = [(Resource.luxury_goods, 4000), (Resource.timber, 4000)],
            buys = [(Resource.meat, 4000), (Resource.weapons, 0), (Resource.linen, 4000), (Resource.gems, 0),
                (Resource.luxury_goods, 4000), (Resource.papyrus, 4000)])
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian, idx = 6, pos = int2(795, 1191))
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian, idx = 7, pos = int2(534, 626), route = 5,
            cost_to_open = 250, by_sea = true,
            sells = [(Resource.clay, 1500), (Resource.beer, 1500), (Resource.flax, 1500)],
            buys = [(Resource.fish, 0), (Resource.straw, 0), (Resource.bricks, 0), (Resource.timber, 0)])
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 8, pos = int2(896, 233))
        m.cities.add(name = "Kebet", kind = EmpireCity.egyptian, idx = 9, pos = int2(829, 900), route = 7,
            cost_to_open = 450, sells = [(Resource.clay, 4000), (Resource.pottery, 4000), (Resource.copper, 4000)],
            buys = [(Resource.straw, 0), (Resource.bricks, 0), (Resource.beer, 0)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 10, pos = int2(732, 1491), route = 11,
            cost_to_open = 1225, sells = [(Resource.luxury_goods, 4000)], buys = [(Resource.linen, 4000)])
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian, idx = 11, pos = int2(567, 1048))
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian, idx = 12, pos = int2(572, 592), route = 4,
            cost_to_open = 150, sells = [(Resource.clay, 2500), (Resource.pottery, 1500)],
            buys = [(Resource.barley, 1500), (Resource.beer, 1500), (Resource.linen, 2500),
                (Resource.papyrus, 1500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 13, pos = int2(545, 487),
            route = 2, cost_to_open = 300, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.chickpeas, 2500), (Resource.barley, 2500), (Resource.beer, 2500),
                (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.ours, idx = 14, pos = int2(578, 720),
            produces = [Resource.grain, Resource.meat, Resource.chickpeas, Resource.fish, Resource.clay,
                Resource.barley, Resource.flax, Resource.gems, Resource.timber, Resource.reeds],
            buys = [(Resource.bricks, NO_LIMIT), (Resource.limestone, NO_LIMIT), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Waset", kind = EmpireCity.pharaoh_trading, idx = 16, pos = int2(811, 968), route = 1,
            cost_to_open = 500, by_sea = true, sells = [(Resource.clay, 2500), (Resource.pottery, 2500)],
            buys = [(Resource.weapons, 0), (Resource.beer, 0), (Resource.linen, 0), (Resource.papyrus, 0)])

        m.routes.add(route = 1, by_sea = true, points = [
            (832, 997), (817, 965), (819, 956), (829, 946), (824, 924), (814, 907), (801, 920), (794, 919),
            (775, 935), (760, 922), (761, 914), (746, 919), (719, 898), (718, 887), (702, 884), (677, 864),
            (677, 855), (652, 841), (654, 833), (641, 823), (632, 824), (622, 815), (613, 815), (595, 793),
            (596, 777), (593, 748)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (565, 505), (584, 525), (584, 534), (592, 545), (589, 561), (592, 581), (589, 614), (584, 627),
            (583, 645), (572, 664), (571, 682), (568, 712), (566, 714), (568, 728), (590, 745)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (904, 88), (874, 105), (839, 284), (824, 305), (774, 335), (702, 348), (641, 355), (614, 389),
            (604, 397), (591, 398), (587, 404), (590, 408), (586, 423), (573, 433), (564, 457), (556, 483),
            (578, 528), (580, 547), (584, 551), (585, 585), (578, 644), (566, 666), (562, 719), (569, 740),
            (592, 747)
        ])
        m.routes.add(route = 4, points = [
            (593, 609), (590, 636), (590, 647), (580, 664), (577, 708), (573, 721), (592, 743)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (553, 646), (561, 669), (560, 698), (558, 714), (573, 754), (575, 766), (584, 776), (585, 786),
            (594, 795), (600, 777), (588, 767), (591, 746)
        ])
        m.routes.add(route = 6, points = [(710, 922), (661, 878), (604, 817), (605, 784), (600, 748)])
        m.routes.add(route = 7, points = [
            (848, 915), (823, 893), (810, 859), (799, 822), (786, 783), (780, 752), (764, 722), (698, 697),
            (661, 712), (643, 721), (602, 743)
        ])
        m.routes.add(route = 8, points = [(367, 1052), (595, 747)])
        m.routes.add(route = 9, points = [
            (848, 1081), (821, 1028), (801, 979), (777, 942), (767, 913), (615, 787), (598, 745)
        ])
        m.routes.add(route = 10, points = [
            (888, 1175), (882, 1155), (887, 1138), (880, 1121), (878, 1108), (882, 1100), (875, 1089), (879, 1078),
            (877, 1062), (863, 1049), (864, 1036), (829, 994), (817, 964), (822, 946), (815, 917), (797, 927),
            (784, 939), (770, 943), (752, 928), (698, 891), (646, 844), (587, 798), (596, 749)
        ])
        m.routes.add(route = 11, points = [
            (743, 1500), (732, 1483), (712, 1483), (692, 1464), (718, 1459), (726, 1439), (749, 1425), (782, 1395),
            (790, 1376), (792, 1353), (809, 1340), (813, 1333), (820, 1323), (845, 1304), (862, 1320), (878, 1303),
            (887, 1268), (899, 1250), (905, 1231), (901, 1219), (890, 1213), (888, 1204), (897, 1200), (892, 1194),
            (887, 1153), (895, 1138), (884, 1116), (891, 1100), (882, 1088), (887, 1066), (872, 1047), (871, 1033),
            (823, 963), (834, 951), (835, 935), (818, 900), (779, 920), (777, 926), (613, 796), (600, 747)
        ])

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.scenario_events.add(event = EventType.city_status_change, year = 1, month = Month.january,
            resource = Resource.grain, amount = 5, months = 2, point = 3, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 1, event = EventType.city_status_change, year = 3, month = Month.february,
            resource = Resource.grain, amount = 7, months = 2, point = 4, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 2, event = EventType.city_status_change, year = 5, month = Month.march,
            resource = Resource.grain, amount = 7, months = 2, point = 5, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 3, event = EventType.city_status_change, year = 12, month = Month.april,
            resource = Resource.grain, amount = 8, months = 2, point = 6, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 4, event = EventType.city_status_change, year = 18, month = Month.may,
            resource = Resource.grain, amount = 6, months = 2, point = 7, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 5, event = EventType.city_status_change, year = 25, month = Month.june,
            resource = Resource.grain, amount = 9, months = 2, point = 8, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 6, event = EventType.city_status_change, year = 30, month = Month.july,
            resource = Resource.grain, amount = 7, months = 2, point = 9, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 7, event = EventType.city_status_change, year = 45, month = Month.august,
            resource = Resource.grain, amount = 9, months = 2, point = 10, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 8, event = EventType.city_status_change, year = 54, month = Month.september,
            resource = Resource.grain, amount = 8, months = 2, point = 11, subtype = EventSubtype.new_trade_route)
        t.scenario_events.add(tag = 9, event = EventType.demand_increase, year = 9, month = Month.october,
            resource = Resource.chickpeas, amount = 5, months = 2, point = 2)
        t.scenario_events.add(tag = 10, event = EventType.demand_increase, year = 9, month = Month.november,
            resource = Resource.granite, amount = 9, months = 2, point = 1)
    }
}
