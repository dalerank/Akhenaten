module m_042_qadesh

require mission_base

let KINGDOM_UP = 1
let KINGDOM_DOWN = 2

// Mission 42 — Qadesh, "The Battle of Qadesh". Rank 10 (Pharaoh).
//
// - The map has no invasion points, so raids come in by the map exit.
// - A raid attacks "months" after its date, with warnings in between.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 8000 + kr_seq kingdom changes after
//   a request; i and the raid ids are event indices of the original scenario.
// - Nothing starts 1013, 1016 and 1030. In the original 1011 goes on to 1016, 1012 to 1013 and 1013 to 1030; here these
//   links have never worked.
[mission(id = 42)]
struct Qadesh : MissionBase {
    kr_seq : int = 0

    function config(var m : mission_config_t) {
        m.title = "Qadesh"
        m.map_file = "data/maps/m_042_qadesh.map"
        m.briefing_speech = "Voice/Mission/C42_mission.mp3"
        m.victory_speech = "Voice/Mission/C42_victory.mp3"
        m.next_mission = 43

        m.player_rank = 10
        m.initial_funds.set(16750, 8375, 8375, 8375, 6281)
        m.rescue_loans.set(3000, 2000, 1500, 1000, 800)
        m.debt_interest.set(4, 6, 8, 10, 12)
        m.carry_infantry = true
        m.carry_charioteers = true

        m.goals.population = 1800
        m.goals.culture.goal = 15
        m.goals.prosperity = 20
        m.goals.kingdom = 50
        m.goals.housing_count = 0
        m.goals.housing_level = 14
        m.goals.time_limit = 7
        m.goals.milestone25_year = 2
        m.goals.milestone50_year = 4
        m.goals.milestone75_year = 6
        m.start_ratings.culture = 5

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician,
            BuildingType.dentist, BuildingType.mortuary, BuildingType.well, BuildingType.water_lift,
            BuildingType.irrigation_ditch, BuildingType.village_palace, BuildingType.town_palace,
            BuildingType.city_palace, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.chariots_workshop, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm,
            BuildingType.figs_farm, BuildingType.chickpeas_farm, BuildingType.lettuce_farm,
            BuildingType.pomegranates_farm, BuildingType.clay_pit, BuildingType.reed_gatherer,
            BuildingType.gemstone_mine, BuildingType.copper_mine, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library
        ])

        m.entry_point = int2(109, 100)
        m.exit_point = int2(119, 90)
        m.predators.add(tile = int2(88, 92))

        m.map_buildings.add(hint = "gate in the lower left wall", kind = BuildingType.decorative_gatehouse,
            tile = int2(92, 68), orientation = 1)
        m.map_buildings.add(hint = "gate in the upper left wall", kind = BuildingType.decorative_gatehouse,
            tile = int2(76, 48), orientation = 0)
        m.map_buildings.add(hint = "military academy by the recruiter", kind = BuildingType.military_academy,
            tile = int2(80, 43))
        m.map_buildings.add(hint = "recruiter by the storage yard", kind = BuildingType.recruiter,
            tile = int2(84, 44))
        m.map_buildings.add(hint = "storage yard by the recruiter", kind = BuildingType.storage_yard,
            tile = int2(87, 44), orientation = 0, stored = [(Resource.chariots, 1800)])
        m.map_buildings.add(hint = "common shanty 2x2 by the water supply", kind = BuildingType.house_common_shanty,
            tile = int2(80, 51), size = 2, population = 43, stored = [(Resource.pomegranates, 229)],
            water_supply = 90, temple_osiris = 78, temple_ra = 96, house_happiness = 86)
        m.map_buildings.add(hint = "granary by the storage yard", kind = BuildingType.granary, tile = int2(90, 64))
        m.map_buildings.add(hint = "rough cottage 2x2 by the water supply", kind = BuildingType.house_rough_cottage,
            tile = int2(83, 51), size = 2, population = 43, stored = [(Resource.pomegranates, 229)],
            water_supply = 90, temple_osiris = 78, temple_ra = 96, house_happiness = 86)
        m.map_buildings.add(hint = "storage yard by the granary", kind = BuildingType.storage_yard,
            tile = int2(87, 64), orientation = 0)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(80, 55), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 80,
            temple_osiris = 79, temple_ra = 95, house_happiness = 70)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(81, 55), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 80,
            temple_osiris = 79, temple_ra = 95, house_happiness = 70)
        m.map_buildings.add(hint = "common shanty 2x2 by the water supply", kind = BuildingType.house_common_shanty,
            tile = int2(83, 55), size = 2, population = 43, stored = [(Resource.pomegranates, 229)],
            water_supply = 80, temple_osiris = 79, temple_ra = 95, house_happiness = 86)
        m.map_buildings.add(hint = "meager shanty 1x1 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(80, 56), population = 9, stored = [(Resource.pomegranates, 51)], water_supply = 80,
            temple_osiris = 79, temple_ra = 95, house_happiness = 85)
        m.map_buildings.add(hint = "meager shanty 1x1 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(81, 56), population = 9, stored = [(Resource.pomegranates, 51)], water_supply = 80,
            temple_osiris = 79, temple_ra = 95, house_happiness = 85)
        m.map_buildings.add(hint = "rough cottage 2x2 by the bazaar", kind = BuildingType.house_rough_cottage,
            tile = int2(80, 59), size = 2, population = 42, stored = [(Resource.pomegranates, 229)],
            water_supply = 79, temple_osiris = 81, temple_ra = 94, house_happiness = 86)
        m.map_buildings.add(hint = "common shanty 1x1 by the temple ra", kind = BuildingType.house_common_shanty,
            tile = int2(83, 59), population = 11, stored = [(Resource.pomegranates, 63)], water_supply = 79,
            temple_osiris = 80, temple_ra = 94, house_happiness = 86)
        m.map_buildings.add(hint = "common shanty 1x1 by the temple ra", kind = BuildingType.house_common_shanty,
            tile = int2(84, 59), population = 11, stored = [(Resource.pomegranates, 63)], water_supply = 79,
            temple_osiris = 80, temple_ra = 94, house_happiness = 86)
        m.map_buildings.add(hint = "pomegranates farm by the pomegranates farm",
            kind = BuildingType.pomegranates_farm, tile = int2(50, 33), progress = 198)
        m.map_buildings.add(hint = "pomegranates farm by the pomegranates farm",
            kind = BuildingType.pomegranates_farm, tile = int2(50, 30), progress = 330)
        m.map_buildings.add(hint = "common shanty 1x1 by the temple ra", kind = BuildingType.house_common_shanty,
            tile = int2(83, 60), population = 11, stored = [(Resource.pomegranates, 63)], water_supply = 79,
            temple_osiris = 81, temple_ra = 93, house_happiness = 86)
        m.map_buildings.add(hint = "common shanty 1x1 by the temple ra", kind = BuildingType.house_common_shanty,
            tile = int2(84, 60), population = 11, stored = [(Resource.pomegranates, 63)], water_supply = 79,
            temple_osiris = 81, temple_ra = 93, house_happiness = 86)
        m.map_buildings.add(hint = "meager shanty 2x2 by the shrine ra", kind = BuildingType.house_meager_shanty,
            tile = int2(94, 51), size = 2, population = 36, stored = [(Resource.pomegranates, 143)],
            water_supply = 96, temple_osiris = 71, temple_ra = 77, house_happiness = 86)
        m.map_buildings.add(hint = "pomegranates farm by the pomegranates farm",
            kind = BuildingType.pomegranates_farm, tile = int2(50, 27), progress = 330)
        m.map_buildings.add(hint = "meager shanty 2x2 by the shrine ra", kind = BuildingType.house_meager_shanty,
            tile = int2(97, 51), size = 2, population = 36, stored = [(Resource.pomegranates, 177)],
            water_supply = 96, temple_osiris = 71, temple_ra = 77, house_happiness = 86)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 37), population = 7, water_supply = 90, house_happiness = 80)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 37), population = 7, water_supply = 90, house_happiness = 70)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 38), population = 7, water_supply = 90, house_happiness = 70)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 38), population = 7, water_supply = 90, house_happiness = 70)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 40), population = 7, water_supply = 90, house_happiness = 70)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(94, 55), population = 7, stored = [(Resource.pomegranates, 29)], water_supply = 54,
            temple_osiris = 70, temple_ra = 76, house_happiness = 73)
        m.map_buildings.add(hint = "crude hut 1x1 by the temple osiris", kind = BuildingType.house_crude_hut,
            tile = int2(95, 55), population = 5, stored = [(Resource.pomegranates, 28)], water_supply = 54,
            temple_osiris = 70, temple_ra = 76, house_happiness = 70)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(97, 55), population = 7, stored = [(Resource.pomegranates, 29)], water_supply = 54,
            temple_osiris = 70, temple_ra = 76, house_happiness = 70)
        m.map_buildings.add(hint = "meager shanty 1x1 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(98, 55), population = 9, stored = [(Resource.pomegranates, 37)], water_supply = 54,
            temple_osiris = 70, temple_ra = 76, house_happiness = 81)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(94, 56), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 54,
            temple_osiris = 70, temple_ra = 76, house_happiness = 73)
        m.map_buildings.add(hint = "crude hut 1x1 by the temple osiris", kind = BuildingType.house_crude_hut,
            tile = int2(95, 56), population = 5, stored = [(Resource.pomegranates, 34)], water_supply = 54,
            temple_osiris = 70, temple_ra = 76, house_happiness = 73)
        m.map_buildings.add(hint = "meager shanty 2x2 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(97, 56), size = 2, population = 24, stored = [(Resource.pomegranates, 74)],
            water_supply = 54, temple_osiris = 70, temple_ra = 76, house_happiness = 85)
        m.map_buildings.add(hint = "fort charioteers by the fort charioteers", kind = BuildingType.fort_charioteers,
            tile = int2(39, 34))
        m.map_buildings.add(hint = "meager shanty 1x1 by the temple osiris",
            kind = BuildingType.house_meager_shanty, tile = int2(94, 59), population = 9,
            stored = [(Resource.pomegranates, 49)], water_supply = 53, temple_osiris = 69, temple_ra = 75,
            house_happiness = 86)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(95, 59), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 53,
            temple_osiris = 69, temple_ra = 75, house_happiness = 73)
        m.map_buildings.add(hint = "common shanty 2x2 by the bazaar", kind = BuildingType.house_common_shanty,
            tile = int2(97, 59), size = 2, population = 44, stored = [(Resource.pomegranates, 194)],
            water_supply = 53, temple_osiris = 69, temple_ra = 75, house_happiness = 86)
        m.map_buildings.add(hint = "water supply by the firehouse", kind = BuildingType.water_supply,
            tile = int2(58, 37))
        m.map_buildings.add(hint = "meager shanty 1x1 by the temple osiris",
            kind = BuildingType.house_meager_shanty, tile = int2(94, 60), population = 9,
            stored = [(Resource.pomegranates, 48)], water_supply = 53, temple_osiris = 69, temple_ra = 75,
            house_happiness = 86)
        m.map_buildings.add(hint = "meager shanty 1x1 by the temple osiris",
            kind = BuildingType.house_meager_shanty, tile = int2(95, 60), population = 9,
            stored = [(Resource.pomegranates, 48)], water_supply = 53, temple_osiris = 69, temple_ra = 75,
            house_happiness = 86)
        m.map_buildings.add(hint = "firehouse by the water supply", kind = BuildingType.firehouse,
            tile = int2(57, 38))
        m.map_buildings.add(hint = "fort charioteers by the fort charioteers", kind = BuildingType.fort_charioteers,
            tile = int2(35, 39), soldiers = 11)
        m.map_buildings.add(hint = "water supply by the firehouse", kind = BuildingType.water_supply,
            tile = int2(83, 49))
        m.map_buildings.add(hint = "firehouse by the water supply", kind = BuildingType.firehouse,
            tile = int2(83, 48))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(84, 48))
        m.map_buildings.add(hint = "police station by the architect post", kind = BuildingType.police_station,
            tile = int2(85, 48))
        m.map_buildings.add(hint = "shrine ra by the police station", kind = BuildingType.shrine_ra,
            tile = int2(85, 49))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 40), population = 7, water_supply = 90, house_happiness = 70)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 41), population = 7, water_supply = 90, house_happiness = 80)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 41), population = 7, water_supply = 90, house_happiness = 70)
        m.map_buildings.add(hint = "bazaar by the storage yard", kind = BuildingType.bazaar, tile = int2(81, 64),
            stored = [(Resource.pomegranates, 123)])
        m.map_buildings.add(hint = "bazaar by the granary", kind = BuildingType.bazaar, tile = int2(96, 64))
        m.map_buildings.add(hint = "temple ra by the storage yard", kind = BuildingType.temple_ra,
            tile = int2(85, 60))
        m.map_buildings.add(hint = "temple osiris by the granary", kind = BuildingType.temple_osiris,
            tile = int2(91, 60))
        m.map_buildings.add(hint = "meager shanty 2x2 by the water supply", kind = BuildingType.house_meager_shanty,
            tile = int2(80, 53), size = 2, population = 20, stored = [(Resource.pomegranates, 103)],
            water_supply = 81, temple_osiris = 79, temple_ra = 95, house_happiness = 77)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(94, 57), population = 7, stored = [(Resource.pomegranates, 25)], water_supply = 54,
            temple_osiris = 70, temple_ra = 75, house_happiness = 66)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(83, 53), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 81,
            temple_osiris = 78, temple_ra = 95, house_happiness = 66)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(84, 53), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 81,
            temple_osiris = 78, temple_ra = 95, house_happiness = 66)
        m.map_buildings.add(hint = "crude hut 1x1 by the temple osiris", kind = BuildingType.house_crude_hut,
            tile = int2(95, 57), population = 5, water_supply = 54, temple_osiris = 70, temple_ra = 75,
            house_happiness = 66)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(83, 54), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 81,
            temple_osiris = 79, temple_ra = 95, house_happiness = 66)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(84, 54), population = 7, stored = [(Resource.pomegranates, 41)], water_supply = 81,
            temple_osiris = 79, temple_ra = 95, house_happiness = 66)
        m.map_buildings.add(hint = "meager shanty 1x1 by the temple osiris",
            kind = BuildingType.house_meager_shanty, tile = int2(94, 58), population = 9,
            stored = [(Resource.pomegranates, 22)], water_supply = 53, temple_osiris = 69, temple_ra = 75,
            house_happiness = 71)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple osiris", kind = BuildingType.house_sturdy_hut,
            tile = int2(95, 58), population = 7, stored = [(Resource.pomegranates, 10)], water_supply = 53,
            temple_osiris = 69, temple_ra = 75, house_happiness = 66)
        m.map_buildings.add(hint = "meager shanty 1x1 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(97, 58), population = 9, stored = [(Resource.pomegranates, 17)], water_supply = 53,
            temple_osiris = 69, temple_ra = 75, house_happiness = 71)
        m.map_buildings.add(hint = "meager shanty 1x1 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(98, 58), population = 9, stored = [(Resource.pomegranates, 17)], water_supply = 53,
            temple_osiris = 69, temple_ra = 75, house_happiness = 71)
        m.map_buildings.add(hint = "meager shanty 2x2 by the temple osiris",
            kind = BuildingType.house_meager_shanty, tile = int2(94, 53), size = 2, population = 17,
            stored = [(Resource.pomegranates, 36)], water_supply = 96, temple_osiris = 71, temple_ra = 77,
            house_happiness = 75)
        m.map_buildings.add(hint = "meager shanty 2x2 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(97, 53), size = 2, population = 17, stored = [(Resource.pomegranates, 36)],
            water_supply = 96, temple_osiris = 71, temple_ra = 77, house_happiness = 75)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Qadesh", kind = EmpireCity.ours, idx = 4, pos = int2(952, 2),
            produces = [Resource.pomegranates, Resource.gems],
            buys = [(Resource.linen, NO_LIMIT), (Resource.papyrus, NO_LIMIT)])
        m.cities.add(name = "Sumur", kind = EmpireCity.egyptian_trading, idx = 29, pos = int2(874, 39), route = 1,
            cost_to_open = 70,
            sells = [(Resource.fish, 2500), (Resource.weapons, 2500), (Resource.timber, 4000),
                (Resource.copper, 1500)], buys = [(Resource.chickpeas, 2500), (Resource.pomegranates, 4000)])
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign_trading, idx = 24, pos = int2(901, 253), route = 2,
            cost_to_open = 250, sells = [(Resource.pottery, 2500)],
            buys = [(Resource.pomegranates, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Timna", kind = EmpireCity.foreign_trading, idx = 26, pos = int2(898, 469), route = 3,
            cost_to_open = 500, sells = [(Resource.copper, 2500)],
            buys = [(Resource.chickpeas, 2500), (Resource.luxury_goods, 1500), (Resource.timber, 2500)])
        m.cities.add(name = "Migdol", kind = EmpireCity.egyptian_trading, idx = 28, pos = int2(666, 372), route = 4,
            cost_to_open = 490,
            sells = [(Resource.lettuce, 2500), (Resource.chickpeas, 2500), (Resource.pottery, 2500),
                (Resource.chariots, 2500)], buys = [(Resource.weapons, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(575, 494),
            route = 5, cost_to_open = 630, sells = [(Resource.chickpeas, 2500), (Resource.beer, 2500)],
            buys = [(Resource.weapons, 2500), (Resource.luxury_goods, 1500), (Resource.timber, 2500)])
        m.cities.add(name = "Waset", kind = EmpireCity.pharaoh, idx = 6, pos = int2(818, 925), route = 6,
            cost_to_open = 1080)
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign, idx = 0, pos = int2(424, 653))
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 1, pos = int2(328, 1065))
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 5, pos = int2(868, 158))
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign, idx = 25, pos = int2(692, 56))

        m.routes.add(route = 1, points = [(897, 44), (912, 35), (929, 39), (939, 34), (954, 39)])
        m.routes.add(route = 2, points = [
            (936, 264), (942, 254), (929, 221), (925, 199), (936, 171), (936, 152), (936, 114), (952, 85), (959, 70),
            (969, 57)
        ])
        m.routes.add(route = 3, points = [
            (911, 468), (899, 398), (863, 359), (840, 324), (861, 308), (874, 255), (901, 189), (901, 130),
            (915, 87), (939, 67), (951, 52)
        ])
        m.routes.add(route = 4, points = [
            (701, 394), (743, 374), (803, 358), (842, 330), (860, 289), (882, 211), (908, 186), (931, 151),
            (938, 113), (973, 56)
        ])
        m.routes.add(route = 5, points = [
            (601, 514), (666, 438), (703, 400), (806, 363), (866, 311), (901, 198), (912, 121), (957, 56)
        ])
        m.routes.add(route = 6, points = [
            (837, 944), (824, 887), (799, 813), (767, 730), (768, 650), (723, 604), (683, 552), (684, 507),
            (705, 485), (762, 453), (793, 389), (872, 316), (914, 220), (935, 212), (947, 154), (953, 103),
            (976, 56)
        ])

        m.ornaments.add(pos = int2(906, 49), image_id = 13863, expanded_image_id = 8)

        m.add_region_labels()
        m.move_label("#palestine", int2(865, 144))
        m.move_label("#lebanon", int2(908, 93))
        m.move_label("#canaan", int2(854, 294))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_qadesh"
        t.image_packs.set([Pack.enemy_hittite])
        t.start_year = -1277
        t.monuments.set([GoalMonument.none, GoalMonument.none, GoalMonument.none])
        t.empire_map = 23
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hittite

        t.empty_event_list = true

        t.chained.add(tag = KINGDOM_UP, event = EventType.reputation_increase, amount = 3)
        t.chained.add(tag = KINGDOM_DOWN, event = EventType.reputation_decrease, amount = 3)
        t.chained_group("chain_leaves_wired")
        t.chained.add(tag = 1002, event = EventType.gift_from_pharaoh, resource = Resource.chickpeas, amount = 7,
            months = 12)
        t.chained.add(tag = 1004, event = EventType.gift_from_pharaoh, resource = Resource.fish, amount = 4,
            months = 12)
        t.chained.add(tag = 1006, event = EventType.city_status_change, amount = 9, months = 12,
            subtype = EventSubtype.new_trade_route, city = "Waset")
        t.chained.add(tag = 1007, event = EventType.gift_from_pharaoh, resource = Resource.pottery, amount = 5,
            months = 12)
        t.chained.add(tag = 1011, event = EventType.message, amount = 8, months = 12,
            subtype = EventSubtype.msg_battle_won, city = "Jericho")
        t.chained.add(tag = 1016, event = EventType.reputation_increase, amount = 3, months = 12)
        t.chained.add(tag = 1012, event = EventType.message, amount = 8, months = 12,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Enkomi")
        t.chained.add(tag = 1013, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.lost_trade_route, city = "Enkomi")
        t.chained.add(tag = 1030, event = EventType.reputation_decrease, amount = 3, months = 12)
        t.chained.add(tag = 1015, event = EventType.gift_from_pharaoh, resource = Resource.lettuce, amount = 10,
            months = 12)
        t.chained.add(tag = 1018, event = EventType.demand_increase, resource = Resource.luxury_goods, amount = 8,
            months = 12, city = "Waset")

        t.calendar.add(tag = 2000, event = EventType.request, year = 1, month = Month.july, or_later = true,
            resource = Resource.luxury_goods, amount = 5, months = 8, city = "Waset", sender = EventSender.city,
            ok = 1002, late = 1004, done = "event0_luxury_done")
        t.calendar.add(tag = 2005, event = EventType.request, year = 4, month = Month.september, or_later = true,
            resource = Resource.luxury_goods, amount = 7, months = 10, city = "Waset", sender = EventSender.city,
            ok = 1006, late = 1007, done = "event5_luxury_done")
        t.calendar.add(tag = 2010, event = EventType.request, year = 5, month = Month.june, or_later = true,
            resource = Resource.troops, amount = 27, months = 4, subtype = EventSubtype.distant_battle,
            city = "Jericho", sender = EventSender.city, ok = 1011, refused = 1012, late = 1011, defeat = 1012,
            done = "event10_troops_done")
        t.calendar.add(tag = 2014, event = EventType.request, year = 5, month = Month.july, or_later = true,
            resource = Resource.beer, amount = 6, months = 7, subtype = EventSubtype.festival, city = "Qadesh",
            sender = EventSender.city, ok = 1015, late = 1015, done = "event14_beer_done")
        t.calendar.add(tag = 2017, event = EventType.request, year = 4, month = Month.november, or_later = true,
            resource = Resource.gems, amount = 11, months = 8, city = "Enkomi", sender = EventSender.city,
            ok = 1018, done = "event17_gems_done")
        t.calendar.add(tag = 2020, event = EventType.land_trade_problem, year = 6, month = Month.april,
            or_later = true, amount = 8, city = "Enkomi", done = "event20_trade_done")
        t.calendar.add(tag = 2021, event = EventType.request, year = 5, month = Month.march, or_later = true,
            resource = Resource.pomegranates, amount = 8, months = 6, subtype = EventSubtype.famine, city = "Waset",
            sender = EventSender.city, done = "event21_pomegranates_done")

        t.raids.add(key = "i1", id = 1, year = 1, month = Month.may, size = 50, months = 12,
            point_range = int2(1, 3), target = EventAttack.troops, next = "i19", next_delay = 0,
            ok_reason = EventReason.no_cause)
        t.raids.add(key = "i19", id = 19, size = 30, point_range = int2(4, 5), target = EventAttack.troops,
            next = "i22", next_delay = 2, ok_reason = EventReason.no_cause)
        t.raids.add(key = "i22", id = 22, size = 35, point_range = int2(1, 5))
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        let asks_goods = tag == 2000 || tag == 2005 || tag == 2014 || tag == 2017 || tag == 2021
        if (asks_goods && outcome == RequestOutcome.refused) {
            self.change_kingdom(KINGDOM_DOWN)
        } elif (tag == 2021 && outcome == RequestOutcome.ok) {
            self.change_kingdom(KINGDOM_UP)
        }
    }

    function change_kingdom(change : int) {
        kr_seq++
        for (i in 0..plan.first_grouped()) {
            if (plan.chained[i].tag == change) {
                self.run_event(plan.chained[i], 8000 + kr_seq)
            }
        }
    }
}
