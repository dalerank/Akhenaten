module m_018_rostja

require mission_base

// Mission 18 — Rostja (Giza), "The Great Pyramid and Sphinx". Rank 6 (Royal Governor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - All land points but (138, 136) are empty, so every raid comes there.
[mission(id = 18)]
struct Rostja : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Rostja"
        m.map_file = "data/maps/m_018_rostja.map"
        m.briefing_speech = "Voice/Mission/218_mission.mp3"
        m.victory_speech = "Voice/Mission/218_victory.mp3"

        m.choice_title = int2(144, 43)
        m.choice.add(id = 19, name = "Bahariya", tooltip = int2(144, 44), pos = int2(620, 420))
        m.choice.add(id = 20, name = "Djedu", tooltip = int2(144, 45), pos = int2(640, 480))

        m.player_rank = 6
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(10000, 6700, 5000, 3300, 2700)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.monuments = 53
        m.goals.kingdom = 50
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.mortuary,
            BuildingType.water_lift, BuildingType.irrigation_ditch, BuildingType.stonemasons_guild,
            BuildingType.carpenters_guild, BuildingType.bricklayers_guild, BuildingType.village_palace,
            BuildingType.hunting_lodge, BuildingType.work_camp, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.bricks_workshop, BuildingType.jewels_workshop, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.papyrus_workshop, BuildingType.weaver_workshop,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.figs_farm,
            BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.granite_quarry,
            BuildingType.clay_pit, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.small_stepped_pyramid, BuildingType.medium_stepped_pyramid, BuildingType.small_mastaba,
            BuildingType.medium_mastaba, BuildingType.pyramid_complex, BuildingType.medium_pyramid,
            BuildingType.sphinx, BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school,
            BuildingType.bandstand, BuildingType.pavillion, BuildingType.scribal_school
        ])
        m.init_resources.set([Resource.bricks])
        m.burial_provisions.set([
            (Resource.beer, 6), (Resource.gems, 6), (Resource.luxury_goods, 3), (Resource.timber, 18),
            (Resource.granite, 12)
        ])

        m.entry_point = int2(133, 120)
        m.exit_point = int2(9, 76)
        m.river_entry_point = int2(152, 101)
        m.river_exit_point = int2(88, 4)
        m.disembark_points.set([(-1, -1), (-1, -1), (110, 43)])
        m.invasion_points_land.set([(138, 136)])
        m.invasion_points_sea.set([(115, 53)])
        m.prey.add(tile = int2(47, 86))
        m.prey.add(tile = int2(19, 80))
        m.prey.add(tile = int2(62, 110))
        m.prey.add(tile = int2(107, 49))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Rostja", kind = EmpireCity.ours, idx = 9, pos = int2(494, 499),
            produces = [Resource.gamemeat, Resource.gems, Resource.stone], buys = [(Resource.limestone, NO_LIMIT)])
        m.cities.add(name = "On", kind = EmpireCity.egyptian_trading, idx = 8, pos = int2(572, 454), route = 1,
            cost_to_open = 500, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.clay, 4000), (Resource.reeds, 2500),
                (Resource.limestone, 4000)],
            buys = [(Resource.beer, 1500), (Resource.linen, 1500), (Resource.gems, 2500),
                (Resource.luxury_goods, 1500), (Resource.timber, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign_trading, idx = 1, pos = int2(891, 68), route = 2,
            cost_to_open = 1250, by_sea = true,
            sells = [(Resource.luxury_goods, 1500), (Resource.timber, 4000), (Resource.copper, 2500)],
            buys = [(Resource.gems, 1500), (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian, idx = 3, pos = int2(783, 892), route = 3,
            cost_to_open = 700, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.limestone, 2500), (Resource.granite, 2500), (Resource.copper, 2500)],
            buys = [(Resource.straw, 2500)])
        m.cities.add(name = "Dahshur", kind = EmpireCity.egyptian, idx = 2, pos = int2(576, 540), route = 4,
            cost_to_open = 100)
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 5, pos = int2(545, 487), route = 19,
            cost_to_open = 0, sells = [(Resource.stone, 2500), (Resource.beer, 2500)],
            buys = [(Resource.pottery, 2500), (Resource.papyrus, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 4, pos = int2(22, 341), route = 7)
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 0, pos = int2(766, 1345))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 7, pos = int2(797, 1011))
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 10, pos = int2(523, 539))
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian, idx = 28, pos = int2(398, 648))

        m.routes.add(route = 1, by_sea = true, points = [
            (586, 472), (571, 498), (577, 523), (588, 553), (592, 581), (599, 600), (599, 609), (588, 619),
            (576, 604), (560, 574), (558, 537), (524, 520)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (909, 84), (867, 132), (849, 222), (796, 331), (647, 348), (620, 387), (591, 400), (587, 422),
            (572, 436), (555, 480), (560, 495), (575, 524), (589, 576), (594, 610), (586, 613), (561, 570),
            (559, 538), (524, 517)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (798, 916), (776, 934), (760, 925), (760, 914), (747, 919), (722, 900), (719, 887), (703, 885),
            (677, 863), (676, 853), (655, 842), (656, 833), (642, 823), (633, 823), (626, 816), (611, 814),
            (594, 793), (594, 776), (585, 759), (584, 742), (567, 725), (569, 711), (570, 667), (584, 646),
            (584, 630), (599, 611), (574, 545), (515, 518), (515, 517)
        ])
        m.routes.add(route = 4, points = [(586, 559), (567, 558), (564, 548), (543, 536), (514, 521), (515, 520)])
        m.routes.add(route = 7, deviation = 40, points = [(22, 341), (494, 499)])
        m.routes.add(route = 19, deviation = 40, points = [(545, 487), (494, 499)])

        m.ornaments.add(pos = int2(527, 494), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(497, 542), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(609, 536), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(568, 589), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(722, 912), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(842, 1091), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(783, 1327), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(820, 888), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(594, 441), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(627, 551), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_giza"
        t.image_packs.set([
            Pack.enemy_libian, Pack.enemy_egyptian, Pack.mastaba, Pack.stepped_pyramid, Pack.pyramid
        ])
        t.empire_map = 18
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.libian

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_43(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.request(0, Resource.gamemeat, or_resources = [Resource.gems, Resource.luxury_goods],
            amount_range = int2(2, 6), year_range = int2(3, 8), month = Month.october, recurring = true, months = 9,
            city = "Buhen", sender = EventSender.pharaoh, ok = 1, refused = 2, late = 3)
        t.reputation(1, amount_range = int2(3, 5))
        t.reputation(2, amount_range = int2(-2, 0))
        t.reputation(3, 1)
        t.event(4, EventType.sea_trade_problem, year_range = int2(9, 15), month = Month.april)
        t.wages(5, -2, year = 11)
        t.price(6, Resource.stone, amount_range = int2(-19, -9), year = 15)
        t.price(7, Resource.limestone, amount_range = int2(5, 10), year = 17)
        t.demand_falls(8, Resource.timber, year = 19, city = "Byblos")
        t.price(9, Resource.timber, amount_range = int2(5, 10), year = 20)
        t.demand_falls(10, Resource.limestone, year = 23, city = "On")
        t.price(11, Resource.limestone, amount_range = int2(5, 10), year = 24)
        t.request(12, Resource.gamemeat, amount_range = int2(12, 18), year_range = int2(16, 20),
            month = Month.november, months = 18, subtype = EventSubtype.festival, city = "Buhen",
            sender = EventSender.pharaoh, ok = 13, refused = 2, late = 3)
        t.gift(13, Resource.limestone, amount_range = int2(8, 16), delay = 1, city = "Buhen",
            sender = EventSender.pharaoh)
        t.request(14, Resource.gems, amount_range = int2(10, 20), year_range = int2(21, 25), month = Month.october,
            months = 2, city = "Buhen", sender = EventSender.pharaoh, ok = 13, refused = 2, late = 3)
        t.gift(15, Resource.limestone, amount_range = int2(16, 24), year = 35, month = Month.december, city = "Buhen",
            sender = EventSender.pharaoh)
        t.request(16, Resource.gamemeat, or_resources = [Resource.luxury_goods, Resource.deben],
            amount_range = int2(12, 24), year_range = int2(40, 65), month = Month.may, recurring = true, months = 9,
            subtype = EventSubtype.festival, city = "Buhen", sender = EventSender.pharaoh, ok = 17, refused = 2,
            late = 3)
        t.gift(17, Resource.limestone, or_resources = [Resource.timber, Resource.grain], amount_range = int2(8, 24),
            delay = 1, city = "Buhen", sender = EventSender.pharaoh)
        t.invasion(18, EventInvader.pharaoh, 50, by_favour = true, months = 9, point = 1, ok = 40,
            ok_reason = EventReason.specific)
        t.request(19, Resource.gems, amount_range = int2(8, 12), year = 2, month = Month.june, months = 6,
            city = "Iunet", ok = 20, refused = 23)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.city_status(20, EventSubtype.new_trade_route, delay = 1, city = "Iunet", ok = 21)
        t.request(21, Resource.gamemeat, or_resources = [Resource.gems, Resource.luxury_goods],
            amount_range = int2(8, 16), delay_range = int2(5, 9), months = 9, city = "Iunet", ok = 22)
        t.gift(22, Resource.copper, amount_range = int2(12, 24), delay = 1, city = "Iunet", refused = 21, late = 21)
        t.reputation(23, amount_range = int2(-5, -2), delay = 1, city = "Iunet", ok = 24)
        t.request(24, Resource.gems, or_resources = [Resource.luxury_goods], amount_range = int2(10, 15),
            delay_range = int2(3, 6), months = 6, city = "Iunet", ok = 20, refused = 23, late = 25)
        t.reputation(25, 1, delay = 1, city = "Iunet", ok = 24)
        t.invasion(26, EventInvader.enemy, amount_range = int2(6, 12), year = 5, month = Month.august, months = 10,
            point = 4, point_range = int2(1, 8), target = EventAttack.best_buildings)
        t.request(27, Resource.gems, amount_range = int2(12, 16), year = 7, months = 3,
            subtype = EventSubtype.city_generic_trouble, city = "Kyrene", ok = 28, refused = 29, late = 29)
        t.message(28, EventSubtype.msg_acknowledgement, delay = 1, city = "Kyrene")
        t.invasion(29, EventInvader.enemy, amount_range = int2(8, 16), delay_range = int2(6, 10), months = 6,
            point = 5, point_range = int2(1, 8), target = EventAttack.vaults)
        t.request(30, Resource.troops, amount_range = int2(32, 48), year = 8, month = Month.april, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Dahshur", ok = 31, refused = 35, late = 33,
            defeat = 35)
        t.reputation(31, amount_range = int2(3, 5), delay = 1, city = "Dahshur", ok = 32)
        t.city_status(32, EventSubtype.new_trade_route, delay = 1, city = "Dahshur")
        t.event(33, EventType.sea_trade_problem, delay_range = int2(2, 4), ok = 34)
        t.request(34, Resource.troops, amount_range = int2(32, 64), delay_range = int2(3, 9), months = 8,
            subtype = EventSubtype.city_asks_for_troops, city = "Dahshur", ok = 32, refused = 35, late = 33,
            defeat = 35)
        t.invasion(35, EventInvader.enemy, amount_range = int2(8, 16), delay_range = int2(6, 9), months = 9,
            point = 7, point_range = int2(1, 8), target = EventAttack.food, ok = 34)
        t.request(36, Resource.gamemeat, or_resources = [Resource.luxury_goods, Resource.gems],
            amount_range = int2(8, 16), year_range = int2(12, 20), month = Month.september, recurring = true,
            months = 8, cities = ["On", "Byblos", "Iunet"], ok = 1, refused = 2, late = 3)
        t.invasion(37, EventInvader.enemy, amount_range = int2(8, 16), year_range = int2(22, 28),
            month = Month.november, recurring = true, months = 2, point = 3, point_range = int2(1, 8),
            target = EventAttack.food, ok = 3)
        t.request(38, Resource.pottery, or_resources = [Resource.beer, Resource.timber], amount_range = int2(8, 12),
            year_range = int2(30, 40), month = Month.may, recurring = true, months = 9, city = "Men-nefer",
            sender = EventSender.pharaoh, ok = 39, refused = 2, late = 3)
        t.gift(39, Resource.pottery, or_resources = [Resource.limestone, Resource.linen], amount_range = int2(4, 12),
            delay_range = int2(2, 4), city = "Men-nefer", sender = EventSender.pharaoh)
    }

    function events_40_to_43(var t : mission_timeline_t) {
        t.invasion(40, EventInvader.pharaoh, 20, point = 3, ok = 41, ok_reason = EventReason.specific)
        t.invasion(41, EventInvader.pharaoh, 50, point = 8)
        t.city_status(42, EventSubtype.new_trade_route, year = 5, month = Month.may, city = "Iunet")
        t.city_status(43, EventSubtype.new_trade_route, year = 15, month = Month.june, city = "Dahshur")
    }
}
