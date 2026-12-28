module m_044_ramses_in_the_valley

require mission_base

// Mission 44 — Ramses in the Valley, "An Unsurpassed Resting Place". Rank 6 (Royal Governor).
//
// - ok, refused, late and defeat of an event are indices of the list it stands in. A trade route event finds its city
//   by the route in "point".
// - next_mission -1: the Ramses II campaign ends here and must not go on to Pi-Yer (45).
// - The scenario enemy is Nubian, but no Nubian army is sent.
[mission(id = 44)]
struct RamsesInTheValley : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Ramses in the Valley"
        m.map_file = "data/maps/m_044_ramses_in_the_valley.map"
        m.briefing_speech = "Voice/Mission/C44_mission.mp3"
        m.victory_speech = "Voice/Mission/C44_victory.mp3"
        m.next_mission = -1

        m.player_rank = 6
        m.initial_funds.set(18000, 9000, 9000, 9000, 6750)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1590)
        m.debt_interest.set(4, 6, 8, 10, 12)
        m.carry_archers = true
        m.carry_infantry = true

        m.goals.population = 3000
        m.goals.culture = 50
        m.goals.prosperity = 55
        m.goals.monuments = 45
        m.goals.kingdom = 100
        m.goals.housing_count = 6
        m.goals.housing_level = 17
        m.goals.milestone25_year = 6
        m.goals.milestone50_year = 12
        m.goals.milestone75_year = 18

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
            BuildingType.henna_farm, BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.gold_mine,
            BuildingType.gemstone_mine, BuildingType.temple_osiris, BuildingType.shrine_osiris,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_bast, BuildingType.shrine_bast,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school, BuildingType.library, BuildingType.zoo, BuildingType.grand_royal_tomb
        ])
        m.burial_provisions.set([
            (Resource.weapons, 6), (Resource.linen, 16), (Resource.luxury_goods, 20), (Resource.papyrus, 8),
            (Resource.chariots, 6)
        ])

        m.entry_point = int2(142, 194)
        m.exit_point = int2(152, 184)
        m.river_entry_point = int2(188, 149)
        m.river_exit_point = int2(111, 2)
        m.disembark_points.set([(173, 128), (168, 81)])
        m.invasion_points_land.set([(125, 111)])
        m.invasion_points_sea.set([(212, 3)])
        m.predators.add(tile = int2(213, 113))
        m.predators.add(tile = int2(212, 105))
        m.predators.add(tile = int2(79, 52))
        m.predators.add(tile = int2(102, 86))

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
        m.map_buildings.add(hint = "large statue by the architect post", kind = BuildingType.large_statue,
            tile = int2(107, 118), orientation = 2, variation = 3)
        m.map_buildings.add(hint = "large statue by the temple ra", kind = BuildingType.large_statue,
            tile = int2(119, 118), orientation = 2, variation = 3)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Deir el-Medina", kind = EmpireCity.ours, idx = 28, pos = int2(779, 953),
            produces = [Resource.grain, Resource.clay, Resource.barley])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(1133, 1325), route = 7,
            cost_to_open = 585, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.pottery, 2500), (Resource.linen, 4000)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 29, pos = int2(678, 61), route = 3,
            cost_to_open = 1780, by_sea = true, sells = [(Resource.oil, 4000)],
            buys = [(Resource.beer, 1500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.foreign_trading, idx = 31, pos = int2(647, 1124),
            route = 5, cost_to_open = 250, sells = [(Resource.figs, 2500), (Resource.henna, 2500)],
            buys = [(Resource.grain, 2500), (Resource.bricks, 1500)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign_trading, idx = 32, pos = int2(330, 1058),
            route = 6, cost_to_open = 525, sells = [(Resource.figs, 1500), (Resource.henna, 1500)],
            buys = [(Resource.straw, 2500), (Resource.bricks, 2500), (Resource.pottery, 1500)])
        m.cities.add(name = "Sumur", kind = EmpireCity.egyptian_trading, idx = 34, pos = int2(880, 43), route = 2,
            cost_to_open = 1700, by_sea = true,
            sells = [(Resource.linen, 2500), (Resource.timber, 2500), (Resource.oil, 1500)],
            buys = [(Resource.lamps, 2500)])
        m.cities.add(name = "Piramesse", kind = EmpireCity.pharaoh_trading, idx = 36, pos = int2(567, 421),
            route = 1, cost_to_open = 940, by_sea = true,
            sells = [(Resource.lettuce, 2500), (Resource.weapons, 2500), (Resource.linen, 1500),
                (Resource.papyrus, 4000), (Resource.chariots, 1500)],
            buys = [(Resource.beer, 2500), (Resource.oil, 1500), (Resource.paint, 2500)])
        m.cities.add(name = "Timna", kind = EmpireCity.foreign_trading, idx = 40, pos = int2(896, 466), route = 4,
            cost_to_open = 890, sells = [(Resource.copper, 4000), (Resource.oil, 1500)],
            buys = [(Resource.grain, 4000), (Resource.beer, 1500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 0, pos = int2(537, 501))
        m.cities.add(name = "Sawu", kind = EmpireCity.foreign, idx = 3, pos = int2(910, 829))
        m.cities.add(name = "Tyre", kind = EmpireCity.egyptian, idx = 4, pos = int2(872, 133))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 5, pos = int2(824, 938))
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 30, pos = int2(895, 1173))
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian, idx = 33, pos = int2(675, 869))
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign, idx = 35, pos = int2(954, 9))
        m.cities.add(name = "Migdol", kind = EmpireCity.egyptian, idx = 37, pos = int2(672, 384))
        m.cities.add(name = "Abu Simbel", kind = EmpireCity.egyptian, idx = 38, pos = int2(769, 1317))
        m.cities.add(name = "Heh", kind = EmpireCity.egyptian, idx = 41, pos = int2(701, 1405))

        m.routes.add(route = 1, by_sea = true, points = [
            (575, 472), (570, 490), (573, 503), (574, 516), (588, 522), (587, 541), (594, 588), (600, 609),
            (584, 629), (585, 645), (570, 669), (571, 709), (565, 722), (583, 739), (587, 761), (595, 778),
            (596, 794), (612, 812), (625, 815), (652, 832), (663, 846), (676, 853), (689, 870), (717, 887),
            (725, 902), (742, 915), (757, 913), (772, 934), (789, 926), (812, 907), (825, 923), (827, 945),
            (814, 963)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (883, 66), (868, 109), (851, 206), (835, 296), (776, 335), (725, 343), (642, 354), (626, 382),
            (603, 399), (591, 398), (589, 409), (584, 426), (568, 441), (553, 476), (560, 501), (570, 504),
            (584, 524), (589, 548), (591, 590), (598, 609), (586, 628), (587, 643), (569, 667), (569, 706),
            (566, 722), (583, 736), (584, 752), (595, 774), (596, 794), (610, 812), (642, 826), (651, 831),
            (660, 845), (675, 851), (700, 877), (719, 888), (724, 901), (744, 918), (758, 914), (775, 934),
            (797, 920), (814, 906), (825, 928), (826, 942), (812, 964)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (716, 71), (864, 141), (835, 298), (773, 334), (641, 350), (619, 387), (604, 399), (593, 398),
            (585, 426), (570, 435), (563, 458), (556, 478), (561, 500), (573, 505), (583, 524), (590, 555),
            (598, 609), (586, 630), (585, 645), (572, 667), (570, 704), (568, 725), (582, 739), (588, 764),
            (596, 776), (598, 795), (614, 816), (630, 822), (650, 829), (659, 845), (676, 856), (693, 873),
            (717, 888), (728, 905), (745, 918), (757, 914), (774, 934), (794, 922), (816, 907), (824, 924),
            (828, 945), (815, 963)
        ])
        m.routes.add(route = 4, points = [
            (898, 495), (866, 509), (793, 535), (727, 503), (700, 489), (678, 503), (680, 556), (718, 605),
            (697, 661), (668, 690), (632, 707), (626, 720), (592, 747), (627, 804), (701, 868), (710, 907),
            (768, 949), (783, 959)
        ])
        m.routes.add(route = 5, points = [
            (671, 1132), (666, 1088), (697, 1074), (775, 1054), (788, 1018), (802, 981)
        ])
        m.routes.add(route = 6, points = [
            (363, 1087), (402, 1100), (457, 1075), (545, 1088), (645, 1099), (682, 1073), (771, 1049), (793, 982)
        ])
        m.routes.add(route = 7, points = [
            (1137, 1331), (1140, 1268), (1104, 1215), (1085, 1197), (1067, 1120), (1027, 1100), (977, 1099),
            (930, 1083), (888, 1073), (864, 1021), (829, 991), (808, 993), (803, 983)
        ])

        m.ornaments.add(pos = int2(505, 526), image_id = 13864, expanded_image_id = 9)
        m.ornaments.add(pos = int2(599, 512), image_id = 13859, expanded_image_id = 4)
        m.ornaments.add(pos = int2(532, 537), image_id = 13855)
        m.ornaments.add(pos = int2(579, 494), image_id = 13855)
        m.ornaments.add(pos = int2(873, 841), image_id = 13866, expanded_image_id = 11)
        m.ornaments.add(pos = int2(916, 39), image_id = 13863, expanded_image_id = 8)

        m.add_region_labels()
        m.move_label("#lower_egypt", int2(417, 466))
        m.move_label("#upper_egypt", int2(686, 1026))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_ramses_valley"
        t.image_packs.set([Pack.enemy_nubian, Pack.enemy_egyptian])
        t.start_year = -1250
        t.climate = Climate.desert
        t.monuments.set([GoalMonument.grand_royal_tomb, GoalMonument.none, GoalMonument.none])
        t.empire_map = 21
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 2, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 5, months = 12, point = 1,
            city = 5)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 2, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 5, months = 12, point = 1,
            city = 5)
        t.scenario_events.add(event = EventType.blood_river, year = 4, month = Month.may, resource = Resource.grain,
            amount = 3, months = 12, point = 1, city = 6, ok = 11)
        t.scenario_events.add(event = EventType.frogs, year = 6, month = Month.august, resource = Resource.grain,
            amount = 6, months = 12, point = 1, city = 4)
        t.scenario_events.add(event = EventType.hailstorm, year = 10, month = Month.march,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 6)
        t.scenario_events.add(event = EventType.locusts, year = 14, month = Month.march, resource = Resource.grain,
            amount = 8, months = 12, point = 1, city = 7, ok = 9)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.by_favour, year = 1,
            month = Month.january, invader = EventInvader.pharaoh, amount = 27, months = 9, point = 9,
            target = EventAttack.troops, warships = 4, city = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.figs, amount = 12, months = 12, point = 5,
            point_range = int2(5, 6), city = 4, ok = 10)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 5,
            month = Month.january, resource = Resource.grain, amount = 11, months = 9, point = 5, city = 6, ok = 1,
            refused = 3, late = 0)
        t.scenario_events.add(event = EventType.clay_pit_flood, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 1, city = 5, ok = 12)
        t.scenario_events.add(event = EventType.clay_pit_flood, trigger = EventTriggerType.only_via_event, year = 0,
            month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 1, city = 8)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 4,
            month = Month.november, resource = Resource.beer, amount = 7, months = 6, point = 1,
            subtype = EventSubtype.festival, city = 5, sender = EventSender.pharaoh, ok = 1, refused = 3, late = 2,
            late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 5,
            month = Month.may, resource = Resource.bricks, amount = 10, months = 9, point = 1,
            subtype = EventSubtype.construction_project, city = 7, ok = 1, refused = 3, late = 0)
        t.scenario_events.add(event = EventType.request, year = 8, month = Month.april, resource = Resource.paint,
            amount = 7, months = 11, point = 3, city = 5, ok = 16, refused = 17, late = 16)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.oil, amount = 6, months = 12, point = 3, city = 5)
        t.scenario_events.add(event = EventType.sea_trade_problem, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 3,
            city = 4)
        t.scenario_events.add(event = EventType.request, year = 6, month = Month.may, resource = Resource.grain,
            amount = 10, months = 7, point = 4, city = 5, ok = 19, refused = 20, late = 19)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.oil, amount = 8, months = 12, point = 4, city = 6)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 4,
            city = 8)
        t.scenario_events.add(event = EventType.crime_wave, year = 18, month = Month.october,
            resource = Resource.grain, amount = 4, months = 12, point = 1, city = 8)
        t.scenario_events.add(event = EventType.request, year = 11, month = Month.november,
            resource = Resource.linen, amount = 5, months = 9, point = 7, city = 5, ok = 23, refused = 24,
            late = 23)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.pottery, amount = 8, months = 12, point = 7,
            city = 4)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.pottery, amount = 8, months = 12, point = 7,
            city = 4)
        t.scenario_events.add(event = EventType.request, year = 6, month = Month.july, resource = Resource.troops,
            amount = 14, months = 10, point = 4, subtype = EventSubtype.distant_battle, city = 7, ok = 1,
            refused = 3, late = 0)
        t.scenario_events.add(event = EventType.request, year = 12, month = Month.october,
            resource = Resource.troops, amount = 16, months = 9, point = 2, subtype = EventSubtype.distant_battle,
            city = 4, ok = 1, refused = 3, late = 0, defeat = 27)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 2,
            subtype = EventSubtype.lost_trade_route, city = 5)
    }
}
