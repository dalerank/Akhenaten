module m_040_valley_seti

require mission_base

// Mission 40 — Seti in the Valley, "Tomb for a Pharaoh". Rank 6 (Royal Governor).
//
// - ok, refused and late of an event are indices of the list it stands in. A trade route event finds its city by the
//   route in "point": 9 Dakhla Oasis, 11 Enkomi, 6 Buhen; these three cities have no goods here.
// - The small and medium royal tombs in the menu are carried over from missions 38 and 39.
// - next_mission -1: the Valley of the Kings campaign ends here and must not go on to Sumur (41).
// - The scenario enemy is Nubian, but no Nubian army is sent.
[mission(id = 40)]
struct ValleySeti : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Seti in the Valley"
        m.map_file = "data/maps/m_040_valley_seti.map"
        m.briefing_speech = "Voice/Mission/C40_mission.mp3"
        m.victory_speech = "Voice/Mission/C40_victory.mp3"
        m.next_mission = -1

        m.player_rank = 6
        m.initial_funds.set(16000, 8000, 8000, 8000, 6000)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1590)
        m.debt_interest.set(4, 6, 8, 10, 12)
        m.carry_monuments = true

        m.goals.population = 3000
        m.goals.culture = 40
        m.goals.prosperity = 70
        m.goals.monuments = 32
        m.goals.kingdom = 80
        m.goals.housing_count = 12
        m.goals.housing_level = 15
        m.goals.milestone25_year = 4
        m.goals.milestone50_year = 8
        m.goals.milestone75_year = 12

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace, BuildingType.work_camp,
            BuildingType.wood_cutters, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.bricklayers_guild, BuildingType.artisans_guild, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.jewels_workshop,
            BuildingType.weaver_workshop, BuildingType.papyrus_workshop, BuildingType.bricks_workshop,
            BuildingType.chariots_workshop, BuildingType.lamp_workshop, BuildingType.paint_workshop,
            BuildingType.weaponsmith, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.dock,
            BuildingType.shipwright, BuildingType.transport_wharf, BuildingType.fishing_wharf,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.grain_farm, BuildingType.barley_farm,
            BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm, BuildingType.lettuce_farm,
            BuildingType.pomegranates_farm, BuildingType.henna_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.gemstone_mine, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school,
            BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school, BuildingType.library, BuildingType.small_royal_tomb,
            BuildingType.medium_royal_tomb, BuildingType.large_royal_tomb
        ])
        m.burial_provisions.set([
            (Resource.weapons, 6), (Resource.beer, 12), (Resource.luxury_goods, 10), (Resource.papyrus, 8),
            (Resource.chariots, 4)
        ])

        m.entry_point = int2(142, 194)
        m.exit_point = int2(156, 180)
        m.river_entry_point = int2(110, 3)
        m.river_exit_point = int2(190, 147)
        m.fishing_points.set([(145, 52), (123, 26), (182, 138), (118, 15), (137, 46)])
        m.predators.add(tile = int2(216, 111))
        m.predators.add(tile = int2(87, 67))
        m.predators.add(tile = int2(60, 83))
        m.predators.add(tile = int2(88, 164))

        m.map_buildings.add(hint = "ferry by the ferry", kind = BuildingType.ferry, tile = int2(166, 101),
            orientation = 1)
        m.map_buildings.add(hint = "ferry by the ferry", kind = BuildingType.ferry, tile = int2(175, 98),
            orientation = 3)
        m.map_buildings.add(hint = "temple complex ra by the temple ra", kind = BuildingType.temple_complex_ra,
            tile = int2(113, 102), orientation = 2)
        m.map_buildings.add(hint = "temple ra by the architect post", kind = BuildingType.temple_ra,
            tile = int2(118, 112))
        m.map_buildings.add(hint = "architect post by the temple ra", kind = BuildingType.architect_post,
            tile = int2(115, 115))
        m.map_buildings.add(hint = "gate in the lower left wall", kind = BuildingType.decorative_gatehouse,
            tile = int2(112, 117), orientation = 1)
        m.map_buildings.add(hint = "large statue by the temple ra", kind = BuildingType.large_statue,
            tile = int2(124, 114), orientation = 1, variation = 0)
        m.map_buildings.add(hint = "large statue by the temple ra", kind = BuildingType.large_statue,
            tile = int2(124, 110), orientation = 1, variation = 0)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(591, 542), route = 2,
            cost_to_open = 810, by_sea = true, sells = [(Resource.grain, 2500), (Resource.straw, 4000)],
            buys = [(Resource.pomegranates, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 1, pos = int2(521, 466),
            route = 1, cost_to_open = 900, by_sea = true,
            sells = [(Resource.grain, 4000), (Resource.weapons, 1500), (Resource.papyrus, 2500),
                (Resource.chariots, 1500)], buys = [(Resource.linen, 1500), (Resource.oil, 1500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign, idx = 3, pos = int2(1133, 1325), route = 10)
        m.cities.add(name = "Sawu", kind = EmpireCity.foreign_trading, idx = 4, pos = int2(910, 829), route = 7,
            cost_to_open = 200, sells = [(Resource.luxury_goods, 2500), (Resource.oil, 1500)],
            buys = [(Resource.beer, 1500), (Resource.linen, 1500)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 5, pos = int2(872, 123))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(830, 932), route = 4,
            cost_to_open = 60, by_sea = true, sells = [(Resource.clay, 2500)],
            buys = [(Resource.chariots, 1500), (Resource.paint, 1500)])
        m.cities.add(name = "Deir el-Medina", kind = EmpireCity.ours, idx = 29, pos = int2(779, 953),
            produces = [Resource.pomegranates, Resource.fish, Resource.barley, Resource.flax])
        m.cities.add(name = "Enkomi", kind = EmpireCity.egyptian, idx = 30, pos = int2(678, 61), route = 11)
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 31, pos = int2(895, 1173), route = 5,
            cost_to_open = 340, by_sea = true, sells = [(Resource.luxury_goods, 1500)],
            buys = [(Resource.weapons, 2500), (Resource.bricks, 2500)])
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.foreign_trading, idx = 32, pos = int2(619, 1112),
            route = 8, cost_to_open = 225, sells = [(Resource.figs, 2500), (Resource.henna, 2500)],
            buys = [(Resource.fish, 1500), (Resource.bricks, 4000)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 33, pos = int2(330, 1058), route = 9)
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian_trading, idx = 34, pos = int2(675, 869), route = 3,
            cost_to_open = 125, sells = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.lamps, 2500)],
            buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 35, pos = int2(765, 1336), route = 6)

        m.routes.add(route = 1, by_sea = true, deviation = 8, points = [(779, 953), (521, 466)])
        m.routes.add(route = 2, by_sea = true, deviation = 8, points = [(779, 953), (591, 542)])
        m.routes.add(route = 3, points = [(699, 899), (721, 918), (755, 931), (783, 944), (790, 956)])
        m.routes.add(route = 4, by_sea = true, points = [(832, 940), (822, 950), (818, 962), (815, 975)])
        m.routes.add(route = 5, by_sea = true, deviation = 8, points = [(779, 953), (895, 1173)])
        m.routes.add(route = 6, points = [
            (787, 1340), (806, 1316), (815, 1298), (807, 1287), (789, 1256), (767, 1212), (730, 1185), (688, 1168),
            (769, 1004), (795, 983)
        ])
        m.routes.add(route = 7, points = [
            (912, 858), (910, 871), (891, 879), (872, 911), (869, 938), (855, 972), (832, 972), (822, 974)
        ])
        m.routes.add(route = 8, points = [
            (656, 1120), (670, 1103), (673, 1093), (702, 1073), (723, 1061), (745, 1036), (782, 1005), (797, 982)
        ])
        m.routes.add(route = 9, points = [
            (367, 1088), (394, 1098), (462, 1099), (534, 1102), (615, 1089), (647, 1097), (700, 1078), (739, 1038)
        ])
        m.routes.add(route = 10, points = [
            (1134, 1335), (1107, 1334), (1067, 1318), (1035, 1300), (997, 1296), (941, 1265), (916, 1235),
            (690, 1158), (674, 1107), (682, 1094), (730, 1058), (775, 1015), (798, 982)
        ])
        m.routes.add(route = 11, by_sea = true, points = [
            (717, 75), (747, 90), (861, 144), (857, 201), (837, 290), (789, 328), (730, 342), (639, 358), (571, 437),
            (557, 478), (571, 514), (586, 528), (592, 572), (597, 605), (584, 632), (576, 656), (607, 806),
            (648, 826), (656, 842), (677, 857), (700, 884), (719, 888), (727, 903), (744, 916), (813, 906),
            (824, 916), (827, 943), (814, 967)
        ])

        m.ornaments.add(pos = int2(498, 512), image_id = 13864, expanded_image_id = 9)
        m.ornaments.add(pos = int2(599, 512), image_id = 13859, expanded_image_id = 4)
        m.ornaments.add(pos = int2(524, 530), image_id = 13855)
        m.ornaments.add(pos = int2(579, 494), image_id = 13855)
        m.ornaments.add(pos = int2(873, 841), image_id = 13866, expanded_image_id = 11)

        m.labels.add(text = "#mediterranean_sea", pos = int2(83, 159))
        m.labels.add(text = "#cyprus", pos = int2(594, 107))
        m.labels.add(text = "#red_sea", pos = int2(1051, 1561))
        m.labels.add(text = "#eastern_desert", pos = int2(702, 773))
        m.labels.add(text = "#greece", pos = int2(1, 67))
        m.labels.add(text = "#libya", pos = int2(17, 425))
        m.labels.add(text = "#lower_egypt", pos = int2(417, 466))
        m.labels.add(text = "#delta", pos = int2(518, 362))
        m.labels.add(text = "#fayuum", pos = int2(428, 580))
        m.labels.add(text = "#nubia", pos = int2(806, 1445))
        m.labels.add(text = "#palestine", pos = int2(833, 182))
        m.labels.add(text = "#sinai", pos = int2(787, 478))
        m.labels.add(text = "#syria", pos = int2(1003, 46))
        m.labels.add(text = "#upper_egypt", pos = int2(686, 1026))
        m.labels.add(text = "#western_desert", pos = int2(230, 774))
        m.labels.add(text = "#lebanon", pos = int2(877, 109))
        m.labels.add(text = "#canaan", pos = int2(850, 271))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_seti_valley"
        t.start_year = -1290
        t.climate = Climate.desert
        t.monuments.set([GoalMonument.large_royal_tomb, GoalMonument.none, GoalMonument.none])
        t.empire_map = 21
        t.enemy = EnemyType.nubian

        t.scenario_events.add(event = EventType.crime_wave, year = 6, month = Month.april,
            resource = Resource.grain, amount = 3, months = 12, point = 1, city = 6)
        t.scenario_events.add(event = EventType.crime_wave, year = 8, month = Month.march,
            resource = Resource.grain, amount = 5, months = 12, point = 1, city = 7)
        t.scenario_events.add(event = EventType.crime_wave, year = 10, month = Month.december,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 4)
        t.scenario_events.add(event = EventType.crime_wave, year = 13, month = Month.september,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 7)
        t.scenario_events.add(event = EventType.crime_wave, year = 19, month = Month.february,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 5)
        t.scenario_events.add(event = EventType.request, year = 1, month = Month.february,
            resource = Resource.linen, amount = 5, months = 9, point = 1, city = 4, ok = 7, refused = 8, late = 6)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 2, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 4)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 2, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 8)
        t.scenario_events.add(event = EventType.request, year = 4, month = Month.february,
            resource = Resource.linen, amount = 9, months = 10, point = 1, city = 6, sender = EventSender.pharaoh,
            ok = 7, refused = 9, late = 6)
        t.scenario_events.add(event = EventType.locusts, trigger = EventTriggerType.recurring, year = 11,
            month = Month.march, resource = Resource.grain, amount = 8, months = 12, point = 1, city = 8, ok = 12)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 5, month = Month.january, resource = Resource.grain, amount = 16, months = 12, point = 1,
            city = 8, sender = EventSender.pharaoh, ok = 13)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.linen, amount = 8, months = 9, point = 1, city = 6,
            sender = EventSender.pharaoh, ok = 6, refused = 9, late = 8, late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.request, year = 6, month = Month.april, resource = Resource.bricks,
            amount = 8, months = 12, point = 9, subtype = EventSubtype.construction_project, city = 5, ok = 15,
            late = 15)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 9,
            subtype = EventSubtype.new_trade_route, city = 4)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 5,
            month = Month.july, resource = Resource.beer, amount = 11, months = 5, point = 4,
            subtype = EventSubtype.festival, city = 8, sender = EventSender.pharaoh, ok = 17, refused = 9, late = 8,
            late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.weapons, amount = 2, months = 12, point = 4,
            city = 7, sender = EventSender.pharaoh, ok = 18, refused = 18, late = 18)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, resource = Resource.grain, amount = 3, months = 12, point = 1,
            city = 4)
        t.scenario_events.add(event = EventType.request, year = 7, month = Month.december,
            resource = Resource.linen, amount = 6, months = 7, point = 11, city = 7, ok = 20, refused = 8,
            refused_reason = EventReason.incidentally, late = 20, late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 11,
            subtype = EventSubtype.new_trade_route, city = 4)
        t.scenario_events.add(event = EventType.request, year = 9, month = Month.june,
            resource = Resource.pomegranates, amount = 10, months = 5, point = 6, subtype = EventSubtype.famine,
            city = 6, ok = 23, refused = 8, late = 22, late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 6,
            subtype = EventSubtype.new_trade_route, city = 7, ok = 55)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.luxury_goods, amount = 6, months = 12, point = 6,
            city = 6, ok = 22, ok_reason = EventReason.incidentally, refused = 22,
            refused_reason = EventReason.incidentally, late = 22, late_reason = EventReason.incidentally)
        t.scenario_events.add(event = EventType.land_trade_problem, year = 13, month = Month.october,
            resource = Resource.grain, amount = 8, months = 12, point = 7, city = 4)
        t.scenario_events.add(event = EventType.request, year = 9, month = Month.may, resource = Resource.fish,
            amount = 12, months = 8, point = 7, city = 7, ok = 26, late = 27)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.beer, amount = 8, months = 12, point = 7, city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.luxury_goods, amount = 3, months = 12, point = 7,
            city = 7)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.by_favour, year = 1,
            month = Month.january, invader = EventInvader.pharaoh, amount = 13, months = 12, point = 2,
            point_range = int2(1, 3), target = EventAttack.best_buildings, city = 6)
    }
}
