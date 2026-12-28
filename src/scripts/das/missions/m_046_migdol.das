module m_046_migdol

require mission_base

// Mission 46 — Migdol, "Repel the Assyrians". Rank 5 (Royal Mayor).
//
// - The numbers in ok, refused, late and defeat are indices of scenario_events, point is the trade route of a city.
// - The raids are the invasions 6 to 9 of the original. The map has no invasion points, so they come in by the exit.
// - The original allows almost no buildings; the list here follows the briefing (military, weapons trade).
[mission(id = 46)]
struct Migdol : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Migdol"
        m.map_file = "data/maps/m_046_migdol.map"
        m.briefing_speech = "Voice/Mission/C46_mission.mp3"
        m.victory_speech = "Voice/Mission/C46_victory.mp3"
        m.next_mission = 47

        m.player_rank = 5
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(5000, 3330, 2500, 1670, 1325)
        m.debt_interest.set(4, 5, 7, 9, 11)

        m.goals.population = 1000
        m.goals.culture = 10
        m.goals.prosperity = 15
        m.goals.housing_count = 0
        m.goals.housing_level = 10
        m.goals.survival_time = 7
        m.goals.milestone25_year = 2
        m.goals.milestone50_year = 4
        m.goals.milestone75_year = 6

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.irrigation_ditch, BuildingType.village_palace,
            BuildingType.town_palace, BuildingType.city_palace, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.plaza,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.jewels_workshop,
            BuildingType.weaver_workshop, BuildingType.papyrus_workshop, BuildingType.bricks_workshop,
            BuildingType.chariots_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.dock, BuildingType.fishing_wharf, BuildingType.low_bridge,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.lettuce_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.gold_mine, BuildingType.gemstone_mine,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_ptah, BuildingType.temple_complex_seth,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school
        ])

        m.entry_point = int2(71, 96)
        m.exit_point = int2(71, 16)
        m.river_entry_point = int2(7, 48)
        m.river_exit_point = int2(48, 102)
        m.fishing_points.set([(14, 54), (34, 79), (22, 43)])
        m.predators.add(tile = int2(95, 62))
        m.prey.add(tile = int2(27, 68))

        m.map_buildings.add(hint = "upper gate", kind = BuildingType.decorative_gatehouse, tile = int2(69, 61),
            orientation = 1)
        m.map_buildings.add(hint = "lower gate", kind = BuildingType.decorative_gatehouse, tile = int2(69, 87),
            orientation = 1)
        m.map_buildings.add(hint = "tower left of the upper gate", kind = BuildingType.tower, tile = int2(50, 62))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Migdol", kind = EmpireCity.ours, idx = 15, pos = int2(659, 377),
            produces = [Resource.lettuce, Resource.chickpeas, Resource.fish, Resource.reeds],
            buys = [(Resource.gems, NO_LIMIT), (Resource.copper, NO_LIMIT), (Resource.sandstone, NO_LIMIT)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 4, pos = int2(679, 49), route = 1,
            cost_to_open = 700, by_sea = true, sells = [(Resource.fish, 2500), (Resource.copper, 4000)],
            buys = [(Resource.chickpeas, 4000), (Resource.beer, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 10, pos = int2(540, 497),
            route = 2, cost_to_open = 200,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.barley, 2500),
                (Resource.chariots, 2500)],
            buys = [(Resource.weapons, 2500), (Resource.luxury_goods, 2500), (Resource.papyrus, 2500),
                (Resource.copper, 2500)])
        m.cities.add(name = "Timna", kind = EmpireCity.foreign_trading, idx = 20, pos = int2(912, 459), route = 3,
            cost_to_open = 280,
            sells = [(Resource.weapons, 2500), (Resource.pottery, 2500), (Resource.copper, 2500)],
            buys = [(Resource.fish, 4000), (Resource.beer, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Abu", kind = EmpireCity.foreign, idx = 0, pos = int2(874, 1158))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 1, pos = int2(891, 68))
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 2, pos = int2(349, 1037))
        m.cities.add(name = "Djedu", kind = EmpireCity.egyptian, idx = 3, pos = int2(535, 389))
        m.cities.add(name = "Farafra Oasis", kind = EmpireCity.foreign, idx = 5, pos = int2(327, 831))
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 6, pos = int2(846, 280))
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian, idx = 7, pos = int2(534, 626))
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 8, pos = int2(897, 238))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 9, pos = int2(22, 341))
        m.cities.add(name = "Mycenae", kind = EmpireCity.foreign, idx = 11, pos = int2(27, 15))
        m.cities.add(name = "On", kind = EmpireCity.egyptian, idx = 13, pos = int2(572, 454))
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign, idx = 14, pos = int2(962, 10))
        m.cities.add(name = "Sawu", kind = EmpireCity.foreign, idx = 16, pos = int2(907, 834))
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.foreign, idx = 17, pos = int2(796, 563))
        m.cities.add(name = "Sharuhen", kind = EmpireCity.foreign, idx = 18, pos = int2(836, 359))
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian, idx = 19, pos = int2(687, 871))
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 21, pos = int2(877, 121))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 22, pos = int2(818, 966))

        m.routes.add(route = 1, by_sea = true, points = [
            (714, 76), (734, 83), (757, 100), (828, 131), (865, 144), (865, 175), (854, 207), (847, 250), (844, 279),
            (830, 303), (799, 326), (768, 338), (725, 339), (710, 347), (691, 359), (679, 382)
        ])
        m.routes.add(route = 2, points = [
            (581, 524), (594, 509), (599, 496), (599, 479), (612, 470), (633, 448), (653, 439), (664, 430),
            (675, 416), (672, 408)
        ])
        m.routes.add(route = 3, points = [(914, 478), (875, 477), (841, 460), (739, 436), (693, 405)])

        m.ornaments.add(pos = int2(561, 552), image_id = 13859, expanded_image_id = 4)
        m.ornaments.add(pos = int2(507, 486), image_id = 13864, expanded_image_id = 9)
        m.ornaments.add(pos = int2(539, 502), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(577, 601), image_id = 13858, expanded_image_id = 3)
        m.ornaments.add(pos = int2(516, 507), image_id = 13855)

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_migdol"
        t.image_packs.set([Pack.enemy_assyrian, Pack.enemy_egyptian])
        t.start_year = -677
        t.monuments.set([GoalMonument.none, GoalMonument.none, GoalMonument.none])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.assyrian

        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.copper, amount = 10, months = 12, point = 2,
            city = 7, sender = EventSender.pharaoh)
        t.scenario_events.add(event = EventType.contaminated_water, year = 5, month = Month.july,
            resource = Resource.grain, amount = 8, months = 12, point = 1, city = 5)
        t.scenario_events.add(tag = 1002, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 2, month = Month.january, resource = Resource.grain,
            amount = 8, months = 12, point = 1, subtype = EventSubtype.lost_trade_route, city = 4)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 3,
            month = Month.july, resource = Resource.lettuce, amount = 6, months = 6, point = 2,
            subtype = EventSubtype.famine, city = 8, ok = 0, refused = 4, late = 5)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.papyrus, amount = 7, months = 12, point = 2,
            city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.weapons, amount = 5, months = 12, point = 2,
            city = 7)

        t.raids.add(key = "i6", id = 6, year = 1, month = Month.may, size = 4, months = 1, point = 1,
            target = EventAttack.troops)
        t.raids.add(key = "i7", id = 7, year = 2, month = Month.september, size = 8, months = 4,
            point_range = int2(1, 2), target = EventAttack.troops, fires = 1002,
            ok_reason = EventReason.direct_result)
        t.raids.add(key = "i8", id = 8, year = 4, month = Month.april, size = 15, months = 4,
            point_range = int2(2, 3), target = EventAttack.food)
        t.raids.add(key = "i9", id = 9, year = 5, month = Month.april, size = 25, months = 5,
            point_range = int2(4, 5), target = EventAttack.best_buildings)
    }
}
