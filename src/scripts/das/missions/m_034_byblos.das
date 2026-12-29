module m_034_byblos

require mission_base

// Mission 34 — Byblos, "Expansion and Conquest". Rank 10 (Pharaoh).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - Men-nefer has no route in the original; here it has the unused sea route 8.
// - An empty name in cities stands for a route without a city; a request from there names Abu, as in the original.
// - Points 1 to 8 are land points (empty ones wrap round), 9 and up sea points.
[mission(id = 34)]
struct Byblos : MissionBase {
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

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_54(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.invasion(0, EventInvader.enemy, amount_range = int2(16, 32), year = 2, months = 6, point = 3,
            point_range = int2(1, 4), target = EventAttack.best_buildings)
        t.request(1, Resource.troops, amount_range = int2(32, 48), year = 4, months = 12,
            subtype = EventSubtype.distant_battle, city = "Qadesh", ok = 2, refused = 3, late = 3, defeat = 4)
        t.city_status(2, EventSubtype.foreign_city_conquered, city = "Qadesh", ok = 6)
        t.reputation(3, amount_range = int2(-9, -4), delay = 1, ok = 6)
        t.invasion(4, EventInvader.enemy, 64, delay_range = int2(9, 15), months = 9, point = 2,
            point_range = int2(1, 4), target = EventAttack.food, ok = 2)
        t.invasion(5, EventInvader.enemy, 64, year = 6, month = Month.may, months = 2, point = 5,
            point_range = int2(5, 8), target = EventAttack.food)
        t.request(6, Resource.fish, amount_range = int2(8, 16), delay = 2, months = 9, city = "Qadesh", ok = 7,
            refused = 8, late = 8)
        t.city_status(7, EventSubtype.new_trade_route, delay = 1, city = "Qadesh")
        t.request(8, Resource.fish, amount_range = int2(3, 6), delay = 1, months = 6, city = "Qadesh", ok = 7,
            refused = 6, late = 6)
        t.request(9, Resource.troops, amount_range = int2(32, 64), year = 7, month = Month.february, months = 9,
            subtype = EventSubtype.distant_battle, city = "Gaza", ok = 10, refused = 3, late = 3, defeat = 12)
        t.city_status(10, EventSubtype.foreign_city_conquered, delay = 1, city = "Gaza")
        t.request(11, Resource.timber, amount_range = int2(6, 12), year_range = int2(8, 16), recurring = true,
            months = 6, cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza"], ok = 41, refused = 42)
        t.invasion(12, EventInvader.enemy, amount_range = int2(48, 72), delay = 8, months = 2, point = 5,
            point_range = int2(5, 8), target = EventAttack.food)
        t.reputation(13, amount_range = int2(5, 10), delay = 1)
        t.request(14, Resource.troops, amount_range = int2(48, 80), year = 8, month = Month.november, months = 18,
            subtype = EventSubtype.distant_battle, city = "Iken", ok = 15, refused = 16, late = 16, defeat = 17)
        t.city_status(15, EventSubtype.foreign_city_conquered, delay = 1, city = "Iken", ok = 13)
        t.event(16, EventType.sea_trade_problem, delay_range = int2(1, 3))
        t.city_status(17, EventSubtype.lost_trade_route, delay = 1, city = "Iken", ok = 18)
        t.request(18, Resource.troops, amount_range = int2(80, 96), delay = 1, months = 2,
            subtype = EventSubtype.city_asks_for_troops, city = "Abu", ok = 19, refused = 20, late = 20, defeat = 20)
        t.city_status(19, EventSubtype.new_trade_route, delay = 1, city = "Abu")
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.city_status(20, EventSubtype.city_fell_to_enemy, delay = 1, city = "Abu", ok = 39)
        t.request(21, Resource.weapons, amount_range = int2(8, 12), delay = 9, months = 18, city = "Iken", ok = 22,
            refused = 23, late = 39)
        t.city_status(22, EventSubtype.new_trade_route, delay = 1, city = "Iken", ok = 13)
        t.request(23, Resource.grain, amount_range = int2(80, 96), delay = 1, months = 18,
            subtype = EventSubtype.city_generic_trouble, city = "Iken", ok = 22, refused = 39, late = 39)
        t.invasion(24, EventInvader.beduins, amount_range = int2(72, 104), year_range = int2(11, 13),
            month = Month.april, recurring = true, months = 6, point = 1, point_range = int2(1, 8),
            target = EventAttack.food)
        t.request(25, Resource.troops, amount_range = int2(64, 96), year = 13, month = Month.august, months = 18,
            subtype = EventSubtype.distant_battle, city = "Heh", ok = 26, refused = 17, late = 17, defeat = 27)
        t.city_status(26, EventSubtype.foreign_city_conquered, delay = 1, city = "Heh", ok = 28)
        t.invasion(27, EventInvader.enemy, amount_range = int2(96, 144), delay_range = int2(12, 24), months = 2,
            point = 6, point_range = int2(5, 8), target = EventAttack.food, ok = 45)
        t.city_status(28, EventSubtype.new_trade_route, delay = 1, cities = ["Iken", "Heh"], ok = 13)
        t.invasion(29, EventInvader.enemy, amount_range = int2(96, 144), year_range = int2(13, 17), recurring = true,
            months = 6, point = 11, point_range = int2(9, 13), warships = 12)
        t.price(30, Resource.timber, amount_range = int2(5, 20), year_range = int2(19, 22), month = Month.march,
            recurring = true)
        t.price(31, Resource.copper, amount_range = int2(5, 10), year_range = int2(20, 23), month = Month.may,
            recurring = true)
        t.price(32, Resource.weapons, amount_range = int2(10, 25), year_range = int2(21, 24), month = Month.july,
            recurring = true)
        t.invasion(33, EventInvader.enemy, amount_range = int2(112, 144), year = 22, month = Month.september,
            months = 18, point = 3, point_range = int2(1, 8), target = EventAttack.vaults)
        t.demand_rises(34, Resource.timber, year = 23,
            cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza", "Men-nefer", "Knossos"])
        t.demand_rises(35, Resource.copper, year = 24,
            cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza", "Men-nefer", "Knossos"])
        t.demand_rises(36, Resource.weapons, year = 25,
            cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza", "Men-nefer", "Knossos"])
        t.invasion(37, EventInvader.enemy, amount_range = int2(112, 144), year_range = int2(28, 31),
            month = Month.september, recurring = true, months = 6, point = 12, point_range = int2(9, 13),
            target = EventAttack.food, warships = 12)
        t.invasion(38, EventInvader.egypt, amount_range = int2(128, 176), by_favour = true, months = 12, point = 9,
            target = EventAttack.best_buildings, warships = 9)
        t.reputation(39, -10, delay = 1, cities = ["Abu", "Iken"], ok = 21)
    }

    function events_40_to_54(var t : mission_timeline_t) {
        t.reputation(40, amount_range = int2(-9, -4), delay = 1,
            cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza"])
        t.reputation(41, amount_range = int2(5, 10), delay = 1,
            cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza", "Men-nefer", "Knossos", "Rowarty"])
        t.reputation(42, -10, delay = 1, cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza"])
        t.reputation(43, -5, delay = 1, cities = ["Qadesh", "Abu", "Iken", "Heh", "", "", "Gaza"])
        t.request(44, Resource.weapons, amount_range = int2(10, 15), delay = 1, months = 2,
            subtype = EventSubtype.city_generic_trouble, city = "Iken", ok = 28, refused = 27, late = 27)
        t.request(45, Resource.troops, 64, delay_range = int2(6, 9), months = 9,
            subtype = EventSubtype.distant_battle, city = "Heh", ok = 26, refused = 44, late = 44, defeat = 27)
        t.invasion(46, EventInvader.egypt, amount_range = int2(128, 176), by_favour = true, months = 18, point = 5,
            point_range = int2(1, 8))
        t.request(47, Resource.timber, amount_range = int2(12, 18), year = 2, month = Month.march, months = 9,
            city = "Knossos", ok = 48)
        t.city_status(48, EventSubtype.new_trade_route, delay = 1, city = "Knossos", ok = 13)
        t.request(49, Resource.timber, or_resources = [Resource.fish], amount_range = int2(12, 18), delay = 1,
            months = 6, city = "Knossos", ok = 48, refused = 50, late = 50)
        t.reputation(50, amount_range = int2(-4, -1), delay = 1, ok = 49)
        t.request(51, Resource.copper, or_resources = [Resource.weapons, Resource.chariots],
            amount_range = int2(8, 12), year = 9, month = Month.september, months = 8, city = "Rowarty", ok = 52,
            refused = 53, late = 53)
        t.city_status(52, EventSubtype.new_trade_route, delay = 1, city = "Rowarty", ok = 41)
        t.reputation(53, amount_range = int2(-4, -1), delay = 1, ok = 54)
        t.request(54, Resource.timber, or_resources = [Resource.chariots, Resource.weapons],
            amount_range = int2(8, 12), delay_range = int2(12, 18), months = 9, city = "Rowarty", ok = 52,
            refused = 53, late = 53)
    }
}
