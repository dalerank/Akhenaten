module m_018_rostja

require mission_base

// Mission 18 — Rostja (Giza), "The Great Pyramid and Sphinx". Rank 6 (Royal Governor).
//
// - The original's Iunet route events name Nekhen, which has no route on this map; they open Iunet.
// - A chained request can be sent only once, so a refused or lost troops request brings a new one (4100 + n) and its
//   own kingdom penalty (4200 + n); the new request comes when the raid that follows the refusal attacks.
// - In the original gems 21 lead to the copper gift 22 and late luxury goods 24 to event 25. Here these two links are
//   missing, so 22 and 25 never come.
// - All land points but (138, 136) are empty, so every raid comes there.
// - Tags: 1000 + i chained events and requests, 2000 + i calendar events, 3000 + i * 100 + year yearly events,
//   7000 + i Pharaoh's army; i and the raid ids are event indices of the original scenario.
[mission(id = 18)]
struct Rostja : MissionBase {
    troops_rearm_seq : int = 0
    troops_kr_seq : int = 0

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
            BuildingType.clay_pit, BuildingType.low_bridge, BuildingType.ferry, BuildingType.small_stepped_pyramid,
            BuildingType.medium_stepped_pyramid, BuildingType.small_mastaba, BuildingType.medium_mastaba,
            BuildingType.pyramid_complex, BuildingType.medium_pyramid, BuildingType.sphinx,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.pavillion, BuildingType.scribal_school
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

        t.invasion(0, EventInvader.pharaoh, 50, tag = 7018, by_favour = true, months = 9, point = 1, ok = 1,
            ok_reason = EventReason.specific)
        t.invasion(1, EventInvader.pharaoh, 20, tag = 7040, point = 3, ok = 2, ok_reason = EventReason.specific)
        t.invasion(2, EventInvader.pharaoh, 50, tag = 7041, point = 8)

        t.chained.reputation(4200, -2)
        t.chained.request(4100, Resource.troops, 47, months = 8, subtype = EventSubtype.city_asks_for_troops,
            city = "Men-nefer", sender = EventSender.city, ok = 1032, late = 1033, defeat = 1035)

        t.chained_group("shared_kr_leaves_wired")
        t.chained.reputation(1001, 4)
        t.chained.reputation(1002, -1)
        t.chained.reputation(1003, 1)

        t.chained_group("gems_ladder_leaves_wired")
        t.chained.city_status(1020, EventSubtype.new_trade_route, city = "Men-nefer", ok = 1021)
        t.chained.request(1021, Resource.gems, 14, months = 9, sender = EventSender.city)
        t.chained.gift(1022, Resource.copper, 23, refused = 1021, late = 1021)
        t.chained.reputation(1023, -5, ok = 1024)
        t.chained.request(1024, Resource.luxury_goods, 11, months = 6, sender = EventSender.city, ok = 1020,
            refused = 1023)
        t.chained.reputation(1025, 1, ok = 1024)

        t.chained_group("pharaoh_gift_leaves_wired")
        t.chained.gift(1013, Resource.limestone, 14)
        t.chained.gift(1017, Resource.timber, 14)
        t.chained.gift(1039, Resource.pottery, 7)
        t.chained.message(1028, EventSubtype.msg_acknowledgement, city = "Nekhen")
        t.chained.reputation(1029, -1)

        t.chained_group("troops_chain_leaves_wired")
        t.chained.reputation(1031, 3, ok = 1032)
        t.chained.city_status(1032, EventSubtype.new_trade_route, city = "Iunet")
        t.chained.event(1033, EventType.sea_trade_problem, ok = 1034)
        t.chained.invasion(1035, 0, months = 2)
        t.chained.request(1034, Resource.troops, 47, months = 8, subtype = EventSubtype.city_asks_for_troops,
            city = "Men-nefer", sender = EventSender.city, ok = 1032, late = 1033, defeat = 1035)

        t.gate("gems_recurring", Resource.gems)
        t.gate("gamemeat_pharaoh_recurring", Resource.gamemeat)
        t.gate("gamemeat_city_recurring", Resource.gamemeat)
        t.gate("timber_recurring", Resource.timber)

        t.calendar.request(3000, Resource.gems, 5, year = 3, month = Month.october, every_year = true,
            or_later = true, months = 9, sender = EventSender.pharaoh, ok = 1001, refused = 1002, late = 1003,
            gate = "gems_recurring", done = "event0_gems_last_year")
        t.calendar.event(2004, EventType.sea_trade_problem, year = 11, month = Month.april, or_later = true,
            done = "event4_sea_done")
        t.calendar.wages(2005, -2, year = 11, month = Month.january, or_later = true, done = "event5_wage_done")
        t.calendar.price(2006, Resource.stone, -15, year = 15, month = Month.january, or_later = true,
            done = "event6_price_done")
        t.calendar.price(2007, Resource.limestone, 7, year = 17, month = Month.january, or_later = true,
            done = "event7_price_done")
        t.calendar.demand_falls(2008, Resource.timber, year = 19, month = Month.january, or_later = true,
            city = "Kyrene", done = "event8_demand_done")
        t.calendar.price(2009, Resource.timber, 5, year = 20, month = Month.january, or_later = true,
            done = "event9_price_done")
        t.calendar.demand_falls(2010, Resource.limestone, year = 23, month = Month.january, or_later = true,
            done = "event10_demand_done")
        t.calendar.price(2011, Resource.limestone, 6, year = 24, month = Month.january, or_later = true,
            done = "event11_price_done")
        t.calendar.request(2012, Resource.gamemeat, 12, year = 16, month = Month.november, or_later = true,
            months = 18, subtype = EventSubtype.festival, sender = EventSender.pharaoh, ok = 1013, refused = 1002,
            late = 1003, done = "event12_gamemeat_done")
        t.calendar.request(2014, Resource.gems, 16, year = 22, month = Month.october, or_later = true, months = 2,
            sender = EventSender.pharaoh, ok = 1013, refused = 1002, late = 1003, done = "event14_gems_done")
        t.calendar.gift(2015, Resource.limestone, 19, year = 35, month = Month.december, or_later = true,
            done = "event15_gift_done")
        t.calendar.request(4600, Resource.gamemeat, 15, year = 44, month = Month.may, every_year = true,
            or_later = true, months = 9, subtype = EventSubtype.festival, sender = EventSender.pharaoh, ok = 1017,
            refused = 1002, late = 1003, gate = "gamemeat_pharaoh_recurring", done = "event16_gamemeat_last_year")
        t.calendar.request(2019, Resource.gems, 10, year = 2, month = Month.june, or_later = true, months = 6,
            sender = EventSender.city, ok = 1020, refused = 1023, done = "event19_gems_done")
        t.calendar.request(2027, Resource.gems, 13, year = 7, month = Month.january, or_later = true, months = 3,
            subtype = EventSubtype.city_generic_trouble, sender = EventSender.city, ok = 1028, refused = 1029,
            late = 1029, done = "event27_gems_done")
        t.calendar.request(2030, Resource.troops, 40, year = 8, month = Month.april, or_later = true, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Men-nefer", sender = EventSender.city, ok = 1031,
            late = 1033, defeat = 1035, done = "event30_troops_done")
        t.calendar.request(6600, Resource.gamemeat, 15, year = 12, month = Month.september, every_year = true,
            or_later = true, months = 8, sender = EventSender.city, ok = 1001, refused = 1002, late = 1003,
            gate = "gamemeat_city_recurring", done = "event36_gamemeat_last_year")
        t.calendar.request(6800, Resource.timber, 10, year = 35, month = Month.may, every_year = true,
            or_later = true, months = 9, sender = EventSender.pharaoh, ok = 1039, refused = 1002, late = 1003,
            gate = "timber_recurring", done = "event38_timber_last_year")
        t.calendar.city_status(2042, EventSubtype.new_trade_route, year = 5, month = Month.may, or_later = true,
            city = "Iunet", done = "event42_trade_done")
        t.calendar.city_status(2043, EventSubtype.new_trade_route, year = 15, month = Month.june, or_later = true,
            city = "Iunet", done = "event43_trade_done")

        t.raid(26, EventInvader.enemy, 6, year = 5, month = Month.august, months = 10, point_range = int2(1, 8),
            target = EventAttack.best_buildings)
        t.raid(29, EventInvader.enemy, 11, months = 6, point_range = int2(1, 8), target = EventAttack.vaults)
        t.raid(35, EventInvader.enemy, 9, months = 9, point_range = int2(1, 8), target = EventAttack.food)
        t.raid(37, EventInvader.enemy, 10, year = 26, month = Month.november, recurring = true, months = 2,
            point_range = int2(1, 8), target = EventAttack.food, fires = 1003)
    }

    function on_raid(id, seq : int) {
        if (id == 35) {
            self.fire(4100 + troops_rearm_seq)
        }
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 2027 && outcome != RequestOutcome.ok) {
            self.schedule_raid("i29", 8)
        } elif (outcome == RequestOutcome.refused && (tag == 2030 || tag == 1034 || tag / 100 == 41)) {
            self.troops_refused()
        }
    }

    function troops_refused() {
        troops_kr_seq += 1
        self.run_event(plan.chained[0], 4200 + troops_kr_seq)
        troops_rearm_seq += 1
        let request & = unsafe(plan.chained[1])
        request.create(4100 + troops_rearm_seq, true)
        request.link(4100 + troops_rearm_seq)
        self.schedule_raid("i35", 7)
    }
}
