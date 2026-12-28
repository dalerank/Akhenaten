module m_009_abu

require mission_base

// Mission 9 — Abu (Elephantine), "The Nubian Border". Rank 6 (Royal Governor).
//
// - The demand for flax brings the granite request a second time, as in the original.
[mission(id = 9)]
struct Abu : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Abu"
        m.map_file = "data/maps/m_009_abu.map"
        m.briefing_speech = "Voice/Mission/209_mission.mp3"
        m.victory_speech = "Voice/Mission/209_victory.mp3"
        m.next_mission = 10

        m.player_rank = 6
        m.initial_funds.set(18000, 9000, 9000, 9000, 6750)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 4000
        m.goals.culture = 30
        m.goals.prosperity = 30
        m.goals.kingdom = 50
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.jewels_workshop, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.granite_quarry, BuildingType.sandstone_quarry,
            BuildingType.gemstone_mine, BuildingType.grain_farm, BuildingType.barley_farm,
            BuildingType.chickpeas_farm, BuildingType.flax_farm, BuildingType.lettuce_farm, BuildingType.work_camp,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.water_supply, BuildingType.physician, BuildingType.dentist,
            BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard, BuildingType.roadblock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.dock, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.family_mansion, BuildingType.town_palace, BuildingType.festival_square,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_ptah, BuildingType.irrigation_ditch,
            BuildingType.water_lift
        ])
        m.init_resources.set([Resource.grain, Resource.barley, Resource.flax, Resource.lettuce, Resource.chickpeas])

        m.entry_point = int2(119, 51)
        m.exit_point = int2(129, 80)
        m.river_entry_point = int2(41, 28)
        m.river_exit_point = int2(42, 27)
        m.disembark_points.set([(60, 62), (-1, -1), (80, 100)])
        m.invasion_points_land.set([(104, 103), (125, 82), (80, 127)])
        m.invasion_points_sea.set([(32, 39)])
        m.predators.add(tile = int2(96, 104))
        m.predators.add(tile = int2(50, 90))
        m.predators.add(tile = int2(38, 50))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Abu", kind = EmpireCity.ours, idx = 0, pos = int2(874, 1158),
            produces = [Resource.grain, Resource.lettuce, Resource.chickpeas, Resource.barley, Resource.flax,
                Resource.gems, Resource.granite, Resource.sandstone],
            buys = [(Resource.clay, NO_LIMIT), (Resource.pottery, NO_LIMIT), (Resource.reeds, NO_LIMIT),
                (Resource.papyrus, NO_LIMIT)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 5, pos = int2(530, 486),
            route = 1, cost_to_open = 1100, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.foreign, idx = 8, pos = int2(615, 1366), route = 2,
            cost_to_open = 550)
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(836, 1069), route = 3,
            cost_to_open = 250, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500),
                (Resource.reeds, 2500), (Resource.papyrus, 2500), (Resource.granite, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.linen, 2500), (Resource.gems, 2500),
                (Resource.luxury_goods, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Timna", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(906, 456), route = 4,
            cost_to_open = 1450,
            sells = [(Resource.weapons, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.copper, 2500)],
            buys = [(Resource.fish, 2500), (Resource.beer, 2500), (Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Abedju", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(696, 907), route = 5,
            cost_to_open = 600,
            sells = [(Resource.fish, 2500), (Resource.barley, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.stone, 2500)],
            buys = [(Resource.gamemeat, 2500), (Resource.clay, 2500), (Resource.bricks, 2500),
                (Resource.timber, 2500), (Resource.papyrus, 2500), (Resource.granite, 2500),
                (Resource.sandstone, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 3, pos = int2(891, 68), route = 10)
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 4, pos = int2(22, 341), route = 8)
        m.cities.add(name = "Nubt", kind = EmpireCity.egyptian, idx = 7, pos = int2(800, 933), route = 6)

        m.routes.add(route = 1, by_sea = true, points = [
            (895, 1188), (879, 1162), (886, 1136), (878, 1116), (880, 1100), (876, 1089), (880, 1075), (878, 1063),
            (865, 1051), (862, 1036), (855, 1026), (845, 1017), (832, 1014), (824, 1000), (811, 986), (833, 944),
            (813, 907), (804, 917), (793, 922), (784, 929), (774, 935), (758, 916), (744, 920), (723, 899),
            (717, 887), (704, 887), (693, 874), (678, 865), (675, 852), (652, 842), (653, 833), (641, 821),
            (631, 824), (626, 815), (613, 814), (594, 794), (596, 785), (595, 774), (586, 764), (586, 752),
            (584, 737), (569, 730), (567, 716), (569, 683), (571, 662), (584, 645), (584, 630), (599, 606),
            (589, 541), (574, 517)
        ])
        m.routes.add(route = 2, points = [(896, 1183), (630, 1384)])
        m.routes.add(route = 3, by_sea = true, points = [
            (895, 1183), (885, 1153), (887, 1137), (879, 1117), (884, 1100), (876, 1088), (866, 1086)
        ])
        m.routes.add(route = 4, points = [
            (918, 1183), (1023, 1182), (1040, 1174), (1055, 1153), (1062, 1103), (1046, 1043), (1018, 966),
            (978, 919), (933, 861), (883, 857), (850, 849), (822, 832), (837, 805), (860, 800), (875, 789),
            (879, 771), (836, 723), (833, 702), (801, 685), (764, 644), (715, 605), (668, 548), (667, 519),
            (679, 492), (745, 468), (924, 472)
        ])
        m.routes.add(route = 5, points = [(893, 1182), (711, 924)])
        m.routes.add(route = 6, deviation = 40, points = [(893, 1182), (800, 933)])
        m.routes.add(route = 8, deviation = 60, points = [(893, 1182), (22, 341)])
        m.routes.add(route = 10, deviation = 50, points = [(893, 1182), (891, 68)])

        m.ornaments.add(pos = int2(515, 489), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(665, 887), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(842, 1095), image = "pharaoh_general/empire_bits_00119")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_history_abu"
        t.image_packs.set([Pack.enemy_egyptian, Pack.enemy_libian])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open

        t.scenario_events.add(tag = 7015, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 40, months = 9, point = 1,
            target = EventAttack.food, ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7018, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 20, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7019, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 20, point = 1,
            point_range = int2(1, 8))

        t.chained.add(tag = 101, event = EventType.reputation_increase, amount = 6)
        t.chained.add(tag = 102, event = EventType.reputation_decrease, amount = 7)
        t.chained.add(tag = 103, event = EventType.reputation_decrease, amount = 3)
        t.chained.add(tag = 611, event = EventType.city_status_change, amount = 7,
            subtype = EventSubtype.new_trade_route, city = "Kyrene")
        t.chained.add(tag = 701, event = EventType.demand_increase, resource = Resource.linen, amount = 9)
        t.chained.add(tag = 201, event = EventType.reputation_increase, amount = 6)
        t.chained.add(tag = 202, event = EventType.reputation_decrease, amount = 11)
        t.chained.add(tag = 203, event = EventType.reputation_decrease, amount = 5)

        t.calendar.add(tag = 500, event = EventType.land_trade_problem, year = 2, month = Month.may,
            or_later = true, amount = 8, done = "land_trade_problem_done")
        t.calendar.add(tag = 1, event = EventType.request, year = 4, month = Month.august, or_later = true,
            resource = Resource.granite, amount = 13, months = 12, ok = 101, refused = 102, late = 103,
            done = "pharaoh_requested_granite")
        t.calendar.add(tag = 600, event = EventType.demand_increase, year = 6, month = Month.october,
            or_later = true, resource = Resource.flax, amount = 8, ok = 1, done = "flax_demand_done")
        t.calendar.add(tag = 610, event = EventType.city_status_change, year = 6, month = Month.may,
            or_later = true, amount = 7, subtype = EventSubtype.foreign_city_conquered, city = "Selima Oasis",
            ok = 611, done = "selima_trade_unlock_done")
        t.calendar.add(tag = 700, event = EventType.message, year = 7, month = Month.february, or_later = true,
            amount = 9, subtype = EventSubtype.msg_battle_won, city = "Nubt", ok = 701,
            done = "nubt_conquered_msg_done")
        t.calendar.add(tag = 2, event = EventType.request, year = 10, month = Month.january, or_later = true,
            resource = Resource.sandstone, amount = 22, months = 16, subtype = EventSubtype.construction_project,
            ok = 201, refused = 202, late = 203, done = "pharaoh_requested_sandstone")
        t.calendar.add(tag = 800, event = EventType.contaminated_water, year = 13, month = Month.august,
            or_later = true, amount = 6, done = "contaminated_water_done")
        t.calendar.add(tag = 801, event = EventType.sea_trade_problem, year = 15, month = Month.november,
            or_later = true, amount = 7, done = "sea_trade_problem_done")
        t.calendar.add(tag = 900, event = EventType.demand_increase, year = 17, month = Month.january,
            every_year = true, resource = Resource.gems, amount = 7)
    }
}
