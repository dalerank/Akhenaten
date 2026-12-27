module m_034_byblos

require mission_base

// Mission 34 — Byblos, "Expansion and Conquest". Rank 10 (Pharaoh).
//
// - Men-nefer has no route in the original; it gets the unused sea route 8 so that its event opens one.
// - Points 1 to 8 are land points (empty ones wrap round), 9 and up sea points.
// - The original sends raids 4, 12 and 27 when a henna request is lost; only troops requests can be lost here, so they
//   are missing (temporary).
// - The request loops of the original (1/4, 6/8, 27/45/44, 53/54) are cut after one retry.
// - Several chained events go on to another one in the original, here they stop: those links were set before their
//   target existed and never worked, so they are left out.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 3000 + i + year repeated events,
//   7000 + i Pharaoh's army; i and the raid ids are event indices of the original scenario.
[mission(id = 34)]
struct Byblos : MissionBase {
    event11_timber_last_abs : int = -1
    event30_price_last_abs : int = -1
    event31_price_last_abs : int = -1
    event32_price_last_abs : int = -1
    kr39_once_done : bool = false

    function config(var m : mission_config_t) {
        m.title = "Byblos"
        m.map_file = "data/maps/m_034_byblos.map"
        m.briefing_speech = "Voice/Mission/234_mission.mp3"
        m.victory_speech = "Voice/Mission/234_victory.mp3"
        m.next_mission = 36

        m.player_rank = 10
        m.initial_funds.set(45154, 22577, 22577, 22577, 16932)
        m.rescue_loans.set(10000, 6700, 5000, 3300, 2700)
        m.debt_interest.set(10, 15, 20, 25, 30)
        m.reset_personal_savings = true

        m.goals.population = 6000
        m.goals.culture = 60
        m.goals.prosperity = 40
        m.goals.monuments = 14
        m.goals.kingdom = 75
        m.goals.housing_level = 10
        m.start_ratings.culture = 5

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
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.fishing_wharf, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm,
            BuildingType.henna_farm, BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.copper_mine, BuildingType.gemstone_mine,
            BuildingType.large_obelisk, BuildingType.small_obelisk, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.temple_seth, BuildingType.shrine_seth, BuildingType.temple_bast,
            BuildingType.shrine_bast, BuildingType.temple_complex_ptah, BuildingType.temple_complex_seth,
            BuildingType.temple_complex_bast, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school, BuildingType.library,
            BuildingType.zoo
        ])

        m.entry_point = int2(139, 114)
        m.exit_point = int2(26, 59)
        m.river_entry_point = int2(10, 77)
        m.river_exit_point = int2(86, 166)
        m.disembark_points.set([(59, 129), (76, 149), (81, 155)])
        m.fishing_points.set([
            (65, 143), (19, 96), (32, 100), (35, 111), (49, 116), (50, 128), (68, 138), (59, 136)
        ])
        m.invasion_points_land.set([(33, 76), (50, 51), (70, 34), (103, 9), (124, 7)])
        m.invasion_points_sea.set([(54, 158), (37, 133), (17, 116), (19, 91), (40, 80)])
        m.predators.add(tile = int2(79, 11))

        self.add_town(m)
    }

    function add_town(var m : mission_config_t) {
        m.map_buildings.add(hint = "gate in the lower left wall", kind = BuildingType.decorative_gatehouse,
            tile = int2(81, 126), orientation = 1)
        m.map_buildings.add(hint = "lower right wall, lower gate", kind = BuildingType.decorative_gatehouse,
            tile = int2(102, 111), orientation = 0)
        m.map_buildings.add(hint = "lower right wall, upper gate", kind = BuildingType.decorative_gatehouse,
            tile = int2(102, 76), orientation = 0)
        m.map_buildings.add(hint = "upper left wall, upper gate", kind = BuildingType.decorative_gatehouse,
            tile = int2(63, 76), orientation = 0)
        m.map_buildings.add(hint = "upper left wall, lower gate", kind = BuildingType.decorative_gatehouse,
            tile = int2(63, 111), orientation = 0)
        m.map_buildings.add(hint = "city palace by the firehouse", kind = BuildingType.city_palace,
            tile = int2(81, 119))
        m.map_buildings.add(hint = "water supply by the firehouse", kind = BuildingType.water_supply,
            tile = int2(80, 117))
        m.map_buildings.add(hint = "firehouse by the city palace", kind = BuildingType.firehouse,
            tile = int2(80, 119))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(80, 120))
        m.map_buildings.add(hint = "police station by the architect post", kind = BuildingType.police_station,
            tile = int2(80, 121))
        m.map_buildings.add(hint = "apothecary by the police station", kind = BuildingType.apothecary,
            tile = int2(80, 122))
        m.map_buildings.add(hint = "sturdy hut 2x2 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(80, 115), size = 2, population = 28, water_supply = 90, apothecary = 79, temple_bast = 92,
            house_happiness = 100)
        m.map_buildings.add(hint = "storage yard by the physician", kind = BuildingType.storage_yard,
            tile = int2(84, 133), orientation = 0)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(82, 115), size = 2, population = 28, water_supply = 90, apothecary = 77, temple_bast = 92,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple bast", kind = BuildingType.house_sturdy_hut,
            tile = int2(84, 115), population = 7, water_supply = 91, apothecary = 77, temple_bast = 95,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple bast", kind = BuildingType.house_sturdy_hut,
            tile = int2(85, 115), population = 7, water_supply = 92, apothecary = 76, temple_bast = 96,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the temple bast", kind = BuildingType.house_sturdy_hut,
            tile = int2(86, 115), population = 7, water_supply = 92, apothecary = 76, temple_bast = 96,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(84, 116), population = 7, water_supply = 91, apothecary = 77, temple_bast = 95,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(85, 116), size = 2, population = 28, water_supply = 92, apothecary = 76, temple_bast = 96,
            house_happiness = 100)
        m.map_buildings.add(hint = "weaponsmith by the military academy", kind = BuildingType.weaponsmith,
            tile = int2(95, 81))
        m.map_buildings.add(hint = "recruiter by the weaponsmith", kind = BuildingType.recruiter,
            tile = int2(95, 78))
        m.map_buildings.add(hint = "storage yard by the recruiter", kind = BuildingType.storage_yard,
            tile = int2(98, 78), orientation = 0)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the city palace", kind = BuildingType.house_sturdy_hut,
            tile = int2(85, 118), population = 7, water_supply = 93, apothecary = 63, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the city palace", kind = BuildingType.house_sturdy_hut,
            tile = int2(86, 118), population = 7, water_supply = 93, apothecary = 63, house_happiness = 100)
        m.map_buildings.add(hint = "gold mine by the copper mine", kind = BuildingType.gold_mine,
            tile = int2(107, 63), progress = 121)
        m.map_buildings.add(hint = "copper mine by the gold mine", kind = BuildingType.copper_mine,
            tile = int2(107, 61), progress = 174)
        m.map_buildings.add(hint = "wood cutters by the architect post", kind = BuildingType.wood_cutters,
            tile = int2(104, 62), progress = 178, stored = [(Resource.timber, 100)])
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(105, 64))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(104, 64))
        m.map_buildings.add(hint = "firehouse by the apothecary", kind = BuildingType.firehouse,
            tile = int2(80, 124))
        m.map_buildings.add(hint = "temple bast by the bazaar", kind = BuildingType.temple_bast,
            tile = int2(84, 111))
        m.map_buildings.add(hint = "military academy by the weaponsmith", kind = BuildingType.military_academy,
            tile = int2(97, 81))
        m.map_buildings.add(hint = "crude hut 1x1 by the bazaar", kind = BuildingType.house_crude_hut,
            tile = int2(82, 112), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "roadblock by the firehouse", kind = BuildingType.roadblock,
            tile = int2(101, 86))
        m.map_buildings.add(hint = "roadblock by the firehouse", kind = BuildingType.roadblock, tile = int2(90, 77))
        m.map_buildings.add(hint = "crude hut 2x2 by the recruiter", kind = BuildingType.house_crude_hut,
            tile = int2(92, 78), size = 2, population = 20, house_happiness = 100)
        m.map_buildings.add(hint = "firehouse by the military academy", kind = BuildingType.firehouse,
            tile = int2(102, 85))
        m.map_buildings.add(hint = "firehouse by the recruiter", kind = BuildingType.firehouse, tile = int2(91, 76))
        m.map_buildings.add(hint = "crude hut 1x1 by the temple bast", kind = BuildingType.house_crude_hut,
            tile = int2(83, 112), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 2x2 by the weaponsmith", kind = BuildingType.house_crude_hut,
            tile = int2(92, 80), size = 2, population = 20, house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the bazaar", kind = BuildingType.house_crude_hut,
            tile = int2(82, 113), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the temple bast", kind = BuildingType.house_crude_hut,
            tile = int2(83, 113), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the fishing wharf", kind = BuildingType.house_crude_hut,
            tile = int2(77, 136), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 2x2 by the firehouse", kind = BuildingType.house_crude_hut,
            tile = int2(92, 82), size = 2, population = 20, house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the fishing wharf", kind = BuildingType.house_crude_hut,
            tile = int2(78, 136), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(79, 136), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(80, 136), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(92, 84))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(93, 84))
        m.map_buildings.add(hint = "fort archers by the fort infantry", kind = BuildingType.fort_archers,
            tile = int2(63, 70), soldiers = 8)
        m.map_buildings.add(hint = "fort infantry by the fort archers", kind = BuildingType.fort_infantry,
            tile = int2(71, 70))
        m.map_buildings.add(hint = "bazaar by the water supply", kind = BuildingType.bazaar, tile = int2(80, 112))
        m.map_buildings.add(hint = "crude hut 1x1 by the storage yard", kind = BuildingType.house_crude_hut,
            tile = int2(81, 136), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "shipwright by the water supply", kind = BuildingType.shipwright,
            tile = int2(73, 126), orientation = 3, progress = 116, stored = [(Resource.timber, 100)])
        m.map_buildings.add(hint = "fishing wharf by the shrine ptah", kind = BuildingType.fishing_wharf,
            tile = int2(71, 130), orientation = 3, progress = 200)
        m.map_buildings.add(hint = "fishing wharf by the architect post", kind = BuildingType.fishing_wharf,
            tile = int2(72, 133), orientation = 3)
        m.map_buildings.add(hint = "water supply by the shrine ptah", kind = BuildingType.water_supply,
            tile = int2(74, 129))
        m.map_buildings.add(hint = "roadblock by the shipwright", kind = BuildingType.roadblock,
            tile = int2(76, 125))
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(75, 133))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(74, 133))
        m.map_buildings.add(hint = "police station by the architect post", kind = BuildingType.police_station,
            tile = int2(74, 132))
        m.map_buildings.add(hint = "apothecary by the firehouse", kind = BuildingType.apothecary,
            tile = int2(75, 132))
        m.map_buildings.add(hint = "shrine ptah by the fishing wharf", kind = BuildingType.shrine_ptah,
            tile = int2(73, 130))
        m.map_buildings.add(hint = "shrine seth by the police station", kind = BuildingType.shrine_seth,
            tile = int2(73, 132))
        m.map_buildings.add(hint = "granary by the apothecary", kind = BuildingType.granary, tile = int2(79, 131))
        m.map_buildings.add(hint = "roadblock by the bazaar", kind = BuildingType.roadblock, tile = int2(87, 128))
        m.map_buildings.add(hint = "crude hut 1x1 by the bazaar", kind = BuildingType.house_crude_hut,
            tile = int2(81, 129), population = 5, water_supply = 56, physician = 93, house_happiness = 100)
        m.map_buildings.add(hint = "meager shanty 1x1 by the bazaar", kind = BuildingType.house_meager_shanty,
            tile = int2(82, 129), population = 9, stored = [(Resource.fish, 54)], water_supply = 56, physician = 92,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(81, 130), population = 5, water_supply = 57, physician = 93, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the bazaar", kind = BuildingType.house_sturdy_hut,
            tile = int2(82, 130), population = 7, stored = [(Resource.fish, 42)], water_supply = 57, physician = 92,
            house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the granary", kind = BuildingType.house_sturdy_hut,
            tile = int2(79, 129), size = 2, population = 28, stored = [(Resource.fish, 168)], water_supply = 53,
            physician = 93, house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the storage yard", kind = BuildingType.house_crude_hut,
            tile = int2(82, 136), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the fishing wharf", kind = BuildingType.house_crude_hut,
            tile = int2(77, 137), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the fishing wharf", kind = BuildingType.house_crude_hut,
            tile = int2(78, 137), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "meager shanty 2x2 by the water supply", kind = BuildingType.house_meager_shanty,
            tile = int2(77, 129), size = 2, population = 31, stored = [(Resource.fish, 125)], water_supply = 92,
            apothecary = 93, physician = 95, house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(79, 137), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(80, 137), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the storage yard", kind = BuildingType.house_crude_hut,
            tile = int2(81, 137), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(77, 131), population = 5, water_supply = 93, apothecary = 93, physician = 95,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(78, 131), population = 5, water_supply = 93, apothecary = 93, physician = 95,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the apothecary", kind = BuildingType.house_crude_hut,
            tile = int2(77, 132), population = 5, water_supply = 93, apothecary = 94, physician = 96,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the granary", kind = BuildingType.house_crude_hut,
            tile = int2(78, 132), population = 5, water_supply = 93, apothecary = 94, physician = 95,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 2x2 by the firehouse", kind = BuildingType.house_crude_hut,
            tile = int2(77, 133), size = 2, population = 20, water_supply = 95, apothecary = 96, physician = 96,
            house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 1x1 by the storage yard", kind = BuildingType.house_crude_hut,
            tile = int2(82, 137), population = 0, house_happiness = 70)
        m.map_buildings.add(hint = "dock by the storage yard", kind = BuildingType.dock, tile = int2(46, 104),
            orientation = 3)
        m.map_buildings.add(hint = "bazaar by the physician", kind = BuildingType.bazaar, tile = int2(84, 129))
        m.map_buildings.add(hint = "physician by the storage yard", kind = BuildingType.physician,
            tile = int2(84, 131))
        m.map_buildings.add(hint = "crude hut 2x2 by the architect post", kind = BuildingType.house_crude_hut,
            tile = int2(102, 66), size = 2, population = 20, house_happiness = 100)
        m.map_buildings.add(hint = "crude hut 2x2 by the architect post", kind = BuildingType.house_crude_hut,
            tile = int2(102, 68), size = 2, population = 20, house_happiness = 100)
        m.map_buildings.add(hint = "roadblock by the storage yard", kind = BuildingType.roadblock,
            tile = int2(104, 79))
        m.map_buildings.add(hint = "roadblock by the storage yard", kind = BuildingType.roadblock,
            tile = int2(103, 74))
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 107), population = 7, water_supply = 80, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 107), population = 7, water_supply = 79, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 2x2 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 108), size = 2, population = 24, water_supply = 80, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the storage yard", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 104), population = 7, water_supply = 80, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the storage yard", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 104), population = 7, water_supply = 79, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 105), population = 7, water_supply = 80, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 105), population = 7, water_supply = 79, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(60, 110), population = 7, water_supply = 77, house_happiness = 100)
        m.map_buildings.add(hint = "sturdy hut 1x1 by the water supply", kind = BuildingType.house_sturdy_hut,
            tile = int2(61, 110), population = 7, water_supply = 77, house_happiness = 100)
        m.map_buildings.add(hint = "roadblock by the water supply", kind = BuildingType.roadblock,
            tile = int2(62, 111))
        m.map_buildings.add(hint = "roadblock by the storage yard", kind = BuildingType.roadblock,
            tile = int2(62, 103))
        m.map_buildings.add(hint = "storage yard by the storage yard", kind = BuildingType.storage_yard,
            tile = int2(50, 103), orientation = 0, stored = [(Resource.granite, 1600)])
        m.map_buildings.add(hint = "storage yard by the storage yard", kind = BuildingType.storage_yard,
            tile = int2(53, 103), orientation = 0, stored = [(Resource.granite, 1200)])
        m.map_buildings.add(hint = "storage yard by the storage yard", kind = BuildingType.storage_yard,
            tile = int2(56, 103), orientation = 0, stored = [(Resource.granite, 800)])
        m.map_buildings.add(hint = "water supply by the storage yard", kind = BuildingType.water_supply,
            tile = int2(58, 107))
        m.map_buildings.add(hint = "firehouse by the architect post", kind = BuildingType.firehouse,
            tile = int2(49, 107))
        m.map_buildings.add(hint = "architect post by the firehouse", kind = BuildingType.architect_post,
            tile = int2(50, 107))
        m.map_buildings.add(hint = "fishing wharf by the architect post", kind = BuildingType.fishing_wharf,
            tile = int2(74, 136), orientation = 3)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Byblos", kind = EmpireCity.ours, idx = 1, pos = int2(891, 68),
            produces = [Resource.fish, Resource.luxury_goods, Resource.timber, Resource.copper],
            buys = [(Resource.gems, NO_LIMIT), (Resource.luxury_goods, NO_LIMIT)])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 2,
            cost_to_open = 1600, is_open = true, by_sea = true,
            sells = [(Resource.grain, 4000), (Resource.straw, 2500), (Resource.flax, 4000), (Resource.linen, 2500),
                (Resource.gems, 1500), (Resource.granite, 4000), (Resource.sandstone, 4000)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.reeds, 2500),
                (Resource.papyrus, 1500)])
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign, idx = 30, pos = int2(924, 29), route = 1,
            cost_to_open = 200,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 2, pos = int2(846, 280), route = 7,
            sells = [(Resource.weapons, 2500), (Resource.timber, 2500)],
            buys = [(Resource.beer, 2500), (Resource.linen, 2500)])
        m.cities.add(name = "Iken", kind = EmpireCity.foreign, idx = 3, pos = int2(735, 1380), route = 3,
            cost_to_open = 1750, sells = [(Resource.gems, 2500), (Resource.gold, 2500)],
            buys = [(Resource.pottery, 2500), (Resource.beer, 2500), (Resource.linen, 2500)])
        m.cities.add(name = "Heh", kind = EmpireCity.foreign, idx = 31, pos = int2(691, 1427), route = 4,
            cost_to_open = 1825, sells = [(Resource.gems, 2500), (Resource.gold, 2500)],
            buys = [(Resource.pottery, 2500), (Resource.beer, 2500)])
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian, idx = 4, pos = int2(568, 557), by_sea = true)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 5, pos = int2(732, 1491), by_sea = true)
        m.cities.add(name = "Khmun", kind = EmpireCity.egyptian, idx = 6, pos = int2(577, 758), by_sea = true)
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 7, pos = int2(175, 131), route = 9,
            cost_to_open = 900, by_sea = true)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 8, pos = int2(545, 487), route = 8,
            by_sea = true, sells = [(Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Rowarty", kind = EmpireCity.egyptian, idx = 10, pos = int2(612, 389), route = 10,
            cost_to_open = 500, by_sea = true,
            sells = [(Resource.bricks, 2500), (Resource.pottery, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.linen, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.gems, 2500), (Resource.copper, 2500), (Resource.sandstone, 2500)])
        m.cities.add(name = "Sharuhen", kind = EmpireCity.foreign, idx = 11, pos = int2(836, 359), by_sea = true)
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 12, pos = int2(811, 968), by_sea = true)

        m.routes.add(route = 1, points = [
            (931, 36), (914, 40), (908, 51), (907, 58), (907, 69), (907, 83), (906, 86)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (887, 1173), (883, 1161), (887, 1140), (879, 1117), (884, 1103), (877, 1093), (879, 1078), (875, 1059),
            (865, 1050), (862, 1038), (843, 1016), (835, 1016), (816, 965), (826, 945), (815, 911), (777, 936),
            (757, 914), (732, 909), (665, 865), (597, 798), (584, 741), (570, 724), (570, 669), (583, 646),
            (583, 631), (601, 610), (587, 541), (586, 526), (554, 479), (569, 437), (586, 423), (591, 400),
            (609, 393), (642, 359), (677, 367), (731, 338), (777, 337), (833, 298), (851, 208), (872, 102),
            (906, 91)
        ])
        m.routes.add(route = 3, points = [
            (755, 1394), (789, 1339), (896, 1228), (920, 1215), (1015, 1186), (1053, 1122), (1046, 1055),
            (1014, 972), (959, 899), (853, 842), (841, 828), (832, 754), (809, 693), (706, 608), (668, 550),
            (679, 502), (709, 483), (723, 435), (756, 372), (816, 348), (856, 324), (883, 254), (892, 193),
            (904, 128), (908, 90)
        ])
        m.routes.add(route = 4, points = [
            (712, 1451), (740, 1448), (786, 1416), (816, 1378), (885, 1324), (924, 1241), (1020, 1199), (1059, 1132),
            (1064, 1125), (1052, 1051), (1022, 971), (967, 892), (851, 829), (841, 752), (819, 694), (716, 603),
            (682, 548), (691, 503), (724, 483), (770, 384), (861, 330), (891, 256), (910, 137), (912, 98)
        ])
        m.routes.add(route = 5, points = [(1075, 25), (979, 38), (956, 69), (924, 95)])
        m.routes.add(route = 6, points = [
            (990, 351), (930, 337), (893, 310), (885, 287), (903, 201), (922, 138), (921, 94)
        ])
        m.routes.add(route = 7, points = [
            (774, 1480), (1020, 1215), (1067, 1140), (990, 976), (906, 886), (835, 838), (798, 707), (691, 620),
            (648, 552), (672, 486), (701, 480), (736, 383), (826, 331), (851, 306), (881, 203), (904, 104)
        ])
        m.routes.add(route = 8, by_sea = true, points = [
            (798, 0), (800, 39), (808, 54), (822, 67), (842, 79), (869, 88), (899, 93)
        ])
        m.routes.add(route = 9, by_sea = true, points = [
            (200, 147), (221, 140), (249, 137), (264, 123), (275, 97), (286, 76), (335, 63), (355, 64), (377, 54),
            (397, 48), (425, 16), (465, 19), (521, 36), (576, 52), (632, 53), (689, 38), (723, 11), (736, 65534),
            (753, 65535), (767, 13), (789, 45), (809, 70), (827, 86), (840, 91), (866, 97), (905, 107)
        ])
        m.routes.add(route = 10, by_sea = true, points = [
            (631, 406), (636, 377), (638, 367), (640, 352), (672, 359), (725, 331), (772, 330), (825, 293),
            (859, 121), (876, 107), (907, 106)
        ])

        m.ornaments.add(pos = int2(425, 649), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(536, 435), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(482, 509), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(563, 585), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(606, 728), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(624, 730), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(611, 424), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(604, 516), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(607, 754), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(511, 526), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(577, 501), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(844, 965), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(865, 840), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(660, 1432), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(844, 981), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(866, 897), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(384, 1047), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(827, 1203), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(763, 1330), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(847, 897), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(711, 1387), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(612, 772), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(661, 827), image = "pharaoh_general/empire_bits_00115")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(683, 996))
        m.move_label("#lebanon", int2(881, 131))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_byblos"
        t.image_packs.set([Pack.enemy_hittite, Pack.enemy_egyptian])
        t.monuments.set([GoalMonument.large_obelisk, GoalMonument.small_obelisk, GoalMonument.small_obelisk])
        t.empire_map = 33
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hittite

        t.scenario_events.add(tag = 7038, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 161,
            amount_range = int2(128, 176), months = 12, point = 9, target = EventAttack.best_buildings,
            warships = 9)
        t.scenario_events.add(tag = 7046, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 128,
            amount_range = int2(128, 176), months = 18, point = 5, point_range = int2(1, 8))

        t.chained_group("chain_leaves_wired")
        t.chained.add(tag = 1002, event = EventType.city_status_change, amount = 10, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Abu")
        t.chained.add(tag = 1003, event = EventType.reputation_decrease, amount = 9, months = 2)
        t.chained.add(tag = 1006, event = EventType.request, resource = Resource.fish, amount = 11, months = 9,
            city = "Abu", sender = EventSender.city)
        t.chained.add(tag = 1007, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Qadesh")
        t.chained.add(tag = 1008, event = EventType.request, resource = Resource.fish, amount = 5, months = 6,
            city = "Abu", sender = EventSender.city, ok = 1007)
        t.chained.add(tag = 1010, event = EventType.city_status_change, amount = 9, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Khmun")
        t.chained.add(tag = 1015, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Gaza")
        t.chained.add(tag = 1013, event = EventType.reputation_increase, amount = 6, months = 2)
        t.chained.add(tag = 1016, event = EventType.sea_trade_problem, amount = 7, months = 2)
        t.chained.add(tag = 1017, event = EventType.city_status_change, amount = 9, months = 2,
            subtype = EventSubtype.lost_trade_route, city = "Gaza")
        t.chained.add(tag = 1018, event = EventType.request, resource = Resource.troops, amount = 83, months = 2,
            subtype = EventSubtype.city_asks_for_troops, city = "Gaza", sender = EventSender.city)
        t.chained.add(tag = 1019, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Abu")
        t.chained.add(tag = 1020, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.city_fell_to_enemy, city = "Byblos")
        t.chained.add(tag = 1039, event = EventType.reputation_decrease, amount = 10, months = 2)
        t.chained.add(tag = 1021, event = EventType.request, resource = Resource.weapons, amount = 11, months = 18,
            city = "Gaza", sender = EventSender.city, late = 1039)
        t.chained.add(tag = 1022, event = EventType.city_status_change, amount = 9, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Iken", ok = 1013)
        t.chained.add(tag = 1023, event = EventType.request, resource = Resource.grain, amount = 83, months = 18,
            subtype = EventSubtype.city_generic_trouble, city = "Gaza", sender = EventSender.city, ok = 1022)
        t.chained.add(tag = 1043, event = EventType.reputation_decrease, amount = 5, months = 2)
        t.chained.add(tag = 1026, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Iken")
        t.chained.add(tag = 1028, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Heh", ok = 1013)
        t.chained.add(tag = 1045, event = EventType.request, resource = Resource.henna, amount = 64, months = 9,
            subtype = EventSubtype.distant_battle, city = "Iken", sender = EventSender.city, ok = 1026)
        t.chained.add(tag = 1044, event = EventType.request, resource = Resource.weapons, amount = 12, months = 2,
            subtype = EventSubtype.city_generic_trouble, city = "Iken", sender = EventSender.city, ok = 1028)
        t.chained.add(tag = 1041, event = EventType.reputation_increase, amount = 9, months = 2)
        t.chained.add(tag = 1042, event = EventType.reputation_decrease, amount = 10, months = 2)
        t.chained.add(tag = 1048, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Men-nefer", ok = 1013)
        t.chained.add(tag = 1052, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Rowarty", ok = 1041)
        t.chained.add(tag = 1053, event = EventType.reputation_decrease, amount = 3, months = 2)
        t.chained.add(tag = 1054, event = EventType.request, resource = Resource.chariots, amount = 8, months = 9,
            city = "Rowarty", sender = EventSender.city, ok = 1052)

        t.calendar.add(tag = 2001, event = EventType.request, year = 4, month = Month.january,
            resource = Resource.henna, amount = 44, months = 12, subtype = EventSubtype.distant_battle,
            city = "Abu", sender = EventSender.city, ok = 1002, refused = 1003, late = 1003, queued = true,
            done = "event1_henna_done")
        t.calendar.add(tag = 2009, event = EventType.request, year = 7, month = Month.february,
            resource = Resource.henna, amount = 34, months = 9, subtype = EventSubtype.distant_battle,
            city = "Khmun", sender = EventSender.city, ok = 1010, refused = 1003, late = 1003, queued = true,
            done = "event9_henna_done")
        t.calendar.add(tag = 2014, event = EventType.request, year = 8, month = Month.november,
            resource = Resource.henna, amount = 52, months = 18, subtype = EventSubtype.distant_battle,
            city = "Gaza", sender = EventSender.city, ok = 1015, refused = 1016, late = 1016, defeat = 1017,
            queued = true, done = "event14_henna_done")
        t.calendar.add(tag = 2047, event = EventType.request, year = 2, month = Month.march,
            resource = Resource.timber, amount = 17, months = 9, city = "Men-nefer", sender = EventSender.city,
            ok = 1048, queued = true, done = "event47_timber_done")
        t.calendar.add(tag = 2051, event = EventType.request, year = 9, month = Month.september,
            resource = Resource.chariots, amount = 11, months = 8, city = "Rowarty", sender = EventSender.city,
            ok = 1052, refused = 1053, late = 1053, queued = true, done = "event51_chariots_done")
        t.calendar.add(tag = 2025, event = EventType.request, year = 13, month = Month.august,
            resource = Resource.henna, amount = 64, months = 18, subtype = EventSubtype.distant_battle,
            city = "Iken", sender = EventSender.city, ok = 1026, refused = 1017, late = 1017, queued = true,
            done = "event25_henna_done")
        t.calendar.add(tag = 2034, event = EventType.demand_increase, year = 23, month = Month.january,
            resource = Resource.timber, amount = 8, city = "Abu", queued = true, done = "event34_demand_done")
        t.calendar.add(tag = 2035, event = EventType.demand_increase, year = 24, month = Month.january,
            resource = Resource.copper, amount = 8, city = "Abu", queued = true, done = "event35_demand_done")
        t.calendar.add(tag = 2036, event = EventType.demand_increase, year = 25, month = Month.january,
            resource = Resource.weapons, amount = 6, city = "Abu", queued = true, done = "event36_demand_done")
        t.calendar.add(tag = 3011, year = 9, month = Month.january, every_year = true, resource = Resource.timber,
            gate = "timber_recurring")
        t.calendar.add(tag = 3011, year = 9, month = Month.july, every_year = true, resource = Resource.timber,
            gate = "timber_recurring")
        t.calendar.add(tag = 3011, event = EventType.request, resource = Resource.timber, amount = 9, months = 6,
            city = "Abu", sender = EventSender.city, ok = 1041, refused = 1042, queued = true)

        self.raise_price_every_two_months(t, 3030, Resource.timber, 8, 19, Month.march)
        self.raise_price_every_two_months(t, 3031, Resource.copper, 6, 21, Month.may)
        self.raise_price_every_two_months(t, 3032, Resource.weapons, 24, 22, Month.july)

        t.raids.add(key = "i0", id = 0, year = 2, month = Month.january, size = 28, months = 6,
            point_range = int2(1, 4), target = EventAttack.best_buildings)
        t.raids.add(key = "i5", id = 5, year = 6, month = Month.may, size = 64, months = 2,
            point_range = int2(5, 8), target = EventAttack.food)
        t.raids.add(key = "i24", id = 24, year = 12, month = Month.april, invader = EventInvader.beduins, size = 96,
            months = 6, point_range = int2(1, 8), target = EventAttack.food, recurring = true)
        t.raids.add(key = "i29", id = 29, year = 16, month = Month.january, size = 125, months = 6,
            point_range = int2(9, 13), warships = 12, recurring = true)
        t.raids.add(key = "i33", id = 33, year = 22, month = Month.september, size = 119, months = 18,
            point_range = int2(1, 8), target = EventAttack.vaults)
        t.raids.add(key = "i37", id = 37, year = 28, month = Month.september, size = 141, months = 6,
            point_range = int2(9, 13), target = EventAttack.food, warships = 12, recurring = true)
    }

    function raise_price_every_two_months(var t : mission_timeline_t; tag : int; resource : Resource; amount, year : int;
        first : Month) {
        for (month in fixed_array(Month.january, Month.march, Month.may, Month.july, Month.september, Month.november)) {
            t.calendar.add(tag = tag, event = EventType.price_increase,
                year = int(month) < int(first) ? year + 1 : year, month = month, every_year = true,
                resource = resource, amount = amount, city = "Abu", queued = true)
        }
    }

    function on_due(tag : int) {
        event11_timber_last_abs = months_since_start()
        self.run_row(3011, tag)
    }

    function on_month(year, month : int) {
        let now = year * 12 + month
        if (month % 2 != 0) {
            return
        }
        if (now >= 19 * 12 + int(Month.march)) {
            event30_price_last_abs = now
        }
        if (now >= 21 * 12 + int(Month.may)) {
            event31_price_last_abs = now
        }
        if (now >= 22 * 12 + int(Month.july)) {
            event32_price_last_abs = now
        }
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 1023 && outcome != RequestOutcome.ok) {
            kr39_once_done = true
        }
    }

    function run_row(row_tag, tag : int) {
        for (i in 0..length(plan.calendar)) {
            let row & = unsafe(plan.calendar[i])
            if (row.tag == row_tag && row.event != EventType.none) {
                self.run_event(row, tag)
            }
        }
    }
}
