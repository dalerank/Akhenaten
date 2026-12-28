module m_039_valley_tut

require mission_base

// Mission 39 — Tut in the Valley, "Death of Tutankhamun". Rank 6 (Royal Governor).
//
// - ok, refused and late of an event are indices of the list it stands in (54 of the wage event is past its end).
// - The small royal tomb in the menu is carried over from mission 38.
// - The scenario enemy is Nubian, but no army is sent.
[mission(id = 39)]
struct ValleyTut : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Tut in the Valley"
        m.map_file = "data/maps/m_039_valley_tut.map"
        m.briefing_speech = "Voice/Mission/C39_mission.mp3"
        m.victory_speech = "Voice/Mission/C39_victory.mp3"
        m.next_mission = 40

        m.player_rank = 6
        m.initial_funds.set(17000, 8500, 8500, 8500, 6375)
        m.rescue_loans.set(6000, 4000, 3000, 2000, 1590)
        m.debt_interest.set(8, 10, 12, 14, 16)
        m.carry_monuments = true

        m.goals.population = 1500
        m.goals.culture.goal = 35
        m.goals.prosperity.goal = 40
        m.goals.monuments = 22
        m.goals.kingdom = 45
        m.goals.housing_count = 0
        m.goals.housing_level = 14
        m.goals.time_limit = 8
        m.goals.milestone25_year = 2
        m.goals.milestone50_year = 4
        m.goals.milestone75_year = 6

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
            BuildingType.shipwright, BuildingType.transport_wharf, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.lettuce_farm, BuildingType.henna_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.gemstone_mine, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library,
            BuildingType.small_royal_tomb, BuildingType.medium_royal_tomb
        ])
        m.burial_provisions.set([
            (Resource.weapons, 3), (Resource.pottery, 6), (Resource.linen, 2), (Resource.luxury_goods, 6),
            (Resource.chariots, 1)
        ])

        m.entry_point = int2(142, 194)
        m.exit_point = int2(149, 187)
        m.river_entry_point = int2(109, 4)
        m.river_exit_point = int2(189, 147)
        m.predators.add(tile = int2(71, 58))
        m.predators.add(tile = int2(59, 83))
        m.predators.add(tile = int2(104, 85))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(591, 542), route = 2,
            cost_to_open = 370, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.weapons, 2500), (Resource.beer, 2500),
                (Resource.timber, 1500), (Resource.chariots, 1500)],
            buys = [(Resource.chickpeas, 2500), (Resource.pottery, 1500)],
            other_limits = [(Resource.luxury_goods, 2500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 1, pos = int2(734, 1492))
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 2, pos = int2(521, 466))
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 3, pos = int2(578, 720))
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign, idx = 5, pos = int2(1133, 1325))
        m.cities.add(name = "Sawu", kind = EmpireCity.foreign_trading, idx = 6, pos = int2(910, 829), route = 4,
            cost_to_open = 245, sells = [(Resource.luxury_goods, 2500), (Resource.oil, 1500)],
            buys = [(Resource.grain, 4000), (Resource.beer, 2500), (Resource.lamps, 1500)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 7, pos = int2(872, 123))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(830, 932), route = 1,
            cost_to_open = 80, by_sea = true, sells = [(Resource.barley, 2500), (Resource.linen, 2500)],
            buys = [(Resource.pottery, 2500), (Resource.henna, 2500)])
        m.cities.add(name = "Deir el-Medina", kind = EmpireCity.ours, idx = 34, pos = int2(779, 953),
            produces = [Resource.lettuce, Resource.chickpeas, Resource.clay, Resource.henna])
        m.cities.add(name = "Enkomi", kind = EmpireCity.egyptian, idx = 35, pos = int2(678, 61))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 36, pos = int2(892, 42))
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 37, pos = int2(895, 1186), route = 3,
            cost_to_open = 335, by_sea = true, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.beer, 2500), (Resource.timber, 4000), (Resource.paint, 2500)])

        m.routes.add(route = 1, by_sea = true, points = [
            (834, 944), (826, 950), (818, 958), (819, 966), (818, 971), (814, 976)
        ])
        m.routes.add(route = 2, by_sea = true, deviation = 8, points = [(779, 953), (591, 542)])
        m.routes.add(route = 3, by_sea = true, deviation = 8, points = [(779, 953), (895, 1186)])
        m.routes.add(route = 4, points = [
            (914, 858), (929, 879), (930, 903), (930, 944), (919, 956), (904, 964), (871, 961), (848, 972)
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
        t.start_message = "message_mission_tutankhamun_valley"
        t.start_year = -1325
        t.climate = Climate.desert
        t.monuments.set([GoalMonument.medium_royal_tomb, GoalMonument.none, GoalMonument.none])
        t.empire_map = 21
        t.enemy = EnemyType.nubian

        t.scenario_events.add(event = EventType.perfect_flood, year = 0, month = Month.november,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 7, ok = 9,
            ok_reason = EventReason.specific)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 1,
            month = Month.february, resource = Resource.lettuce, amount = 4, months = 7, point = 2, city = 5,
            ok = 2, refused = 3, late = 2)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 3, months = 12, point = 1,
            city = 4)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 3, months = 12, point = 1,
            city = 8)
        t.scenario_events.add(event = EventType.request, year = 2, month = Month.february,
            resource = Resource.pottery, amount = 4, months = 8, point = 4, city = 4, ok = 5, refused = 6,
            refused_reason = EventReason.direct_result, late = 5)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.oil, amount = 4, months = 12, point = 4, city = 4)
        t.scenario_events.add(event = EventType.price_increase, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.luxury_goods, amount = 5, months = 12, point = 1, city = 7)
        t.scenario_events.add(event = EventType.sea_trade_problem, year = 5, month = Month.may,
            resource = Resource.grain, amount = 8, months = 12, point = 3, city = 6)
        t.scenario_events.add(event = EventType.wage_decrease, year = 3, month = Month.march,
            resource = Resource.grain, amount = 3, months = 12, point = 1, city = 6, ok = 54)
        t.scenario_events.add(event = EventType.clay_pit_flood, trigger = EventTriggerType.only_via_event,
            year = 10, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 1,
            city = 5)
        t.scenario_events.add(event = EventType.request, year = 4, month = Month.january, resource = Resource.henna,
            amount = 5, months = 8, point = 1, city = 4, ok = 11, refused = 3)
        t.scenario_events.add(event = EventType.demand_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.pottery, amount = 8, months = 12, point = 1,
            city = 7)
    }
}
