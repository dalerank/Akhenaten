module m_019_bahariya

require mission_base

// Mission 19 — Bahariya Oasis, "The Western Desert". Rank 6 (Royal Governor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - The original's raids name a generic "enemy"; they use the scenario enemy (Libyan).
// - The map has no invasion, river or disembark points, so raids come in by the map exit.
// - Raids 0, 1 and 4 start rows 1 and 2, which also have a date of their own: only a raid can do that.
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

        t.invasion(0, EventInvader.enemy, 8, year = 5, month = Month.october, point = 1, ok = 1)
        t.invasion(1, EventInvader.enemy, 16, year = 7, month = Month.may, months = 2, point = 1,
            target = EventAttack.food, ok = 2)
        t.demand_rises(2, Resource.timber, year = 8, city = "On")
        t.invasion(3, EventInvader.beduins, 16, year = 8, month = Month.november, months = 2, point = 8,
            target = EventAttack.food)
        t.invasion(4, EventInvader.enemy, 32, year = 9, month = Month.march, months = 12, point = 3,
            target = EventAttack.vaults, ok = 2)
        t.invasion(5, EventInvader.enemy, 64, year = 11, month = Month.july, months = 2, point = 2,
            target = EventAttack.best_buildings)
        t.price(6, Resource.timber, amount_range = int2(5, 10), year = 11, month = Month.october)
        t.invasion(7, EventInvader.beduins, 32, year = 12, month = Month.april, months = 2, point = 7,
            target = EventAttack.food)
        t.demand_falls(8, Resource.grain, year = 13, month = Month.august, city = "Iunet")
        t.invasion(9, EventInvader.beduins, 64, year = 14, months = 2, point = 7, point_range = int2(6, 8),
            target = EventAttack.food)
        t.event(10, EventType.land_trade_problem, year = 14, month = Month.december)
        t.invasion(11, EventInvader.enemy, 80, year = 17, month = Month.may, months = 2, point = 1,
            point_range = int2(1, 4), target = EventAttack.troops)
        t.invasion(12, EventInvader.beduins, 32, year = 17, month = Month.october, months = 2, point = 7,
            point_range = int2(4, 8), target = EventAttack.food)
        t.invasion(13, EventInvader.enemy, 96, year = 21, month = Month.march, months = 2, point = 1,
            point_range = int2(1, 4), target = EventAttack.vaults)
        t.invasion(14, EventInvader.enemy, 48, year = 22, month = Month.february, months = 2, point = 3,
            point_range = int2(1, 4), target = EventAttack.best_buildings)
        t.invasion(15, EventInvader.beduins, 32, year = 22, month = Month.july, months = 2, point = 5,
            point_range = int2(4, 8), target = EventAttack.food)
        t.event(16, EventType.contaminated_water, year_range = int2(24, 48), month = Month.september,
            recurring = true)
        t.invasion(17, EventInvader.enemy, 80, year = 26, month = Month.april, months = 2, point = 3,
            point_range = int2(1, 4), target = EventAttack.troops)
        t.invasion(18, EventInvader.enemy, 48, year = 26, month = Month.november, recurring = true, months = 2,
            point = 2, point_range = int2(1, 4), target = EventAttack.food)
        t.invasion(19, EventInvader.beduins, 32, year = 27, month = Month.april, recurring = true, months = 2,
            point = 5, point_range = int2(4, 8), target = EventAttack.food)
        t.event(20, EventType.land_trade_problem, year = 27, month = Month.may)
        t.invasion(21, EventInvader.enemy, 64, year = 31, month = Month.february, months = 2, point = 3,
            point_range = int2(1, 4), target = EventAttack.vaults)
        t.invasion(22, EventInvader.enemy, 96, year = 31, month = Month.may, months = 2, point = 3,
            point_range = int2(1, 4), target = EventAttack.best_buildings)
        t.invasion(23, EventInvader.beduins, 48, year = 31, month = Month.november, recurring = true, months = 2,
            point = 4, point_range = int2(4, 8), target = EventAttack.food)
        t.invasion(24, EventInvader.enemy, 64, year_range = int2(35, 70), month = Month.june, recurring = true,
            months = 6, point = 2, point_range = int2(1, 4), target = EventAttack.food)
        t.invasion(25, EventInvader.pharaoh, amount_range = int2(60, 80), by_favour = true, months = 2, point = 1,
            point_range = int2(1, 8))
        t.invasion(26, EventInvader.enemy, amount_range = int2(8, 12), year = 2, months = 12, point = 2,
            point_range = int2(1, 8), target = EventAttack.best_buildings, ok = 27)
        t.gift(27, Resource.sandstone, 24, delay_range = int2(6, 9), sender = EventSender.pharaoh)
        t.city_status(28, EventSubtype.new_trade_route, year = 1, month = Month.february, city = "Dahshur")
    }
}
