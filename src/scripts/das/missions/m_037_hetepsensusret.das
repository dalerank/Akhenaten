module m_037_hetepsensusret

require mission_base

// Mission 37 — Hetepsensusret (Kahun), "The Glory of Pharaoh". Rank 10 (Pharaoh).
//
// - The timeline is the event table of the original scenario, run by the event manager. ok, refused, late and defeat
//   are row numbers, counted from 0.
// - No Sea People army is sent, they are only the scenario enemy.
// - The map has no invasion points; the land point near the entry is a stand-in for Pharaoh's army.
// - The briefing promises a pyramid larger than Khufu's; the monuments of the original scenario are kept.
// - The gods come from the map: a script can only mark a god as known, which would demote Bast from patron.
[mission(id = 37)]
struct Hetepsensusret : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Hetepsensusret"
        m.map_file = "data/maps/m_037_hetepsensusret.map"
        m.briefing_speech = "Voice/Mission/237_mission.mp3"
        m.victory_speech = "Voice/Mission/237_victory.mp3"
        m.next_mission = -1

        m.player_rank = 10
        m.initial_funds.set(4000, 2000, 2000, 2000, 1500)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1590)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 12000
        m.goals.culture = 80
        m.goals.prosperity = 80
        m.goals.monuments = 70
        m.goals.kingdom = 75
        m.goals.housing_level = 14
        m.goals.milestone25_year = 10
        m.goals.milestone50_year = 20
        m.goals.milestone75_year = 30

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.irrigation_ditch, BuildingType.village_palace,
            BuildingType.town_palace, BuildingType.city_palace, BuildingType.hunting_lodge, BuildingType.work_camp,
            BuildingType.wood_cutters, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.bricklayers_guild, BuildingType.small_statue, BuildingType.medium_statue,
            BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.jewels_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.chariots_workshop, BuildingType.military_academy, BuildingType.fort_infantry,
            BuildingType.fort_archers, BuildingType.fort_charioteers, BuildingType.mud_wall,
            BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.fishing_wharf, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm,
            BuildingType.henna_farm, BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.sandstone_quarry, BuildingType.gold_mine,
            BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.mausoleum,
            BuildingType.grand_mudbrick_pyramid_complex, BuildingType.large_mudbrick_pyramid,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_bast, BuildingType.shrine_bast,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
            BuildingType.temple_complex_bast, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school, BuildingType.library,
            BuildingType.zoo
        ])
        m.burial_provisions.set([
            (Resource.weapons, 32), (Resource.pottery, 32), (Resource.linen, 32), (Resource.luxury_goods, 32),
            (Resource.papyrus, 32)
        ])

        m.entry_point = int2(80, 34)
        m.exit_point = int2(8, 119)
        m.river_entry_point = int2(165, 171)
        m.river_exit_point = int2(122, 11)
        m.fishing_points.set([(135, 90), (155, 170), (60, 164)])
        m.invasion_points_land.set([(80, 40)])
        m.predators.add(tile = int2(144, 160))
        m.predators.add(tile = int2(26, 131))
        m.predators.add(tile = int2(106, 24))
        m.predators.add(tile = int2(139, 106))
        m.prey.add(tile = int2(39, 141))
        m.prey.add(tile = int2(80, 185))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Hetepsenusret", kind = EmpireCity.ours, idx = 5, pos = int2(527, 588),
            produces = [Resource.grain, Resource.fish, Resource.gamemeat, Resource.clay, Resource.timber,
                Resource.reeds])
        m.cities.add(name = "Baki", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(902, 1218), route = 1,
            cost_to_open = 1000,
            sells = [(Resource.gems, 1500), (Resource.copper, 1500), (Resource.sandstone, 2500)])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(349, 1037),
            route = 6, cost_to_open = 650, sells = [(Resource.bricks, 2500), (Resource.timber, 2500)],
            buys = [(Resource.meat, 2500), (Resource.linen, 1500), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 0, pos = int2(874, 1158), route = 2,
            cost_to_open = 1000, by_sea = true)
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign, idx = 1, pos = int2(372, 654))
        m.cities.add(name = "Farafra Oasis", kind = EmpireCity.foreign, idx = 4, pos = int2(327, 831))
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian, idx = 6, pos = int2(571, 551), route = 7,
            cost_to_open = 400)
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 7, pos = int2(175, 131), route = 10,
            cost_to_open = 2000)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 8, pos = int2(545, 487), route = 8,
            cost_to_open = 300)
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 9, pos = int2(578, 720), route = 9,
            cost_to_open = 600)
        m.cities.add(name = "Mycenae", kind = EmpireCity.foreign, idx = 10, pos = int2(15, 11), route = 11,
            cost_to_open = 2000)
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign, idx = 12, pos = int2(1133, 1325))
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign, idx = 13, pos = int2(962, 10), route = 5,
            cost_to_open = 950)
        m.cities.add(name = "Rowarty", kind = EmpireCity.egyptian, idx = 14, pos = int2(612, 389), route = 3,
            cost_to_open = 275)
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 15, pos = int2(877, 121))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 16, pos = int2(811, 968), route = 4,
            cost_to_open = 750, by_sea = true)

        m.routes.add(route = 1, points = [
            (922, 1235), (882, 1230), (851, 1229), (803, 1217), (784, 1200), (758, 1187), (739, 1182), (714, 1174),
            (697, 1168), (675, 1162), (663, 1157), (658, 1155), (643, 1152), (583, 1135), (439, 1122), (420, 1113),
            (402, 1105), (391, 1081), (376, 1031), (369, 1002), (365, 862), (368, 815), (376, 742), (405, 696),
            (446, 658), (495, 638), (551, 629)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (889, 1178), (884, 1157), (888, 1135), (878, 1114), (883, 1100), (875, 1089), (879, 1066), (867, 1052),
            (862, 1035), (849, 1019), (835, 1011), (824, 994), (809, 969), (811, 955), (818, 940), (818, 922),
            (805, 922), (791, 928), (782, 933), (749, 920), (735, 907), (729, 898), (648, 829), (587, 784),
            (572, 751), (561, 700), (566, 654), (564, 631), (557, 616), (558, 615)
        ])
        m.routes.add(route = 3, points = [
            (641, 412), (628, 425), (599, 442), (595, 448), (589, 458), (576, 465), (576, 475), (571, 484),
            (570, 495), (570, 504), (569, 508), (563, 556), (564, 579), (564, 611), (564, 614), (564, 615)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (825, 987), (818, 961), (828, 943), (826, 924), (818, 910), (809, 908), (782, 920), (760, 913),
            (741, 891), (706, 860), (594, 774), (570, 701), (577, 659), (575, 629), (559, 615), (558, 615)
        ])
        m.routes.add(route = 5, points = [
            (974, 29), (968, 55), (957, 80), (937, 108), (887, 117), (883, 170), (876, 202), (870, 232), (869, 267),
            (861, 298), (850, 320), (831, 334), (804, 351), (778, 361), (758, 368), (732, 368), (721, 381),
            (701, 391), (632, 434), (602, 458), (586, 473), (578, 487), (564, 507), (558, 557), (555, 604),
            (555, 617)
        ])
        m.routes.add(route = 6, points = [
            (366, 1054), (362, 1014), (352, 996), (351, 961), (351, 921), (349, 873), (349, 854), (349, 782),
            (355, 750), (358, 736), (366, 714), (375, 694), (381, 683), (386, 673), (456, 627), (475, 622),
            (491, 615), (504, 612), (526, 610), (550, 610), (553, 611), (553, 612)
        ])
        m.routes.add(route = 7, points = [(586, 574), (553, 614), (553, 614)])
        m.routes.add(route = 8, points = [(563, 501), (553, 617), (553, 617)])
        m.routes.add(route = 9, points = [
            (597, 739), (596, 688), (592, 678), (592, 657), (589, 641), (582, 631), (555, 616), (554, 616)
        ])
        m.routes.add(route = 10, points = [
            (198, 151), (242, 119), (283, 83), (330, 61), (380, 57), (396, 47), (403, 17), (491, 24), (536, 40),
            (619, 44), (669, 28), (729, 5), (754, 2), (843, 8), (841, 27), (867, 50), (890, 83), (867, 105),
            (859, 154), (849, 220), (843, 268), (834, 294), (807, 317), (766, 331), (706, 345), (682, 352),
            (638, 362), (622, 382), (605, 397), (591, 402), (584, 423), (557, 471), (557, 482), (558, 498),
            (547, 608), (549, 616)
        ])
        m.routes.add(route = 11, points = [
            (45, 29), (75, 13), (85, 14), (111, 18), (122, 11), (136, 10), (181, 10), (217, 5), (225, 10), (238, 26),
            (265, 34), (271, 49), (301, 54), (342, 69), (397, 63), (413, 27), (473, 30), (538, 49), (620, 54),
            (744, 9), (775, 12), (826, 11), (835, 34), (875, 81), (852, 102), (823, 282), (783, 308), (719, 317),
            (653, 336), (635, 355), (607, 385), (591, 393), (589, 394), (575, 410), (552, 463), (545, 498),
            (542, 552), (540, 598), (549, 615), (549, 615)
        ])

        m.ornaments.add(pos = int2(537, 430), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(475, 515), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(562, 577), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(616, 707), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(635, 709), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(603, 428), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(596, 515), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(619, 732), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(634, 762), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(663, 810), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(575, 497), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(502, 533), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(922, 42), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(842, 965), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(869, 841), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(932, 1226), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(652, 1426), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(842, 979), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(868, 908), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(849, 907), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(708, 1394), image = "pharaoh_general/empire_bits_00121")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(686, 1000))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_kahun"
        t.image_packs.set([Pack.enemy_seapeople, Pack.enemy_egyptian])
        t.start_year = -1382
        t.climate = Climate.central
        t.monuments.set([
            GoalMonument.mausoleum_c, GoalMonument.grand_mudbrick_pyramid_complex,
            GoalMonument.large_mudbrick_pyramid
        ])
        t.empire_map = 23
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.seapeople

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_59(t)
        self.events_60_to_68(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 3, point = 999,
            subtype = EventSubtype.msg_distant_battle_lost, city = 7)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 7, point = 999,
            subtype = EventSubtype.msg_distant_battle_lost, city = 5)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 2, point = 999,
            subtype = EventSubtype.msg_distant_battle_lost, city = 4)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 40, point = 2,
            subtype = EventSubtype.new_trade_route, city = 7, ok = 32)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 40, point = 3,
            subtype = EventSubtype.new_trade_route, city = 8)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 40, point = 4,
            subtype = EventSubtype.new_trade_route, city = 5)
        t.scenario_events.add(event = EventType.city_status_change, year = 25, month = Month.march,
            resource = Resource.grain, amount = 40, point = 5, subtype = EventSubtype.new_trade_route, city = 5)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 40, point = 7,
            subtype = EventSubtype.new_trade_route, city = 7, ok = 19)
        t.scenario_events.add(event = EventType.city_status_change, year = 16, month = Month.january,
            resource = Resource.grain, amount = 40, point = 8, subtype = EventSubtype.new_trade_route, city = 8)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 40, point = 9,
            subtype = EventSubtype.new_trade_route, city = 8)
        t.scenario_events.add(event = EventType.city_status_change, year = 15, month = Month.september,
            resource = Resource.grain, amount = 40, point = 10, subtype = EventSubtype.new_trade_route, city = 4)
        t.scenario_events.add(event = EventType.city_status_change, year = 35, month = Month.september,
            resource = Resource.grain, amount = 40, point = 11, subtype = EventSubtype.new_trade_route, city = 7)
        t.scenario_events.add(event = EventType.request, year = 0, month = Month.december,
            resource = Resource.timber, amount = 8, months = 12, point = 9, city = 8, ok = 15, refused = 1,
            late = 2)
        t.scenario_events.add(event = EventType.request, year = 1, month = Month.september,
            resource = Resource.deben, amount = 500, months = 6, point = 9,
            subtype = EventSubtype.construction_project, city = 5, ok = 15, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.request, year = 2, month = Month.september,
            resource = Resource.gamemeat, amount = 11, months = 12, point = 9, subtype = EventSubtype.festival,
            city = 7, ok = 15, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 4, point = 9,
            subtype = EventSubtype.msg_distant_battle_lost, city = 8, ok = 9)
        t.scenario_events.add(event = EventType.request, year = 5, month = Month.february,
            resource = Resource.bricks, amount = 10, months = 12, point = 9,
            subtype = EventSubtype.construction_project, city = 5, ok = 17, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.limestone, amount = 40, point = 9,
            subtype = EventSubtype.msg_distant_battle_lost, city = 5)
        t.scenario_events.add(event = EventType.request, year = 7, month = Month.april, resource = Resource.papyrus,
            amount = 12, months = 12, point = 7, city = 6, ok = 7, refused = 1, late = 7)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 36, month = Month.september, resource = Resource.limestone, amount = 40, point = 7,
            subtype = EventSubtype.msg_distant_battle_lost, city = 6)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 9,
            month = Month.july, resource = Resource.fish, amount = 18, months = 12, point = 2,
            subtype = EventSubtype.festival, city = 8, ok = 21, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 3, point = 2,
            subtype = EventSubtype.msg_distant_battle_lost, city = 7, ok = 3)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 11,
            month = Month.january, resource = Resource.reeds, amount = 26, months = 9, point = 3, city = 6, ok = 4,
            refused = 1, late = 4)
        t.scenario_events.add(event = EventType.request, year = 13, month = Month.september,
            resource = Resource.papyrus, amount = 32, months = 12, point = 6, city = 5, ok = 24, refused = 1,
            late = 2)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.bricks, amount = 64, point = 6,
            subtype = EventSubtype.msg_distant_battle_lost, city = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 17, month = Month.march,
            resource = Resource.bricks, amount = 73, point = 3, subtype = EventSubtype.msg_distant_battle_lost,
            city = 8)
        t.scenario_events.add(event = EventType.failed_flood, year = 20, month = Month.february,
            resource = Resource.grain, amount = 40, point = 9, subtype = EventSubtype.msg_distant_battle_lost,
            city = 7, ok = 27)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 7,
            month = Month.september, resource = Resource.fish, amount = 29, months = 9, point = 3,
            subtype = EventSubtype.famine, city = 8, ok = 29, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.failed_flood, year = 24, month = Month.february,
            resource = Resource.grain, amount = 40, point = 9, subtype = EventSubtype.msg_distant_battle_lost,
            city = 4, ok = 27)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 6, month = Month.september, resource = Resource.bricks, amount = 42, point = 9,
            subtype = EventSubtype.msg_distant_battle_lost, city = 6)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 22,
            month = Month.april, resource = Resource.grain, amount = 24, months = 12, point = 4,
            subtype = EventSubtype.famine, city = 5, ok = 33, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.demand_increase, year = 20, month = Month.november,
            resource = Resource.sandstone, amount = 40, point = 1, subtype = EventSubtype.msg_distant_battle_lost,
            city = 8)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 72, month = Month.september, resource = Resource.sandstone, amount = 40, point = 2,
            subtype = EventSubtype.msg_distant_battle_lost, city = 4)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.september, resource = Resource.grain, amount = 3, point = 4,
            subtype = EventSubtype.msg_distant_battle_lost, city = 8, ok = 5)
        t.scenario_events.add(event = EventType.demand_increase, year = 18, month = Month.september,
            resource = Resource.papyrus, amount = 40, point = 2, subtype = EventSubtype.msg_distant_battle_lost,
            city = 7)
        t.scenario_events.add(event = EventType.demand_increase, year = 60, month = Month.september,
            resource = Resource.papyrus, amount = 40, point = 2, subtype = EventSubtype.msg_distant_battle_lost,
            city = 4)
        t.scenario_events.add(event = EventType.request, year = 30, month = Month.march, resource = Resource.troops,
            amount = 15, months = 12, point = 2, subtype = EventSubtype.city_asks_for_troops, city = 7, ok = 0,
            refused = 1, late = 2, defeat = 66)
        t.scenario_events.add(event = EventType.request, year = 31, month = Month.july, resource = Resource.troops,
            amount = 36, months = 12, point = 2, subtype = EventSubtype.city_asks_for_troops, city = 7, ok = 0,
            refused = 1, late = 2, defeat = 66)
        t.scenario_events.add(event = EventType.request, year = 34, month = Month.january,
            resource = Resource.troops, amount = 60, months = 9, point = 2,
            subtype = EventSubtype.city_asks_for_troops, city = 8, ok = 0, refused = 1, late = 2, defeat = 66)
        t.scenario_events.add(event = EventType.city_status_change, year = 29, month = Month.september,
            resource = Resource.grain, amount = 40, point = 1, subtype = EventSubtype.lost_trade_route, city = 7)
    }

    function events_40_to_59(var t : mission_timeline_t) {
        t.scenario_events.add(event = EventType.request, year = 36, month = Month.august,
            resource = Resource.troops, amount = 36, months = 9, point = 2,
            subtype = EventSubtype.city_asks_for_troops, city = 6, ok = 41, refused = 1, late = 41, defeat = 66)
        t.scenario_events.add(event = EventType.message, trigger = EventTriggerType.only_via_event, year = 12,
            month = Month.december, resource = Resource.grain, amount = 100, months = 8, point = 2,
            subtype = EventSubtype.msg_city_saved, city = 7, ok = 42)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 9,
            month = Month.december, resource = Resource.troops, amount = 24, months = 12, point = 1,
            subtype = EventSubtype.distant_battle, city = 6, ok = 43, refused = 1, defeat = 66)
        t.scenario_events.add(event = EventType.message, trigger = EventTriggerType.only_via_event, year = 12,
            month = Month.december, resource = Resource.grain, amount = 100, months = 8, point = 1,
            subtype = EventSubtype.msg_battle_won, city = 5, ok = 44)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 6, month = Month.december, resource = Resource.grain, amount = 250, months = 2, point = 1,
            subtype = EventSubtype.new_trade_route, city = 5)
        t.scenario_events.add(event = EventType.perfect_flood, trigger = EventTriggerType.recurring, year = 40,
            month = Month.april, resource = Resource.grain, amount = 250, months = 2, point = 10, city = 5, ok = 46)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 9,
            month = Month.december, resource = Resource.luxury_goods, amount = 24, months = 2, point = 3,
            subtype = EventSubtype.festival, city = 4, ok = 0, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.request, year = 45, month = Month.february,
            resource = Resource.papyrus, amount = 32, months = 12, point = 6, city = 5, ok = 29, refused = 1,
            late = 2)
        t.scenario_events.add(event = EventType.failed_flood, year = 49, month = Month.april,
            resource = Resource.grain, amount = 150, months = 2, point = 3, city = 8, ok = 49)
        t.scenario_events.add(event = EventType.request, year = 49, month = Month.july,
            resource = Resource.gamemeat, amount = 19, months = 9, point = 4, subtype = EventSubtype.famine,
            city = 5, ok = 52, refused = 1, late = 2)
        t.scenario_events.add(event = EventType.request, year = 49, month = Month.june, resource = Resource.grain,
            amount = 19, months = 9, point = 2, subtype = EventSubtype.famine, city = 6, ok = 53, refused = 1,
            late = 2)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 49,
            month = Month.august, resource = Resource.fish, amount = 16, months = 9, point = 3,
            subtype = EventSubtype.famine, city = 8, ok = 54, refused = 1, late = 5)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.limestone, amount = 64, months = 2, point = 4,
            city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.sandstone, amount = 64, months = 2, point = 2,
            city = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.linen, amount = 32, months = 2, point = 3,
            city = 6)
        t.scenario_events.add(event = EventType.request, year = 55, month = Month.january,
            resource = Resource.troops, amount = 32, months = 6, point = 2,
            subtype = EventSubtype.city_asks_for_troops, city = 5, ok = 56, refused = 57, late = 57, defeat = 57)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 12, month = Month.january, resource = Resource.grain, amount = 3, months = 2, point = 999,
            city = 8, ok = 58, late = 0)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 12, month = Month.january, resource = Resource.grain, amount = 2, months = 2, point = 999,
            city = 6, ok = 58, ok_reason = EventReason.no_cause, late = 0)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 96,
            month = Month.january, resource = Resource.troops, amount = 17, months = 2, point = 2,
            subtype = EventSubtype.city_asks_for_troops, city = 6, ok = 56, refused = 57, late = 57, defeat = 57)
        t.scenario_events.add(event = EventType.contaminated_water, year = 60, month = Month.january,
            resource = Resource.grain, amount = 5, months = 2, point = 3, point_range = int2(1, 8), city = 8,
            ok = 60, late = 0)
    }

    function events_60_to_68(var t : mission_timeline_t) {
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 72,
            month = Month.january, resource = Resource.papyrus, amount = 14, months = 9, point = 6,
            point_range = int2(6, 9), city = 4, ok = 61, refused = 62, late = 62)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 9, month = Month.january, resource = Resource.grain, amount = 2, months = 2, point = 999,
            city = 7, ok = 60, ok_reason = EventReason.no_cause, late = 0)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 9, month = Month.january, resource = Resource.grain, amount = 5, months = 2, point = 999,
            city = 8, ok = 60, ok_reason = EventReason.no_cause, late = 0)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.by_favour, year = 1,
            month = Month.january, invader = EventInvader.egypt, amount = 40, months = 9, point = 1, city = 8,
            ok = 64, ok_reason = EventReason.specific, late = 0)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.only_via_event, year = 0,
            month = Month.january, invader = EventInvader.egypt, amount = 40, point = 2, city = 8, ok = 65,
            ok_reason = EventReason.specific, late = 0)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.only_via_event, year = 0,
            month = Month.january, invader = EventInvader.egypt, amount = 40, point = 3, city = 7, late = 0)
        t.scenario_events.add(event = EventType.message, trigger = EventTriggerType.only_via_event, year = 4,
            month = Month.january, resource = Resource.grain, amount = 5, months = 2, point = 2,
            subtype = EventSubtype.msg_distant_battle_lost, city = 5, late = 0)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.recurring, year = 26,
            month = Month.january, resource = Resource.bricks, amount = 96, months = 2, point = 9, city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.recurring, year = 46,
            month = Month.july, resource = Resource.limestone, amount = 96, months = 2, point = 4, city = 4)
    }
}
