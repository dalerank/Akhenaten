module m_038_valley_thutmose

require mission_base

// Mission 38 — Thutmose in the Valley (Deir el-Medina), "The First Tomb". Rank 5 (Royal Mayor).
//
// - ok, refused and late of an event are indices of the list it stands in.
// - The population that unlocks the lamp and paint workshops and the tomb is provisional: the original's tutorial steps
//   are not known yet.
// - The scenario enemy is Nubian, but no Nubian army is sent.
[mission(id = 38)]
struct ValleyThutmose : MissionBase {
    tutorial_lamps_unlocked : bool = false
    tutorial_tomb_unlocked : bool = false

    function config(var m : mission_config_t) {
        m.title = "Thutmose in the Valley"
        m.map_file = "data/maps/m_038_valley_thutmose.map"
        m.briefing_speech = "Voice/Mission/C38_mission.mp3"
        m.victory_speech = "Voice/Mission/C38_victory.mp3"
        m.next_mission = 39

        m.player_rank = 5
        m.initial_funds.set(16000, 8000, 8000, 8000, 6000)
        m.rescue_loans.set(5000, 3330, 2500, 1670, 1325)
        m.debt_interest.set(5, 7, 9, 11, 13)

        m.goals.population.goal = 2000
        m.goals.culture = 35
        m.goals.prosperity = 40
        m.goals.monuments = 13
        m.goals.kingdom = 65
        m.goals.housing_count = 0
        m.goals.housing_level = 14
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
            BuildingType.bricklayers_guild, BuildingType.small_statue, BuildingType.medium_statue,
            BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.jewels_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.chariots_workshop,
            BuildingType.weaponsmith, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.dock,
            BuildingType.shipwright, BuildingType.transport_wharf, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.lettuce_farm, BuildingType.henna_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.gemstone_mine, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_bast,
            BuildingType.shrine_bast, BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school,
            BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school, BuildingType.library
        ])
        m.burial_provisions.set([
            (Resource.beer, 3), (Resource.linen, 4), (Resource.gems, 4), (Resource.luxury_goods, 6),
            (Resource.chariots, 1)
        ])

        m.entry_point = int2(179, 67)
        m.exit_point = int2(209, 128)
        m.river_entry_point = int2(110, 3)
        m.river_exit_point = int2(189, 147)
        m.predators.add(tile = int2(215, 111))
        m.predators.add(tile = int2(60, 83))
        m.predators.add(tile = int2(86, 66))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(592, 548), route = 3,
            cost_to_open = 825, by_sea = true, sells = [(Resource.straw, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.beer, 2500), (Resource.flax, 1500), (Resource.lamps, 1500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign_trading, idx = 1, pos = int2(734, 1492), route = 5,
            cost_to_open = 940, by_sea = true, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.linen, 2500), (Resource.paint, 1500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 2, pos = int2(521, 466),
            route = 2, cost_to_open = 940, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.meat, 2500), (Resource.beer, 4000), (Resource.papyrus, 2500),
                (Resource.chariots, 1500)], buys = [(Resource.chickpeas, 2500), (Resource.barley, 2500)],
            other_limits = [(Resource.luxury_goods, 1500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 3, pos = int2(578, 720))
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 5, pos = int2(1133, 1325), route = 6,
            cost_to_open = 525, sells = [(Resource.gems, 2500), (Resource.luxury_goods, 2500)],
            buys = [(Resource.chickpeas, 2500), (Resource.pottery, 1500)])
        m.cities.add(name = "Sawu", kind = EmpireCity.foreign, idx = 6, pos = int2(910, 829), route = 8)
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 7, pos = int2(872, 123))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(830, 932), route = 1,
            cost_to_open = 80, by_sea = true, sells = [(Resource.meat, 2500), (Resource.barley, 2500)],
            buys = [(Resource.bricks, 4000)])
        m.cities.add(name = "Deir el-Medina", kind = EmpireCity.ours, idx = 34, pos = int2(774, 968),
            produces = [Resource.chickpeas, Resource.clay, Resource.flax, Resource.henna])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 35, pos = int2(678, 61), route = 7,
            cost_to_open = 1700, by_sea = true, sells = [(Resource.oil, 4000)],
            buys = [(Resource.linen, 1500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 36, pos = int2(892, 42))
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 37, pos = int2(895, 1186), route = 4)

        m.routes.add(route = 1, by_sea = true, points = [
            (828, 948), (817, 957), (820, 966), (815, 979), (814, 983), (806, 986)
        ])
        m.routes.add(route = 2, by_sea = true, deviation = 8, points = [(774, 968), (521, 466)])
        m.routes.add(route = 3, by_sea = true, deviation = 8, points = [(774, 968), (592, 548)])
        m.routes.add(route = 4, by_sea = true, points = [
            (898, 1198), (893, 1190), (893, 1178), (882, 1157), (888, 1135), (880, 1117), (884, 1102), (879, 1090),
            (845, 1019), (833, 1011), (826, 998), (810, 986)
        ])
        m.routes.add(route = 5, by_sea = true, deviation = 8, points = [(774, 968), (734, 1492)])
        m.routes.add(route = 6, points = [
            (1135, 1330), (1108, 1317), (1047, 1252), (948, 1192), (939, 1132), (913, 1102), (904, 1064)
        ])
        m.routes.add(route = 7, by_sea = true, deviation = 8, points = [(774, 968), (678, 61)])
        m.routes.add(route = 8, points = [
            (914, 860), (907, 875), (890, 888), (858, 913), (839, 930), (833, 964), (821, 978), (812, 983)
        ])

        m.ornaments.add(pos = int2(498, 512), image_id = 13864, expanded_image_id = 9)
        m.ornaments.add(pos = int2(615, 707), image_id = 13863, expanded_image_id = 8)
        m.ornaments.add(pos = int2(635, 711), image_id = 13863, expanded_image_id = 8)
        m.ornaments.add(pos = int2(599, 512), image_id = 13859, expanded_image_id = 4)
        m.ornaments.add(pos = int2(616, 733), image_id = 13856, expanded_image_id = 1)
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
        t.start_message = "message_mission_thutmose_valley"
        t.start_year = -1490
        t.climate = Climate.desert
        t.monuments.set([GoalMonument.small_royal_tomb, GoalMonument.none, GoalMonument.none])
        t.empire_map = 21
        t.enemy = EnemyType.nubian

        t.scenario_events.add(event = EventType.clay_pit_flood, year = 9, month = Month.august,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 6)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, year = 1, month = Month.september,
            resource = Resource.beer, amount = 16, months = 12, point = 2, city = 6, ok = 2)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.henna, amount = 5, months = 12, point = 2, city = 8, ok = 3,
            refused = 4, late = 5)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 3, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 2, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 1, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.failed_flood, year = 4, month = Month.july,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 6)
        t.scenario_events.add(event = EventType.request, year = 4, month = Month.april, resource = Resource.linen,
            amount = 5, months = 8, point = 8, city = 6, ok = 8, refused = 4, late = 9)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 8,
            subtype = EventSubtype.new_trade_route, city = 6)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.oil, amount = 5, months = 12, point = 8, city = 7)
        t.scenario_events.add(event = EventType.request, year = 5, month = Month.may, resource = Resource.paint,
            amount = 7, months = 10, point = 3, city = 7, ok = 11, ok_reason = EventReason.direct_result,
            refused = 12, refused_reason = EventReason.direct_result, late = 11,
            late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.price_decrease, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.straw, amount = 3, months = 12, point = 1, city = 4)
        t.scenario_events.add(event = EventType.price_increase, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.straw, amount = 3, months = 12, point = 1, city = 7)
        t.scenario_events.add(event = EventType.request, year = 6, month = Month.january, resource = Resource.henna,
            amount = 12, months = 10, point = 4, city = 5, ok = 14, refused = 4, late = 14,
            late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 4,
            subtype = EventSubtype.new_trade_route, city = 7)
        t.scenario_events.add(event = EventType.request, year = 8, month = Month.april, resource = Resource.oil,
            amount = 5, months = 9, point = 2, city = 6, ok = 3, refused = 4, late = 5)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.by_favour, year = 1,
            month = Month.january, invader = EventInvader.pharaoh, amount = 13, months = 12, point = 1,
            point_range = int2(1, 2), city = 6)
        t.scenario_events.add(event = EventType.request, year = 8, month = Month.february,
            resource = Resource.bricks, amount = 6, months = 12, point = 1,
            subtype = EventSubtype.construction_project, city = 5, ok = 3, refused = 4, late = 5)
        t.scenario_events.add(event = EventType.request, year = 10, month = Month.may, resource = Resource.clay,
            amount = 8, months = 9, point = 6, city = 6, ok = 3, refused = 4, late = 5)
        t.scenario_events.add(event = EventType.request, year = 13, month = Month.april, resource = Resource.grain,
            amount = 8, months = 12, point = 4, city = 7, ok = 3, refused = 4, late = 5)
    }

    function on_event_population_changed(value : int) {
        if (!tutorial_lamps_unlocked && value >= 400) {
            use_building(BuildingType.lamp_workshop)
            use_building(BuildingType.paint_workshop)
            use_building(BuildingType.artisans_guild)
            tutorial_lamps_unlocked = true
        }
        if (!tutorial_tomb_unlocked && value >= 800) {
            use_building(BuildingType.small_royal_tomb)
            tutorial_tomb_unlocked = true
        }
    }
}
