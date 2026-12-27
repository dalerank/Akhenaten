module m_128_alexandria

require mission_base

// Mission 128 — Alexandria, "An Alexandrian Affair" (Cleopatra map Alexandria.map), custom mission. Rank 10 (Pharaoh).
//
// - The gods come from the map: Bast (patron), Osiris, Ra, Ptah.
// - The map stores its invasion points interleaved, so the engine reads them as empty; they are listed here.
// - Qadesh and Byblos point at route 19 in the map, which has no line; they use the nearby sea routes 20 and 21.
// - The outcomes of the brick request are created with the first request, not at the start of the mission.
[mission(id = 128)]
struct Alexandria : MissionBase {
    start_message_shown : bool = false

    function config(var m : mission_config_t) {
        m.title = "Alexandria"

        m.player_rank = 10
        m.initial_funds.set(24000, 16000, 12000, 8000, 6400)
        m.rescue_loans.set(12000, 8000, 6000, 4000, 3200)
        m.debt_interest.set(1, 3, 5, 8, 10)

        m.goals.population = 20000
        m.goals.culture = 65
        m.goals.prosperity = 75
        m.goals.monuments = 66
        m.goals.kingdom = 75
        m.goals.housing_count = 5
        m.goals.housing_level = 19

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.well, BuildingType.apothecary, BuildingType.physician,
            BuildingType.dentist, BuildingType.mortuary, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.artisans_guild, BuildingType.village_palace, BuildingType.town_palace,
            BuildingType.city_palace, BuildingType.work_camp, BuildingType.hunting_lodge, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.bricks_workshop, BuildingType.jewels_workshop, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.papyrus_workshop, BuildingType.weaver_workshop,
            BuildingType.weaponsmith, BuildingType.chariots_workshop, BuildingType.lamp_workshop,
            BuildingType.paint_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.dynasty_mansion,
            BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard, BuildingType.dock,
            BuildingType.recruiter, BuildingType.military_academy, BuildingType.fort_infantry,
            BuildingType.fort_archers, BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.mud_tower,
            BuildingType.decorative_gatehouse, BuildingType.brick_wall, BuildingType.brick_tower,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_bast, BuildingType.shrine_bast,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.figs_farm, BuildingType.flax_farm,
            BuildingType.lettuce_farm, BuildingType.pomegranates_farm, BuildingType.chickpeas_farm,
            BuildingType.henna_farm, BuildingType.cattle_ranch, BuildingType.reed_gatherer,
            BuildingType.wood_cutters, BuildingType.stone_quarry, BuildingType.limestone_quarry,
            BuildingType.sandstone_quarry, BuildingType.granite_quarry, BuildingType.clay_pit,
            BuildingType.gold_mine, BuildingType.gemstone_mine, BuildingType.copper_mine, BuildingType.ferry,
            BuildingType.low_bridge, BuildingType.shipwright, BuildingType.fishing_wharf, BuildingType.warship_wharf,
            BuildingType.transport_wharf, BuildingType.library, BuildingType.scribal_school, BuildingType.zoo,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school, BuildingType.senet_house,
            BuildingType.sun_temple, BuildingType.large_pyramid, BuildingType.grand_pyramid_complex,
            BuildingType.small_mastaba, BuildingType.medium_mastaba, BuildingType.large_mastaba,
            BuildingType.small_obelisk, BuildingType.large_obelisk, BuildingType.sphinx, BuildingType.mausoleum,
            BuildingType.alexandria_library, BuildingType.pharos_lighthouse, BuildingType.caesareum
        ])

        m.entry_point = int2(154, 42)
        m.exit_point = int2(156, 44)
        m.river_entry_point = int2(24, 90)
        m.river_exit_point = int2(37, 77)
        m.fishing_points.set([(41, 98), (83, 47), (145, 90), (157, 139), (133, 150), (49, 157)])
        m.invasion_points_land.set([(93, 210)])
        m.invasion_points_sea.set([(203, 125)])
        m.predators.add(tile = int2(113, 159))
        m.predators.add(tile = int2(142, 146))
        m.predators.add(tile = int2(143, 122))
        m.predators.add(tile = int2(149, 80))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Perwadjyt", kind = EmpireCity.ours, idx = 12, pos = int2(406, 396),
            produces = [Resource.grain, Resource.meat, Resource.fish, Resource.clay, Resource.pottery,
                Resource.barley, Resource.gems, Resource.timber, Resource.reeds, Resource.stone, Resource.limestone,
                Resource.granite, Resource.copper])
        m.cities.add(name = "Mycenae", kind = EmpireCity.foreign_trading, idx = 10, pos = int2(15, 11), route = 1,
            cost_to_open = 760, by_sea = true, sells = [(Resource.pottery, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign_trading, idx = 5, pos = int2(175, 131), route = 2,
            cost_to_open = 525, by_sea = true,
            sells = [(Resource.fish, 2500), (Resource.pottery, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 2, pos = int2(679, 49), route = 3,
            cost_to_open = 805, by_sea = true,
            sells = [(Resource.pomegranates, 2500), (Resource.fish, 2500), (Resource.copper, 2500)],
            buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign_trading, idx = 6, pos = int2(22, 341), route = 4,
            cost_to_open = 440, by_sea = true,
            sells = [(Resource.weapons, 2500), (Resource.pottery, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Rostja", kind = EmpireCity.egyptian_trading, idx = 15, pos = int2(504, 504), route = 5,
            cost_to_open = 135, sells = [(Resource.gems, 2500), (Resource.stone, 2500)],
            buys = [(Resource.limestone, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(545, 487),
            route = 6, cost_to_open = 185, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.barley, 2500), (Resource.beer, 2500),
                (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Bubastis", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(573, 416),
            route = 7, cost_to_open = 280, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.pottery, 2500), (Resource.flax, 2500),
                (Resource.papyrus, 2500)],
            buys = [(Resource.beer, 2500), (Resource.luxury_goods, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Rowarty", kind = EmpireCity.egyptian_trading, idx = 16, pos = int2(612, 389),
            route = 8, cost_to_open = 330, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.bricks, 2500), (Resource.pottery, 2500),
                (Resource.beer, 2500), (Resource.flax, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.gems, 2500), (Resource.copper, 2500), (Resource.sandstone, 2500)])
        m.cities.add(name = "Meidum", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(572, 592), route = 9,
            cost_to_open = 325, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.timber, 2500), (Resource.reeds, 2500), (Resource.papyrus, 2500), (Resource.stone, 2500)],
            buys = [(Resource.barley, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.limestone, 2500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(578, 720),
            route = 10, cost_to_open = 465, by_sea = true, sells = [(Resource.stone, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.limestone, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(372, 654),
            route = 11, cost_to_open = 445, sells = [(Resource.timber, 2500), (Resource.sandstone, 4000)])
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(783, 892), route = 12,
            cost_to_open = 875, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.limestone, 2500), (Resource.granite, 2500), (Resource.copper, 2500)],
            buys = [(Resource.straw, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 13, pos = int2(1133, 1325),
            route = 13, cost_to_open = 1255, sells = [(Resource.luxury_goods, 2500)])
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign_trading, idx = 14, pos = int2(962, 10), route = 20,
            cost_to_open = 1000, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.egyptian_trading, idx = 35, pos = int2(873, 72), route = 21,
            cost_to_open = 900, by_sea = true,
            sells = [(Resource.straw, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 2500)],
            buys = [(Resource.linen, 2500), (Resource.gems, 2500)])
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 3, pos = int2(846, 280))
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 17, pos = int2(877, 121))

        m.routes.add(route = 1, by_sea = true, points = [
            (42, 34), (53, 75), (63, 99), (65, 118), (58, 126), (57, 148), (62, 169), (62, 345), (77, 360),
            (90, 386), (107, 395), (168, 408), (318, 441), (378, 433), (393, 443), (431, 431)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (198, 139), (226, 137), (266, 141), (273, 156), (306, 438), (336, 439), (381, 430), (389, 441),
            (432, 436)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (707, 72), (725, 81), (731, 90), (856, 198), (849, 207), (852, 217), (833, 269), (836, 295), (806, 327),
            (734, 340), (665, 358), (607, 335), (532, 339), (470, 362), (438, 387), (429, 425)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (41, 360), (62, 347), (83, 357), (106, 386), (168, 397), (313, 438), (334, 441), (379, 429), (399, 441),
            (425, 431)
        ])
        m.routes.add(route = 5, points = [(516, 522), (494, 506), (467, 484), (461, 471), (432, 425)])
        m.routes.add(route = 6, by_sea = true, points = [
            (564, 502), (536, 488), (525, 475), (518, 460), (514, 455), (507, 442), (494, 435), (487, 430),
            (471, 425), (436, 419)
        ])
        m.routes.add(route = 7, by_sea = true, points = [
            (593, 439), (594, 455), (574, 463), (574, 470), (568, 483), (564, 501), (535, 491), (525, 472),
            (516, 460), (512, 454), (510, 440), (490, 434), (474, 428), (466, 422), (445, 420)
        ])
        m.routes.add(route = 8, by_sea = true, points = [
            (631, 404), (633, 381), (636, 364), (634, 352), (633, 345), (610, 336), (577, 336), (531, 339),
            (497, 352), (475, 360), (438, 387), (431, 420)
        ])
        m.routes.add(route = 9, by_sea = true, points = [
            (590, 609), (596, 591), (591, 580), (592, 555), (592, 552), (586, 537), (586, 528), (573, 512),
            (551, 496), (535, 489), (523, 468), (512, 452), (504, 440), (478, 428), (474, 425), (457, 424),
            (432, 424)
        ])
        m.routes.add(route = 10, by_sea = true, points = [
            (583, 738), (568, 719), (568, 715), (571, 669), (586, 647), (585, 629), (593, 613), (597, 591),
            (588, 554), (588, 539), (583, 526), (559, 498), (537, 489), (520, 467), (513, 452), (513, 444),
            (489, 433), (468, 425), (434, 423)
        ])
        m.routes.add(route = 11, points = [
            (396, 669), (401, 650), (403, 640), (400, 608), (395, 593), (388, 581), (390, 559), (393, 553),
            (397, 539), (402, 527), (403, 523), (405, 521), (409, 516), (413, 515), (420, 513), (431, 512),
            (444, 514), (465, 524), (472, 527), (482, 527), (491, 525), (498, 520), (504, 515), (504, 512),
            (494, 503), (486, 501), (465, 481), (463, 478), (444, 450), (437, 422)
        ])
        m.routes.add(route = 12, by_sea = true, points = [
            (801, 908), (787, 931), (770, 934), (763, 926), (759, 922), (757, 915), (743, 918), (720, 897),
            (718, 888), (700, 882), (691, 871), (676, 861), (673, 850), (651, 839), (653, 832), (642, 824),
            (631, 824), (613, 815), (597, 798), (596, 779), (588, 739), (567, 718), (570, 691), (574, 657),
            (584, 648), (585, 625), (593, 609), (594, 588), (588, 543), (586, 527), (562, 504), (531, 486),
            (510, 445), (464, 427), (441, 420)
        ])
        m.routes.add(route = 13, points = [
            (1147, 1342), (1103, 1318), (902, 1120), (762, 1036), (620, 895), (558, 765), (500, 598), (488, 555),
            (516, 524), (463, 483), (440, 433)
        ])
        m.routes.add(route = 20, by_sea = true, points = [
            (969, 27), (880, 61), (877, 90), (851, 235), (811, 315), (763, 338), (660, 356), (607, 336), (515, 336),
            (434, 389), (434, 423)
        ])
        m.routes.add(route = 21, by_sea = true, points = [
            (887, 89), (869, 115), (854, 202), (789, 311), (633, 324), (515, 332), (435, 389), (435, 429)
        ])

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.empire_map = 0
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hyksos

        t.empty_event_list = true

        t.chained_group("bricks_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1002, event = EventType.reputation_decrease, amount = 6, months = 2)

        t.calendar.add(tag = 3000, event = EventType.request, year = 1, month = Month.may, every_year = true,
            resource = Resource.bricks, amount = 11, months = 12, ok = 1001, refused = 1002, late = 1002,
            done = "bricks_recurring_last_year")
        t.calendar.add(tag = 3100, event = EventType.clay_pit_flood, year = 6, month = Month.june, every_year = true,
            amount = 5, done = "clay_flood_last_year")
        t.calendar.add(tag = 3200, event = EventType.gold_mine_collapse, year = 6, month = Month.may,
            every_year = true, amount = 6, done = "gold_collapse_last_year")
        t.calendar.add(tag = 3300, event = EventType.contaminated_water, year = 3, month = Month.october,
            every_year = true, amount = 8, done = "contaminated_last_year")

        t.raids.add(key = "i6", id = 6, year = 8, month = Month.january, invader = EventInvader.beduins, size = 19,
            months = 18, point_range = int2(1, 2), recurring = true)
    }

    function create_groups() {
    }

    function run_event(row : mission_event_t; tag : int) {
        super.create_groups()
        super.run_event(row, tag)
    }
}
