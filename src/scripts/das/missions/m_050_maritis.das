module m_050_maritis

require mission_base

// Mission 50 — Maritis, "Caesar and Cleopatra". Rank 1 (Village Noble).
//
// - The numbers in ok, refused, late and defeat are indices of scenario_events, point is the trade route of a city.
// - The raids are the invasions 3, 4 and 13 of the original; their rows in scenario_events are empty to keep the
//   indices. The map has no invasion points, so they come in by the exit.
// - The scenario enemy is Roman, but only Egyptian armies are sent.
// - The gifts with the indices 0, 1, 2 and 19 have already been given in the original, they only keep the indices.
[mission(id = 50)]
struct Maritis : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Maritis"
        m.map_file = "data/maps/m_050_maritis.map"
        m.briefing_speech = "Voice/Mission/C50_mission.mp3"
        m.victory_speech = "Voice/Mission/C50_victory.mp3"
        m.next_mission = 51

        m.player_rank = 1
        m.initial_funds.set(5804, 2902, 2902, 2902, 2176)
        m.rescue_loans.set(3000, 2000, 1500, 1005, 795)
        m.debt_interest.set(4, 5, 7, 9, 11)

        m.goals.population = 1000
        m.goals.culture = 10
        m.goals.prosperity = 25
        m.goals.kingdom = 35
        m.goals.housing_count = 15
        m.goals.housing_level = 4
        m.goals.survival_time = 7
        m.goals.milestone25_year = 3
        m.goals.milestone50_year = 4
        m.goals.milestone75_year = 5
        m.start_ratings.culture = 5

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.firehouse,
            BuildingType.architect_post, BuildingType.police_station, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.irrigation_ditch, BuildingType.work_camp,
            BuildingType.wood_cutters, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.bricklayers_guild, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.jewels_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.weaponsmith,
            BuildingType.chariots_workshop, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.dock, BuildingType.fishing_wharf, BuildingType.low_bridge,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm,
            BuildingType.chickpeas_farm, BuildingType.lettuce_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.gold_mine, BuildingType.gemstone_mine, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.zoo
        ])

        m.entry_point = int2(113, 93)
        m.exit_point = int2(106, 100)
        m.river_entry_point = int2(3, 66)
        m.river_exit_point = int2(54, 122)
        m.fishing_points.set([(41, 99), (69, 110), (56, 93), (31, 76)])
        m.predators.add(tile = int2(80, 123))
        m.predators.add(tile = int2(35, 88))
        m.predators.add(tile = int2(60, 25))

        m.map_buildings.add(hint = "meager shanty 1x1 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(92, 80), population = 9, stored = [(Resource.meat, 51), (Resource.fish, 54)],
            water_supply = 82, apothecary = 95, physician = 59, temple_ra = 70, temple_ptah = 95,
            house_happiness = 100)
        m.map_buildings.add(hint = "meager shanty 2x2 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(93, 80), size = 2, population = 36, stored = [(Resource.meat, 179), (Resource.fish, 216)],
            water_supply = 82, apothecary = 96, physician = 59, temple_ra = 70, temple_ptah = 95,
            house_happiness = 100)
        m.map_buildings.add(hint = "chickpeas farm by the chickpeas farm", kind = BuildingType.chickpeas_farm,
            tile = int2(90, 99), progress = 146)
        m.map_buildings.add(hint = "meager shanty 2x2 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(95, 80), size = 2, population = 36, stored = [(Resource.meat, 179)], water_supply = 83,
            apothecary = 96, physician = 58, temple_ra = 69, temple_ptah = 96, house_happiness = 100)
        m.map_buildings.add(hint = "temple ra by the temple ptah", kind = BuildingType.temple_ra,
            tile = int2(96, 95))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the apothecary", kind = BuildingType.house_sturdy_hut,
            tile = int2(97, 80), population = 7, stored = [(Resource.grain, 42), (Resource.meat, 21)],
            water_supply = 83, apothecary = 96, physician = 57, temple_ra = 68, temple_ptah = 96,
            house_happiness = 21)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the apothecary", kind = BuildingType.house_sturdy_hut,
            tile = int2(98, 80), population = 7, stored = [(Resource.grain, 42), (Resource.meat, 14)],
            water_supply = 83, apothecary = 85, physician = 57, temple_ra = 68, temple_ptah = 96,
            house_happiness = 21)
        m.map_buildings.add(hint = "meager shanty 2x2 by the apothecary", kind = BuildingType.house_meager_shanty,
            tile = int2(99, 80), size = 2, population = 36,
            stored = [(Resource.chickpeas, 17), (Resource.fish, 186)], water_supply = 84, apothecary = 86,
            physician = 57, temple_ra = 68, temple_ptah = 96, house_happiness = 100)
        m.map_buildings.add(hint = "chickpeas farm by the chickpeas farm", kind = BuildingType.chickpeas_farm,
            tile = int2(93, 99), progress = 730)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the apothecary", kind = BuildingType.house_sturdy_hut,
            tile = int2(101, 80), population = 7,
            stored = [(Resource.grain, 42), (Resource.chickpeas, 7), (Resource.fish, 42)], water_supply = 84,
            apothecary = 86, physician = 56, temple_ra = 67, temple_ptah = 36, house_happiness = 21)
        m.map_buildings.add(hint = "meager shanty 2x2 by the apothecary", kind = BuildingType.house_meager_shanty,
            tile = int2(102, 80), size = 2, population = 36,
            stored = [(Resource.chickpeas, 126), (Resource.fish, 216)], water_supply = 84, apothecary = 87,
            physician = 96, temple_ra = 67, temple_ptah = 35, house_happiness = 100)
        m.map_buildings.add(hint = "shipwright by the shrine ra", kind = BuildingType.shipwright,
            tile = int2(81, 94), orientation = 2, stored = [(Resource.timber, 200)])
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(92, 81), population = 7,
            stored = [(Resource.grain, 42), (Resource.meat, 41), (Resource.fish, 14)], water_supply = 82,
            apothecary = 95, physician = 59, temple_ra = 70, temple_ptah = 95, house_happiness = 21)
        m.map_buildings.add(hint = "water supply by the bazaar", kind = BuildingType.water_supply,
            tile = int2(101, 90))
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(90, 92))
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(88, 94))
        m.map_buildings.add(hint = "sturdy hut 2x2 by the shipwright", kind = BuildingType.house_sturdy_hut,
            tile = int2(83, 91), size = 2, population = 28,
            stored = [(Resource.grain, 144), (Resource.meat, 167), (Resource.fish, 168)], water_supply = 9,
            apothecary = 69, physician = 83, temple_ra = 92, temple_ptah = 73, house_happiness = 21)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the apothecary", kind = BuildingType.house_sturdy_hut,
            tile = int2(97, 81), population = 7, stored = [(Resource.grain, 42), (Resource.meat, 21)],
            water_supply = 83, apothecary = 96, physician = 57, temple_ra = 68, temple_ptah = 96,
            house_happiness = 21)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the apothecary", kind = BuildingType.house_sturdy_hut,
            tile = int2(98, 81), population = 7, stored = [(Resource.grain, 42), (Resource.meat, 14)],
            water_supply = 83, apothecary = 85, physician = 57, temple_ra = 68, temple_ptah = 96,
            house_happiness = 21)
        m.map_buildings.add(hint = "bazaar by the water supply", kind = BuildingType.bazaar, tile = int2(101, 92),
            stored = [(Resource.fish, 152)])
        m.map_buildings.add(hint = "bazaar by the apothecary", kind = BuildingType.bazaar, tile = int2(92, 83))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the apothecary", kind = BuildingType.house_sturdy_hut,
            tile = int2(101, 81), population = 7, stored = [(Resource.fish, 20)], water_supply = 84,
            apothecary = 87, physician = 96, temple_ra = 67, temple_ptah = 36, house_happiness = 21)
        m.map_buildings.add(hint = "crude hut 1x1 by the bazaar", kind = BuildingType.house_crude_hut,
            tile = int2(94, 83), population = 5, water_supply = 82, apothecary = 96, physician = 58, temple_ra = 69,
            temple_ptah = 95, house_happiness = 21)
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(88, 95))
        m.map_buildings.add(hint = "storage yard by the water supply", kind = BuildingType.storage_yard,
            tile = int2(104, 87), orientation = 0)
        m.map_buildings.add(hint = "apothecary by the physician", kind = BuildingType.apothecary,
            tile = int2(101, 83))
        m.map_buildings.add(hint = "physician by the apothecary", kind = BuildingType.physician,
            tile = int2(101, 84))
        m.map_buildings.add(hint = "granary by the physician", kind = BuildingType.granary, tile = int2(99, 86),
            stored = [(Resource.fish, 100)])
        m.map_buildings.add(hint = "meager shanty 2x2 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(89, 85), size = 2, population = 36, stored = [(Resource.meat, 169)], water_supply = 80,
            apothecary = 94, physician = 60, temple_ra = 71, temple_ptah = 94, house_happiness = 100)
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(90, 91))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(92, 85), population = 7, stored = [(Resource.grain, 42), (Resource.meat, 21)],
            water_supply = 80, apothecary = 94, physician = 60, temple_ra = 71, temple_ptah = 94,
            house_happiness = 21)
        m.map_buildings.add(hint = "police station by the architect post", kind = BuildingType.police_station,
            tile = int2(90, 90))
        m.map_buildings.add(hint = "fort infantry by the fort infantry", kind = BuildingType.fort_infantry,
            tile = int2(113, 74), soldiers = 16)
        m.map_buildings.add(hint = "common shanty 2x2 by the bazaar", kind = BuildingType.house_common_shanty,
            tile = int2(92, 86), size = 2, population = 44, stored = [(Resource.meat, 77), (Resource.fish, 100)],
            water_supply = 80, apothecary = 94, physician = 61, temple_ra = 72, temple_ptah = 93,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(93, 85), population = 7, stored = [(Resource.grain, 42), (Resource.meat, 21)],
            water_supply = 80, apothecary = 94, physician = 60, temple_ra = 71, temple_ptah = 94,
            house_happiness = 21)
        m.map_buildings.add(hint = "meager shanty 1x1 by the police station",
            kind = BuildingType.house_meager_shanty, tile = int2(92, 90), population = 9,
            stored = [(Resource.meat, 32), (Resource.chickpeas, 9), (Resource.fish, 54)], water_supply = 79,
            apothecary = 93, physician = 61, temple_ra = 72, temple_ptah = 92, house_happiness = 100)
        m.map_buildings.add(hint = "shrine ra by the police station", kind = BuildingType.shrine_ra,
            tile = int2(89, 90))
        m.map_buildings.add(hint = "shrine ptah by the architect post", kind = BuildingType.shrine_ptah,
            tile = int2(89, 91))
        m.map_buildings.add(hint = "common shanty 2x2 by the police station",
            kind = BuildingType.house_common_shanty, tile = int2(92, 88), size = 2, population = 44,
            stored = [(Resource.meat, 185), (Resource.chickpeas, 82), (Resource.fish, 252)], water_supply = 79,
            apothecary = 93, physician = 61, temple_ra = 72, temple_ptah = 93, house_happiness = 100)
        m.map_buildings.add(hint = "meager shanty 1x1 by the shrine ra", kind = BuildingType.house_meager_shanty,
            tile = int2(89, 89), population = 9, stored = [(Resource.fish, 24)], water_supply = 79, apothecary = 93,
            physician = 61, temple_ra = 72, temple_ptah = 93, house_happiness = 96)
        m.map_buildings.add(hint = "common shanty 1x1 by the police station",
            kind = BuildingType.house_common_shanty, tile = int2(90, 89), population = 11,
            stored = [(Resource.meat, 29), (Resource.chickpeas, 11), (Resource.fish, 44)], water_supply = 79,
            apothecary = 93, physician = 61, temple_ra = 72, temple_ptah = 93, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(95, 83), size = 2, population = 28, stored = [(Resource.grain, 168), (Resource.meat, 167)],
            water_supply = 83, apothecary = 96, physician = 58, temple_ra = 69, temple_ptah = 96,
            house_happiness = 21)
        m.map_buildings.add(hint = "shrine ra by the firehouse", kind = BuildingType.shrine_ra, tile = int2(87, 94))
        m.map_buildings.add(hint = "rough cottage 2x2 by the firehouse", kind = BuildingType.house_rough_cottage,
            tile = int2(92, 92), size = 2, population = 52,
            stored = [(Resource.meat, 181), (Resource.chickpeas, 311), (Resource.fish, 312)], water_supply = 78,
            apothecary = 94, physician = 86, temple_ra = 95, temple_ptah = 92, house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the apothecary", kind = BuildingType.house_crude_hut,
            tile = int2(97, 83), population = 5, water_supply = 83, apothecary = 96, physician = 57, temple_ra = 68,
            temple_ptah = 96, house_happiness = 21)
        m.map_buildings.add(hint = "rough cottage 2x2 by the temple ptah", kind = BuildingType.house_rough_cottage,
            tile = int2(94, 92), size = 2, population = 52,
            stored = [(Resource.meat, 181), (Resource.chickpeas, 311), (Resource.fish, 312)], water_supply = 77,
            apothecary = 93, physician = 87, temple_ra = 95, temple_ptah = 90, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(94, 84), population = 7, stored = [(Resource.grain, 42), (Resource.meat, 41)],
            water_supply = 82, apothecary = 96, physician = 58, temple_ra = 69, temple_ptah = 95,
            house_happiness = 21)
        m.map_buildings.add(hint = "fishing wharf by the chickpeas farm", kind = BuildingType.fishing_wharf,
            tile = int2(85, 101), orientation = 3, progress = 200)
        m.map_buildings.add(hint = "fort infantry by the fort infantry", kind = BuildingType.fort_infantry,
            tile = int2(113, 79), soldiers = 16)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the physician", kind = BuildingType.house_sturdy_hut,
            tile = int2(97, 84), population = 7, stored = [(Resource.meat, 14)], water_supply = 83, apothecary = 96,
            physician = 57, temple_ra = 68, temple_ptah = 96, house_happiness = 31)
        m.map_buildings.add(hint = "meager shanty 2x2 by the shrine ra", kind = BuildingType.house_meager_shanty,
            tile = int2(89, 87), size = 2, population = 36, stored = [(Resource.meat, 3)], water_supply = 80,
            apothecary = 94, physician = 61, temple_ra = 72, temple_ptah = 93, house_happiness = 100)
        m.map_buildings.add(hint = "temple ptah by the temple ra", kind = BuildingType.temple_ptah,
            tile = int2(96, 91))
        m.map_buildings.add(hint = "fort archers by the fort infantry", kind = BuildingType.fort_archers,
            tile = int2(112, 84), soldiers = 16)
        m.map_buildings.add(hint = "common shanty 1x1 by the police station",
            kind = BuildingType.house_common_shanty, tile = int2(93, 90), population = 11,
            stored = [(Resource.chickpeas, 3), (Resource.fish, 66)], water_supply = 79, apothecary = 93,
            physician = 61, temple_ra = 72, temple_ptah = 92, house_happiness = 100)
        m.map_buildings.add(hint = "meager shanty 1x1 by the architect post",
            kind = BuildingType.house_meager_shanty, tile = int2(92, 91), population = 9,
            stored = [(Resource.chickpeas, 16), (Resource.fish, 54)], water_supply = 79, apothecary = 93,
            physician = 62, temple_ra = 73, temple_ptah = 92, house_happiness = 100)
        m.map_buildings.add(hint = "meager shanty 2x2 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(89, 83), size = 2, population = 36, stored = [(Resource.meat, 36), (Resource.fish, 2)],
            water_supply = 81, apothecary = 95, physician = 60, temple_ra = 71, temple_ptah = 94,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(89, 82), population = 7, water_supply = 81, apothecary = 95, physician = 59, temple_ra = 70,
            temple_ptah = 94, house_happiness = 81)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(90, 82), population = 7, stored = [(Resource.meat, 40), (Resource.fish, 14)],
            water_supply = 81, apothecary = 95, physician = 59, temple_ra = 70, temple_ptah = 94,
            house_happiness = 23)
        m.map_buildings.add(hint = "meager shanty 1x1 by the architect post",
            kind = BuildingType.house_meager_shanty, tile = int2(93, 91), population = 9,
            stored = [(Resource.chickpeas, 16), (Resource.fish, 54)], water_supply = 79, apothecary = 93,
            physician = 62, temple_ra = 73, temple_ptah = 92, house_happiness = 98)
        m.map_buildings.add(hint = "apothecary by the architect post", kind = BuildingType.apothecary,
            tile = int2(87, 95))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 0, pos = int2(853, 275), route = 5,
            cost_to_open = 700, by_sea = true)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(551, 497),
            route = 3, cost_to_open = 90, sells = [(Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.luxury_goods, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(877, 121), route = 6,
            cost_to_open = 780, by_sea = true,
            sells = [(Resource.linen, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 2500),
                (Resource.copper, 2500)],
            buys = [(Resource.grain, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Alexandria", kind = EmpireCity.pharaoh, idx = 20, pos = int2(389, 375), route = 1,
            cost_to_open = 90, by_sea = true)
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 24, pos = int2(568, 581), route = 4,
            cost_to_open = 185, sells = [(Resource.grain, 2500)],
            buys = [(Resource.timber, 2500), (Resource.reeds, 2500)])
        m.cities.add(name = "Migdol", kind = EmpireCity.egyptian_trading, idx = 27, pos = int2(617, 412), route = 2,
            cost_to_open = 190,
            sells = [(Resource.grain, 2500), (Resource.meat, 2500), (Resource.weapons, 1500),
                (Resource.timber, 2500)], buys = [(Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Maritis", kind = EmpireCity.ours, idx = 28, pos = int2(442, 423),
            produces = [Resource.chickpeas, Resource.fish, Resource.reeds])

        m.routes.add(route = 1, by_sea = true, points = [(407, 426), (442, 438)])
        m.routes.add(route = 2, points = [
            (621, 442), (600, 461), (587, 482), (581, 498), (575, 513), (556, 512), (521, 494), (498, 465),
            (477, 449)
        ])
        m.routes.add(route = 3, points = [(550, 519), (517, 500), (494, 481), (474, 453)])
        m.routes.add(route = 4, points = [
            (581, 581), (575, 557), (557, 533), (530, 512), (500, 493), (473, 470), (464, 454)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (851, 292), (811, 308), (784, 331), (745, 341), (695, 353), (668, 352), (613, 337), (555, 336),
            (525, 339), (471, 352), (439, 372), (419, 398), (425, 421), (444, 436)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (875, 143), (860, 161), (848, 232), (835, 287), (812, 304), (778, 324), (722, 337), (669, 340),
            (607, 330), (526, 335), (476, 346), (436, 365), (414, 393), (414, 405), (420, 421), (442, 434)
        ])

        m.ornaments.add(pos = int2(519, 492), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(503, 495), image_id = 13855)
        m.ornaments.add(pos = int2(569, 576), image_id = 13856, expanded_image_id = 1)
        m.ornaments.add(pos = int2(551, 551), image_id = 13858, expanded_image_id = 3)
        m.ornaments.add(pos = int2(518, 496), image_id = 13864, expanded_image_id = 9)

        m.add_region_labels()
        m.move_label("#greece", int2(-10, 66))
        m.move_label("#lower_egypt", int2(506, 461))
        m.remove_label("#canaan")
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_maritis"
        t.image_packs.set([Pack.enemy_roman, Pack.enemy_egyptian])
        t.start_year = -50
        t.monuments.set([GoalMonument.none, GoalMonument.none, GoalMonument.none])
        t.alt_predator_type = true
        t.empire_map = 0
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.roman

        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.already_fired,
            year = 0, month = Month.february, resource = Resource.weapons, amount = 32, months = 12, point = 1,
            city = 6, sender = EventSender.pharaoh)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.already_fired,
            year = 1, month = Month.march, resource = Resource.meat, amount = 30, months = 12, point = 2, city = 8)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.already_fired,
            year = 0, month = Month.april, resource = Resource.grain, amount = 30, months = 12, point = 2, city = 7)
        t.scenario_events.add()
        t.scenario_events.add()
        t.scenario_events.add(event = EventType.request, year = 3, month = Month.may, resource = Resource.reeds,
            amount = 11, months = 8, point = 4, city = 8, ok = 6, refused = 7, late = 8)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.pottery, amount = 11, months = 12, point = 4,
            city = 6)
        t.scenario_events.add(event = EventType.reputation_decrease, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 7, months = 12, point = 1,
            city = 4)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 3, month = Month.january, resource = Resource.pottery, amount = 5, months = 12, point = 4,
            city = 5)
        t.scenario_events.add(tag = 1009, event = EventType.request, year = 4, month = Month.may,
            resource = Resource.troops, amount = 16, months = 9, point = 1,
            subtype = EventSubtype.city_asks_for_troops, city = 4, sender = EventSender.pharaoh, ok = 10,
            refused = 11, refused_reason = EventReason.direct_result, late = 12, defeat = 13)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 1,
            city = 5)
        t.scenario_events.add(event = EventType.message, trigger = EventTriggerType.only_via_event, year = 3,
            month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 1,
            subtype = EventSubtype.msg_distant_battle_lost, city = 7, ok = 13,
            ok_reason = EventReason.direct_result)
        t.scenario_events.add(event = EventType.reputation_increase, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.grain, amount = 4, months = 12, point = 1,
            city = 6)
        t.scenario_events.add()
        t.scenario_events.add(tag = 1014, event = EventType.city_status_change,
            trigger = EventTriggerType.only_via_event, year = 4, month = Month.january, resource = Resource.grain,
            amount = 8, months = 12, point = 2, subtype = EventSubtype.lost_trade_route, city = 4, ok = 15,
            ok_reason = EventReason.no_cause)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 3,
            subtype = EventSubtype.lost_trade_route, city = 4, ok = 16, ok_reason = EventReason.no_cause)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 4,
            subtype = EventSubtype.lost_trade_route, city = 8)
        t.scenario_events.add(tag = 1017, event = EventType.gift_from_pharaoh,
            trigger = EventTriggerType.only_via_event, year = 2, month = Month.january, resource = Resource.weapons,
            amount = 10, months = 12, point = 2, city = 4)
        t.scenario_events.add(event = EventType.request, year = 5, month = Month.june, resource = Resource.papyrus,
            amount = 6, months = 8, point = 1, city = 5, sender = EventSender.pharaoh, ok = 20, refused = 7,
            late = 12)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.already_fired,
            year = 1, month = Month.may, resource = Resource.timber, amount = 2, months = 12, point = 1, city = 8)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.pottery, amount = 7, months = 12, point = 1,
            city = 7)
        t.scenario_events.add(event = EventType.request, year = 6, month = Month.february, resource = Resource.fish,
            amount = 8, months = 9, point = 6, city = 8, ok = 22, refused = 23, late = 24)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.luxury_goods, amount = 5, months = 12, point = 6,
            city = 5)
        t.scenario_events.add(event = EventType.city_status_change, trigger = EventTriggerType.only_via_event,
            year = 1, month = Month.january, resource = Resource.grain, amount = 8, months = 12, point = 6,
            subtype = EventSubtype.lost_trade_route, city = 7)
        t.scenario_events.add(event = EventType.gift_from_pharaoh, trigger = EventTriggerType.only_via_event,
            year = 2, month = Month.january, resource = Resource.luxury_goods, amount = 3, months = 12, point = 6,
            city = 5)

        t.raids.add(key = "i3", id = 3, year = 2, month = Month.august, invader = EventInvader.egypt, size = 30,
            months = 6, point_range = int2(1, 5), target = EventAttack.troops, next = "i4", next_delay = 1,
            ok_reason = EventReason.no_cause)
        t.raids.add(key = "i4", id = 4, invader = EventInvader.egypt, size = 25, months = 6,
            point_range = int2(1, 5), target = EventAttack.troops, fires = 1017, ok_reason = EventReason.no_cause)
        t.raids.add(key = "i13", id = 13, invader = EventInvader.egypt, size = 26, months = 6,
            point_range = int2(1, 5), fires = 1014, ok_reason = EventReason.direct_result)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 1009 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i13", 2)
        }
    }
}
