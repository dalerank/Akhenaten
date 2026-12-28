module m_007_abydos

require mission_tools

// Mission 7 — Abydos (Abedju on the empire map), "The Challenge of the Sea". Rank 3 (Royal Scribe).
//
// - The fish delivered lead to the gift of the beer request, which is there since year 2.
[mission(id = 7)]
struct Abydos : ChainMission {
    function config(var m : mission_config_t) {
        m.title = "Abydos"
        m.map_file = "data/maps/m_007_abydos.map"
        m.briefing_speech = "Voice/Mission/207_mission.mp3"
        m.victory_speech = "Voice/Mission/207_victory.mp3"

        m.choice_title = int2(144, 22)
        m.choice.add(id = 8, name = "Selima", tooltip = int2(144, 23), pos = int2(620, 420))
        m.choice.add(id = 9, name = "Abu", tooltip = int2(144, 24), pos = int2(640, 480))

        m.player_rank = 3
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)

        m.goals.population = 2500
        m.goals.culture = 25
        m.goals.prosperity = 25
        m.goals.monuments = 17
        m.goals.kingdom = 60
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.roadblock, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.village_palace, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.water_supply,
            BuildingType.apothecary, BuildingType.physician, BuildingType.dentist, BuildingType.work_camp,
            BuildingType.flax_farm, BuildingType.barley_farm, BuildingType.booth, BuildingType.juggler_school,
            BuildingType.bandstand, BuildingType.conservatory, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.weaponsmith, BuildingType.scribal_school, BuildingType.clay_pit, BuildingType.reed_gatherer,
            BuildingType.pottery_workshop, BuildingType.weaver_workshop, BuildingType.brewery_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.shipwright,
            BuildingType.fishing_wharf, BuildingType.low_bridge, BuildingType.ferry, BuildingType.warship_wharf,
            BuildingType.transport_wharf, BuildingType.dock, BuildingType.temple_osiris, BuildingType.shrine_osiris,
            BuildingType.bricklayers_guild, BuildingType.small_mastaba, BuildingType.medium_mastaba,
            BuildingType.festival_square, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.senet_house
        ])
        m.init_resources.set([Resource.barley, Resource.flax])

        m.entry_point = int2(3, 66)
        m.exit_point = int2(83, 126)
        m.river_entry_point = int2(129, 61)
        m.river_exit_point = int2(15, 56)
        m.disembark_points.set([(50, 59), (-1, -1), (44, 59)])
        m.fishing_points.set([(95, 66), (76, 65), (110, 71)])
        m.invasion_points_land.set([(66, 5), (2, 69)])
        m.invasion_points_sea.set([(127, 59)])
        m.predators.add(tile = int2(88, 57))
        m.predators.add(tile = int2(74, 71))
        m.predators.add(tile = int2(92, 35))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Abedju", kind = EmpireCity.ours, idx = 0, pos = int2(696, 907),
            produces = [Resource.fish, Resource.barley, Resource.flax, Resource.reeds],
            buys = [(Resource.gamemeat, NO_LIMIT), (Resource.clay, NO_LIMIT), (Resource.bricks, NO_LIMIT),
                (Resource.timber, NO_LIMIT), (Resource.papyrus, NO_LIMIT), (Resource.limestone, NO_LIMIT),
                (Resource.granite, NO_LIMIT), (Resource.sandstone, NO_LIMIT)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(836, 1069), route = 2,
            cost_to_open = 400, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.clay, 4000), (Resource.pottery, 2500), (Resource.beer, 2500),
                (Resource.reeds, 2500), (Resource.papyrus, 2500), (Resource.granite, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.linen, 4000), (Resource.gems, 2500),
                (Resource.luxury_goods, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(891, 68), route = 5,
            cost_to_open = 1000, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.gems, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 3, pos = int2(545, 487),
            route = 3, cost_to_open = 700,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Nubt", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(800, 933), route = 6,
            cost_to_open = 270, by_sea = true,
            sells = [(Resource.gamemeat, 2500), (Resource.straw, 4000), (Resource.clay, 4000),
                (Resource.bricks, 4000)])
        m.cities.add(name = "Perwadjyt", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(494, 364),
            route = 1, cost_to_open = 900, by_sea = true,
            sells = [(Resource.figs, 2500), (Resource.straw, 4000), (Resource.clay, 4000), (Resource.bricks, 4000),
                (Resource.pottery, 2500), (Resource.reeds, 2500)])
        m.cities.add(name = "Timna", kind = EmpireCity.egyptian_trading, idx = 10, pos = int2(906, 456), route = 4,
            cost_to_open = 900,
            sells = [(Resource.weapons, 2500), (Resource.clay, 4000), (Resource.pottery, 2500),
                (Resource.copper, 2500)],
            buys = [(Resource.fish, 2500), (Resource.beer, 2500), (Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 5, pos = int2(797, 1011))
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian, idx = 9, pos = int2(687, 871))
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.foreign, idx = 8, pos = int2(613, 1363))

        m.routes.add(route = 1, by_sea = true, points = [
            (734, 916), (725, 901), (679, 864), (675, 853), (654, 844), (653, 831), (642, 823), (630, 823),
            (625, 814), (610, 810), (595, 795), (595, 777), (585, 756), (584, 739), (567, 727), (570, 709),
            (570, 683), (572, 662), (585, 643), (585, 626), (600, 608), (600, 593), (592, 586), (592, 550),
            (571, 510), (557, 488), (556, 476), (546, 467), (545, 444), (543, 432), (533, 417), (527, 400),
            (511, 379)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (735, 924), (758, 913), (762, 923), (775, 933), (788, 930), (793, 921), (804, 918), (818, 909),
            (829, 942), (829, 955), (817, 968), (813, 989), (824, 999), (833, 1011), (854, 1023), (864, 1037),
            (864, 1049), (871, 1058), (877, 1068), (875, 1083), (855, 1081)
        ])
        m.routes.add(route = 3, points = [
            (709, 931), (693, 958), (661, 964), (615, 945), (579, 903), (552, 850), (532, 799), (522, 745),
            (499, 680), (469, 631), (458, 572), (488, 521), (560, 517)
        ])
        m.routes.add(route = 4, points = [
            (721, 925), (757, 890), (764, 808), (734, 723), (722, 700), (720, 677), (726, 660), (728, 639),
            (718, 606), (700, 578), (653, 545), (644, 514), (663, 481), (745, 453), (844, 456), (920, 473)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (737, 916), (727, 899), (679, 866), (676, 853), (652, 842), (643, 823), (630, 823), (613, 813),
            (597, 796), (598, 774), (584, 760), (582, 735), (566, 718), (570, 697), (568, 678), (584, 647),
            (584, 627), (601, 610), (600, 597), (592, 583), (589, 562), (594, 550), (567, 511), (552, 474),
            (542, 463), (546, 430), (547, 410), (561, 401), (567, 389), (560, 378), (595, 333), (675, 345),
            (770, 322), (821, 278), (856, 118), (906, 84)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (824, 954), (829, 938), (823, 923), (819, 911), (812, 910), (802, 918), (794, 921), (792, 923),
            (789, 927), (780, 933), (775, 933), (765, 926), (761, 922), (759, 915), (750, 918), (720, 933)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (863, 1320), (876, 1306), (886, 1273), (906, 1232), (896, 1214), (889, 1211), (891, 1204), (898, 1198),
            (891, 1191), (895, 1179), (882, 1161), (882, 1158), (889, 1137), (878, 1111), (881, 1099), (876, 1091),
            (878, 1066), (869, 1054), (865, 1051), (864, 1036), (856, 1027), (847, 1018), (832, 1011), (828, 1000),
            (816, 992), (812, 984), (819, 966), (832, 947), (814, 906), (801, 919), (784, 931), (774, 935),
            (762, 925), (761, 923), (759, 913), (747, 918), (739, 923)
        ])

        m.ornaments.add(pos = int2(525, 494), image = "pharaoh_general/empire_bits_00120")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_soldiers_and_forts"
        t.image_packs.set([Pack.enemy_nubian, Pack.enemy_egyptian])
        t.empire_map = 0
        t.empire_access = EmpireAccess.open

        t.scenario_events.add(tag = 7019, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 40, months = 10, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7020, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 40, point = 2)

        t.chained.add(tag = 101, event = EventType.reputation_increase, amount = 13, ok = 1701)
        t.chained.add(tag = 102, event = EventType.reputation_decrease, amount = 14)
        t.chained.add(tag = 103, event = EventType.reputation_decrease, amount = 6)
        t.chained.add(tag = 1701, event = EventType.gift_from_pharaoh, resource = Resource.bricks, amount = 21)
        t.chained.add(tag = 301, event = EventType.reputation_increase, amount = 10)
        t.chained.add(tag = 302, event = EventType.reputation_decrease, amount = 10)
        t.chained.add(tag = 303, event = EventType.reputation_decrease, amount = 9)

        t.calendar.add(tag = 1800, event = EventType.perfect_flood, year = 2, month = Month.september,
            every_year = true, amount = 8)
        t.calendar.add(tag = 1, event = EventType.request, year = 2, month = Month.march, or_later = true,
            resource = Resource.beer, amount = 9, months = 12, ok = 101, refused = 102, late = 103,
            done = "pharaoh_beer_requested")
        t.calendar.add(tag = 401, event = EventType.contaminated_water, year = 5, month = Month.april,
            or_later = true, amount = 22, done = "contaminated_water_1")
        t.calendar.add(tag = 501, event = EventType.sea_trade_problem, year = 7, month = Month.august,
            or_later = true, amount = 19, done = "sea_trade_problem_done")
        t.calendar.add(tag = 601, event = EventType.wage_increase, year = 8, month = Month.january, or_later = true,
            amount = 5, done = "wage_increase_1")
        t.calendar.add(tag = 701, event = EventType.demand_increase, year = 9, month = Month.august,
            or_later = true, resource = Resource.linen, amount = 19, done = "linen_demand_increased")
        t.calendar.add(tag = 801, event = EventType.demand_increase, year = 10, month = Month.december,
            or_later = true, resource = Resource.beer, amount = 24, done = "beer_demand_increased")
        t.calendar.add(tag = 3, event = EventType.request, year = 12, month = Month.february, or_later = true,
            resource = Resource.fish, amount = 18, months = 12, ok = 301, refused = 302, late = 303,
            done = "pharaoh_fish_requested")
        t.calendar.add(tag = 1401, event = EventType.wage_increase, year = 15, month = Month.may, or_later = true,
            amount = 8, done = "wage_increase_2")
        t.calendar.add(tag = 1501, event = EventType.demand_decrease, year = 18, month = Month.july,
            or_later = true, resource = Resource.fish, amount = 9, done = "fish_demand_decreased")
        t.calendar.add(tag = 1601, event = EventType.contaminated_water, year = 19, month = Month.september,
            or_later = true, amount = 2, done = "contaminated_water_2")

        t.raids.add(key = "i13", id = 13, year = 14, month = Month.october, enemy = EnemyType.nubian, size = 3,
            months = 16, point = 9, warships = 1)
    }

    function run_event(row : mission_event_t; tag : int) {
        super.run_event(row, tag)
        if (tag == 3) {
            city_request_set_completed_action(301, 1701)
        }
    }
}
