module m_019_bahariya

require mission_base

// Mission 19 — Bahariya Oasis, "The Western Desert". Rank 6 (Royal Governor).
//
// - The original's raids name a generic "enemy"; they use the scenario enemy (Libyan).
// - The map has no invasion, river or disembark points, so raids come in by the map exit.
// - The army attacks "months" after the date of the raid, with warnings in between. A recurring raid comes back each
//   time its army is gone.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 4600 + year contaminated water,
//   7000 + i Pharaoh's army; i and the raid ids are event indices of the original scenario.
[mission(id = 19)]
struct Bahariya : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Bahariya"
        m.map_file = "data/maps/m_019_bahariya.map"
        m.briefing_speech = "Voice/Mission/219_mission.mp3"
        m.victory_speech = "Voice/Mission/219_victory.mp3"

        m.choice_title = int2(144, 46)
        m.choice.add(id = 21, name = "Dunqul", tooltip = int2(144, 47), pos = int2(620, 420))
        m.choice.add(id = 22, name = "Dakhla", tooltip = int2(144, 48), pos = int2(640, 480))

        m.player_rank = 6
        m.initial_funds.set(15000, 7500, 7500, 7500, 5625)
        m.rescue_loans.set(5000, 3300, 2500, 1700, 1300)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 3000
        m.goals.culture = 15
        m.goals.prosperity = 25
        m.goals.monuments = 13
        m.goals.kingdom = 40
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.low_bridge, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician,
            BuildingType.dentist, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.hunting_lodge,
            BuildingType.work_camp, BuildingType.wood_cutters, BuildingType.stonemasons_guild,
            BuildingType.carpenters_guild, BuildingType.small_statue, BuildingType.medium_statue,
            BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.jewels_workshop, BuildingType.weaver_workshop,
            BuildingType.papyrus_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_seth, BuildingType.clay_pit,
            BuildingType.sun_temple, BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school,
            BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school
        ])

        m.entry_point = int2(137, 67)
        m.exit_point = int2(84, 14)
        m.predators.add(tile = int2(92, 64))
        m.prey.add(tile = int2(69, 70))
        m.prey.add(tile = int2(93, 97))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.ours, idx = 1, pos = int2(372, 654),
            produces = [Resource.gamemeat, Resource.timber])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 3,
            cost_to_open = 800,
            sells = [(Resource.grain, 2500), (Resource.straw, 1500), (Resource.flax, 2500), (Resource.linen, 1500),
                (Resource.gems, 1500), (Resource.granite, 4000), (Resource.sandstone, 4000)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 1500), (Resource.reeds, 2500),
                (Resource.papyrus, 1500)])
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(783, 892), route = 2,
            cost_to_open = 600,
            sells = [(Resource.meat, 2500), (Resource.clay, 2500), (Resource.pottery, 1500),
                (Resource.limestone, 4000), (Resource.granite, 4000), (Resource.copper, 4000)],
            buys = [(Resource.straw, 1500)])
        m.cities.add(name = "On", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(572, 454), route = 1,
            cost_to_open = 400,
            sells = [(Resource.meat, 1500), (Resource.clay, 2500), (Resource.reeds, 4000),
                (Resource.limestone, 2500)],
            buys = [(Resource.beer, 4000), (Resource.linen, 2500), (Resource.gems, 1500),
                (Resource.luxury_goods, 1500), (Resource.timber, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Serabit Khadim", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(801, 552),
            route = 4, cost_to_open = 950,
            sells = [(Resource.gems, 2500), (Resource.luxury_goods, 1500), (Resource.copper, 2500)],
            buys = [(Resource.grain, 4000), (Resource.clay, 4000)])
        m.cities.add(name = "Dahshur", kind = EmpireCity.egyptian, idx = 4, pos = int2(578, 525), route = 17,
            cost_to_open = 290)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 9, pos = int2(542, 477), route = 19)
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 2, pos = int2(766, 1345), by_sea = true)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 3, pos = int2(891, 68), by_sea = true)
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian, idx = 5, pos = int2(795, 1191),
            by_sea = true)
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian, idx = 6, pos = int2(534, 626), by_sea = true)
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian, idx = 8, pos = int2(626, 1119),
            by_sea = true)
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 11, pos = int2(797, 1011), by_sea = true)
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 13, pos = int2(523, 539), by_sea = true)

        m.routes.add(route = 1, points = [
            (592, 478), (610, 519), (607, 562), (611, 591), (608, 620), (600, 637), (592, 656), (581, 674),
            (553, 677), (427, 680), (396, 681)
        ])
        m.routes.add(route = 2, points = [
            (802, 911), (775, 922), (764, 909), (730, 881), (691, 850), (663, 827), (634, 808), (619, 804),
            (603, 813), (589, 811), (579, 798), (553, 740), (537, 725), (526, 721), (503, 713), (396, 684)
        ])
        m.routes.add(route = 3, points = [
            (885, 1172), (871, 1141), (869, 1100), (858, 1066), (849, 1042), (837, 1028), (808, 998), (749, 934),
            (652, 858), (586, 818), (565, 790), (547, 747), (541, 738), (529, 734), (448, 704), (395, 686)
        ])
        m.routes.add(route = 4, points = [
            (813, 565), (784, 565), (763, 556), (742, 545), (729, 520), (722, 503), (711, 493), (699, 491),
            (686, 500), (677, 525), (677, 547), (693, 576), (715, 603), (718, 619), (717, 630), (707, 647),
            (695, 663), (676, 684), (656, 697), (638, 706), (611, 703), (583, 706), (546, 706), (502, 699),
            (394, 681)
        ])
        m.routes.add(route = 17, points = [
            (593, 545), (576, 551), (568, 559), (565, 575), (564, 589), (556, 602), (540, 609), (523, 617),
            (498, 627), (468, 629), (460, 632), (446, 640), (431, 651), (423, 655), (417, 659), (396, 668)
        ])
        m.routes.add(route = 19, deviation = 40, points = [(542, 477), (372, 654)])

        m.ornaments.add(pos = int2(519, 491), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(498, 551), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(602, 443), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(611, 527), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(571, 594), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(511, 520), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(482, 507), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(821, 886), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(844, 1087), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(720, 913), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(785, 1327), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(631, 544), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_bahariya_oasis"
        t.image_packs.set([
            Pack.enemy_libian, Pack.enemy_egyptian, Pack.sun_temple_1, Pack.sun_temple_2, Pack.sun_temple_3,
            Pack.sun_temple_extra
        ])
        t.empire_map = 18
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.libian

        t.scenario_events.add(tag = 7025, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 76,
            amount_range = int2(60, 80), months = 2, point = 1, point_range = int2(1, 8))

        t.chained.add(tag = 1002, event = EventType.demand_increase, resource = Resource.timber, amount = 10)
        t.chained_group("gift_sandstone_wired")
        t.chained.add(tag = 1027, event = EventType.gift_from_pharaoh, resource = Resource.sandstone, amount = 24,
            months = 2)

        t.calendar.add(tag = 2002, event = EventType.demand_increase, year = 8, month = Month.january,
            resource = Resource.timber, amount = 10, done = "event2_demand_done")
        t.calendar.add(tag = 2006, event = EventType.price_increase, year = 11, month = Month.october,
            resource = Resource.timber, amount = 5, done = "event6_price_done")
        t.calendar.add(tag = 2008, event = EventType.demand_decrease, year = 13, month = Month.august,
            resource = Resource.grain, amount = 8, done = "event8_demand_done")
        t.calendar.add(tag = 2010, event = EventType.land_trade_problem, year = 14, month = Month.december,
            amount = 9, done = "event10_trade_done")
        t.calendar.add(tag = 2020, event = EventType.land_trade_problem, year = 27, month = Month.may, amount = 9,
            done = "event20_trade_done")
        t.calendar.add(tag = 2028, event = EventType.city_status_change, year = 1, month = Month.february,
            amount = 8, subtype = EventSubtype.new_trade_route, city = "Dahshur", done = "event28_trade_done")
        t.calendar.add(tag = 4600, event = EventType.contaminated_water, year = 39, month = Month.september,
            every_year = true, amount = 7, done = "event16_water_last_year")

        t.raids.add(key = "i0", id = 0, year = 5, month = Month.october, size = 8, point = 1, next = "i1_copy",
            next_delay = 7)
        t.raids.add(key = "i1", id = 1, year = 7, month = Month.may, size = 16, months = 2, point = 1,
            target = EventAttack.food, fires = 1002)
        t.raids.add(key = "i3", id = 3, year = 8, month = Month.november, invader = EventInvader.beduins, size = 16,
            months = 2, point = 8, target = EventAttack.food)
        t.raids.add(key = "i4", id = 4, year = 9, month = Month.march, size = 32, months = 12, point = 3,
            target = EventAttack.vaults, fires = 1002)
        t.raids.add(key = "i5", id = 5, year = 11, month = Month.july, size = 64, months = 2, point = 2,
            target = EventAttack.best_buildings)
        t.raids.add(key = "i7", id = 7, year = 12, month = Month.april, invader = EventInvader.beduins, size = 32,
            months = 2, point = 7, target = EventAttack.food)
        t.raids.add(key = "i9", id = 9, year = 14, month = Month.january, invader = EventInvader.beduins, size = 64,
            months = 2, point_range = int2(6, 8), target = EventAttack.food)
        t.raids.add(key = "i11", id = 11, year = 17, month = Month.may, size = 80, months = 2,
            point_range = int2(1, 4), target = EventAttack.troops)
        t.raids.add(key = "i12", id = 12, year = 17, month = Month.october, invader = EventInvader.beduins,
            size = 32, months = 2, point_range = int2(4, 8), target = EventAttack.food)
        t.raids.add(key = "i13", id = 13, year = 21, month = Month.march, size = 96, months = 2,
            point_range = int2(1, 4), target = EventAttack.vaults)
        t.raids.add(key = "i14", id = 14, year = 22, month = Month.february, size = 48, months = 2,
            point_range = int2(1, 4), target = EventAttack.best_buildings)
        t.raids.add(key = "i15", id = 15, year = 22, month = Month.july, invader = EventInvader.beduins, size = 32,
            months = 2, point_range = int2(4, 8), target = EventAttack.food)
        t.raids.add(key = "i17", id = 17, year = 26, month = Month.april, size = 80, months = 2,
            point_range = int2(1, 4), target = EventAttack.troops)
        t.raids.add(key = "i18", id = 18, year = 26, month = Month.november, size = 48, months = 2,
            point_range = int2(1, 4), target = EventAttack.food, recurring = true)
        t.raids.add(key = "i19", id = 19, year = 27, month = Month.april, invader = EventInvader.beduins, size = 32,
            months = 2, point_range = int2(4, 8), target = EventAttack.food, recurring = true)
        t.raids.add(key = "i21", id = 21, year = 31, month = Month.february, size = 64, months = 2,
            point_range = int2(1, 4), target = EventAttack.vaults)
        t.raids.add(key = "i22", id = 22, year = 31, month = Month.may, size = 96, months = 2,
            point_range = int2(1, 4), target = EventAttack.best_buildings)
        t.raids.add(key = "i23", id = 23, year = 31, month = Month.november, invader = EventInvader.beduins,
            size = 48, months = 2, point_range = int2(4, 8), target = EventAttack.food, recurring = true)
        t.raids.add(key = "i24", id = 24, year = 46, month = Month.june, size = 64, months = 6,
            point_range = int2(1, 4), target = EventAttack.food, recurring = true)
        t.raids.add(key = "i26", id = 26, year = 2, month = Month.january, size = 8, months = 12,
            point_range = int2(1, 8), target = EventAttack.best_buildings, fires = 1027)
        t.raids.add(key = "i1_copy", id = 41, size = 16, months = 2, point = 1, target = EventAttack.food,
            fires = 1002)
    }
}
