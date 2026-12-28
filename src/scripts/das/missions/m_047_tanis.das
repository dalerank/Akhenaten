module m_047_tanis

require mission_base

// Mission 47 — Tanis, "Rebirth of a Navy". Rank 6 (Royal Governor).
//
// - The numbers in ok, refused, late and defeat are indices of scenario_events, point is the trade route of a city.
// - The raids are the invasions 0, 5 and 12 of the original; their rows in scenario_events are empty to keep the
//   indices.
// - The points 9 to 11 are the sea points 0 to 2. The map has two, so 11 is the first one again.
// - The wharf for warships follows the briefing, the original does not allow it.
// - The campaign Ancient Conquerors ends here and must not go on to mission 48.
[mission(id = 47)]
struct Tanis : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Tanis"
        m.map_file = "data/maps/m_047_tanis.map"
        m.briefing_speech = "Voice/Mission/C47_mission.mp3"
        m.victory_speech = "Voice/Mission/C47_victory.mp3"
        m.next_mission = -1

        m.player_rank = 6
        m.initial_funds.set(16000, 8000, 8000, 8000, 6000)
        m.rescue_loans.set(4000, 2670, 2000, 1340, 1060)
        m.debt_interest.set(5, 6, 8, 10, 12)

        m.goals.population = 2500
        m.goals.culture = 30
        m.goals.prosperity = 40
        m.goals.kingdom = 45
        m.goals.housing_count = 0
        m.goals.housing_level = 10
        m.goals.survival_time = 10
        m.goals.milestone25_year = 3
        m.goals.milestone50_year = 6
        m.goals.milestone75_year = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.irrigation_ditch, BuildingType.village_palace,
            BuildingType.town_palace, BuildingType.city_palace, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.chariots_workshop, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.fishing_wharf, BuildingType.low_bridge,
            BuildingType.ferry, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm,
            BuildingType.figs_farm, BuildingType.chickpeas_farm, BuildingType.pomegranates_farm,
            BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.gold_mine, BuildingType.gemstone_mine,
            BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.sandstone_quarry,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_seth, BuildingType.shrine_seth, BuildingType.temple_complex_osiris,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_seth, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school,
            BuildingType.library, BuildingType.zoo
        ])

        m.entry_point = int2(92, 161)
        m.exit_point = int2(107, 146)
        m.river_entry_point = int2(35, 50)
        m.river_exit_point = int2(125, 126)
        m.disembark_points.set([(31, 96), (14, 96)])
        m.fishing_points.set([(46, 101), (96, 66), (59, 78)])
        m.invasion_points_land.set([(107, 87), (86, 73)])
        m.invasion_points_sea.set([(145, 5), (166, 13)])
        m.predators.add(tile = int2(65, 75))
        m.predators.add(tile = int2(135, 58))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Tanis", kind = EmpireCity.ours, idx = 4, pos = int2(587, 388),
            produces = [Resource.pomegranates, Resource.fish, Resource.clay, Resource.reeds],
            buys = [(Resource.beer, NO_LIMIT), (Resource.linen, NO_LIMIT), (Resource.stone, NO_LIMIT),
                (Resource.limestone, NO_LIMIT), (Resource.sandstone, NO_LIMIT)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 5, pos = int2(679, 49), route = 1,
            cost_to_open = 800, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.pomegranates, 1500), (Resource.beer, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 11, pos = int2(540, 497),
            route = 2, cost_to_open = 150, sells = [(Resource.chickpeas, 2500), (Resource.barley, 2500)],
            buys = [(Resource.pottery, 4000), (Resource.beer, 2500), (Resource.timber, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Athens", kind = EmpireCity.foreign_trading, idx = 48, pos = int2(20, 0), route = 3,
            cost_to_open = 1000, by_sea = true,
            sells = [(Resource.weapons, 2500), (Resource.pottery, 2500), (Resource.luxury_goods, 2500)],
            buys = [(Resource.pomegranates, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Abu", kind = EmpireCity.foreign, idx = 0, pos = int2(874, 1158))
        m.cities.add(name = "Behdet", kind = EmpireCity.foreign, idx = 1, pos = int2(836, 1069))
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 2, pos = int2(891, 68))
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 3, pos = int2(349, 1037))
        m.cities.add(name = "Farafra Oasis", kind = EmpireCity.foreign, idx = 6, pos = int2(327, 831))
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 7, pos = int2(846, 280))
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian, idx = 8, pos = int2(534, 626))
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign, idx = 9, pos = int2(896, 233))
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 10, pos = int2(22, 341))
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 12, pos = int2(587, 721))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 14, pos = int2(797, 1011))
        m.cities.add(name = "On", kind = EmpireCity.egyptian, idx = 15, pos = int2(572, 454))
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign, idx = 16, pos = int2(962, 10))
        m.cities.add(name = "Migdol", kind = EmpireCity.egyptian, idx = 17, pos = int2(657, 379))
        m.cities.add(name = "Sauty", kind = EmpireCity.egyptian, idx = 18, pos = int2(636, 790))
        m.cities.add(name = "Sawu", kind = EmpireCity.foreign, idx = 19, pos = int2(907, 834))
        m.cities.add(name = "Sharuhen", kind = EmpireCity.foreign, idx = 20, pos = int2(836, 359))
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian, idx = 21, pos = int2(687, 871))
        m.cities.add(name = "Timna", kind = EmpireCity.foreign, idx = 22, pos = int2(905, 453))
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 23, pos = int2(877, 121))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 24, pos = int2(820, 960))

        m.routes.add(route = 1, by_sea = true, points = [
            (715, 70), (864, 118), (872, 140), (861, 178), (855, 216), (844, 248), (848, 286), (814, 313),
            (770, 334), (725, 336), (680, 360), (640, 356), (629, 379), (614, 393)
        ])
        m.routes.add(route = 2, points = [(566, 520), (566, 491), (564, 472), (579, 446), (589, 439), (598, 418)])
        m.routes.add(route = 3, by_sea = true, points = [
            (46, 30), (71, 53), (83, 79), (118, 101), (245, 123), (275, 128), (293, 155), (502, 339), (542, 335),
            (570, 342), (593, 328), (633, 342), (638, 355), (627, 382), (621, 393)
        ])

        m.ornaments.add(pos = int2(561, 552), image_id = 13859, expanded_image_id = 4)
        m.ornaments.add(pos = int2(507, 486), image_id = 13864, expanded_image_id = 9)
        m.ornaments.add(pos = int2(539, 502), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(577, 601), image_id = 13858, expanded_image_id = 3)
        m.ornaments.add(pos = int2(516, 507), image_id = 13855)
        m.ornaments.add(pos = int2(836, 935), image_id = 13869, expanded_image_id = 14)

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_tanis"
        t.image_packs.set([Pack.enemy_persian, Pack.enemy_egyptian])
        t.start_year = -395
        t.monuments.set([GoalMonument.none, GoalMonument.none, GoalMonument.none])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.persian

        t.scenario_events.add()
        t.scenario_events.add(event = EventType.request, year = 2, month = Month.august,
            resource = Resource.papyrus, amount = 7, months = 6, point = 2, city = 7, sender = EventSender.pharaoh,
            ok = 2, refused = 4, late = 3, late_reason = EventReason.direct_result)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.chickpeas, amount = 7, months = 12, point = 2,
            city = 6)
        t.scenario_events.add(event = EventType.price_increase, trigger = EventTriggerType.only_via_event, year = 1,
            month = Month.january, resource = Resource.chickpeas, amount = 4, months = 12, point = 1, city = 4,
            ok = 0)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 2,
            subtype = EventSubtype.lost_trade_route, city = 4, ok = 17, ok_reason = EventReason.no_cause)
        t.scenario_events.add()
        t.scenario_events.add(event = EventType.locusts, year = 5, month = Month.may, resource = Resource.grain,
            amount = 8, months = 12, point = 1, city = 5)
        t.scenario_events.add(event = EventType.request, year = 3, month = Month.july, resource = Resource.papyrus,
            amount = 5, months = 6, point = 3, city = 5, ok = 8, refused = 9, late = 10)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 5, months = 12, point = 1,
            city = 6)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 3,
            subtype = EventSubtype.lost_trade_route, city = 5)
        t.scenario_events.add(event = EventType.demand_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.pomegranates, amount = 8, months = 12, point = 3,
            city = 5)
        t.scenario_events.add(event = EventType.city_status_change, year = 7, month = Month.june,
            resource = Resource.grain, amount = 8, months = 12, point = 1, subtype = EventSubtype.lost_trade_route,
            city = 4)
        t.scenario_events.add()
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.recurring, year = 5,
            month = Month.april, resource = Resource.fish, amount = 9, months = 8, point = 2,
            subtype = EventSubtype.festival, city = 6, sender = EventSender.pharaoh, ok = 14, refused = 15,
            late = 16)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.weapons, amount = 11, months = 12, point = 2,
            city = 8, ok = 16)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 2,
            city = 4)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 5)
        t.scenario_events.add(event = EventType.request, trigger = EventTriggerType.only_via_event, year = 8,
            month = Month.january, resource = Resource.reeds, amount = 10, months = 12, point = 2, city = 6,
            ok = 18, refused = 15, late = 18, late_reason = EventReason.in_spite_of)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 2,
            subtype = EventSubtype.new_trade_route, city = 8)
        t.scenario_events.add(event = EventType.invasion, trigger = EventTriggerType.by_favour, year = 1,
            month = Month.january, invader = EventInvader.pharaoh, amount = 26, months = 11, point = 1,
            point_range = int2(1, 2), city = 8)

        t.raids.add(key = "i0", id = 0, year = 4, month = Month.january, size = 0, months = 2,
            point_range = int2(9, 10), target = EventAttack.troops, warships = 3)
        t.raids.add(key = "i5", id = 5, year = 6, month = Month.march, size = 16, months = 8, point = 11,
            target = EventAttack.best_buildings, warships = 5, next = "i0_copy", next_delay = 4)
        t.raids.add(key = "i0_copy", id = 20, size = 0, months = 2, point_range = int2(9, 10),
            target = EventAttack.troops, warships = 3)
        t.raids.add(key = "i12", id = 12, year = 8, month = Month.march, size = 12, months = 10,
            point_range = int2(10, 12), warships = 4)
    }
}
