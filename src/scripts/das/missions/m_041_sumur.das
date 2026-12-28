module m_041_sumur

require mission_base

let KINGDOM_UP_4 = 1
let KINGDOM_UP_1 = 2
let KINGDOM_DOWN_3 = 3
let LETTUCE_21 = 4
let LETTUCE_14 = 5
let LETTUCE_12 = 6
let GRANITE_8 = 7
let GRAIN_15 = 8

// Mission 41 — Sumur, "Lands of the Levant". Rank 6 (Royal Governor).
//
// - The only land point takes the raids of every point.
// - An event that another one starts can run only once, so the answers to yearly requests are sent as new events: the
//   rows before the first group, with a new tag each time.
// - Both timber requests come in March: the one of Qadesh stops after year 15, so that the one of Men-nefer can start.
// - The event*_armed fields say that a yearly event has begun. Nothing reads them, they are part of the saves.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 3000 + i * 100 + year yearly
//   events, 7100 + year the copper request after the yearly gift, 8000 + kr_seq kingdom changes, 8500 + gift_seq
//   gifts, 7030 Pharaoh's army; i and the raid ids are event indices of the original scenario.
// - In the original 1010 goes on to 1012 whatever the answer; here this link has never worked.
[mission(id = 41)]
struct Sumur : MissionBase {
    event5_gift_armed : bool = false
    event6_timber_armed : bool = false
    event13_water_armed : bool = false
    event16_oil_armed : bool = false
    event24_timber_armed : bool = false
    inv_lost_qadesh_done : bool = false
    kr_seq : int = 0
    gift_seq : int = 0

    function config(var m : mission_config_t) {
        m.title = "Sumur"
        m.map_file = "data/maps/m_041_sumur.map"
        m.briefing_speech = "Voice/Mission/C41_mission.mp3"
        m.victory_speech = "Voice/Mission/C41_victory.mp3"
        m.next_mission = 42

        m.player_rank = 6
        m.initial_funds.set(11000, 5500, 5500, 5500, 4125)
        m.rescue_loans.set(3000, 2000, 1500, 1000, 800)
        m.debt_interest.set(5, 7, 9, 11, 13)

        m.goals.population = 3000
        m.goals.culture = 35
        m.goals.prosperity = 40
        m.goals.monuments = 6
        m.goals.kingdom = 90
        m.goals.housing_level = 14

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
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.dock,
            BuildingType.shipwright, BuildingType.transport_wharf, BuildingType.fishing_wharf,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.grain_farm, BuildingType.barley_farm,
            BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm, BuildingType.clay_pit,
            BuildingType.reed_gatherer, BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.temple_ra,
            BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library,
            BuildingType.small_obelisk
        ])

        m.entry_point = int2(108, 101)
        m.exit_point = int2(108, 40)
        m.river_entry_point = int2(71, 135)
        m.river_exit_point = int2(21, 89)
        m.disembark_points.set([(30, 85), (50, 99)])
        m.fishing_points.set([(56, 121), (82, 117), (76, 102), (74, 118)])
        m.invasion_points_land.set([(54, 72)])
        m.invasion_points_sea.set([(16, 134)])
        m.predators.add(tile = int2(113, 63))
        m.predators.add(tile = int2(73, 24))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Sumur", kind = EmpireCity.ours, idx = 32, pos = int2(876, 34),
            produces = [Resource.fish, Resource.timber, Resource.copper])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(575, 494),
            route = 1, cost_to_open = 850, by_sea = true,
            sells = [(Resource.grain, 4000), (Resource.chickpeas, 4000), (Resource.pottery, 2500),
                (Resource.flax, 2500), (Resource.papyrus, 4000)],
            buys = [(Resource.weapons, 2500), (Resource.luxury_goods, 2500), (Resource.timber, 1500),
                (Resource.oil, 2500)])
        m.cities.add(name = "Rowarty", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(612, 389), route = 2,
            cost_to_open = 625, by_sea = true,
            sells = [(Resource.lettuce, 2500), (Resource.pottery, 1500), (Resource.beer, 2500),
                (Resource.linen, 2500)],
            buys = [(Resource.gems, 1500), (Resource.timber, 1500), (Resource.copper, 1500)])
        m.cities.add(name = "Waset", kind = EmpireCity.pharaoh_trading, idx = 11, pos = int2(818, 924), route = 4,
            cost_to_open = 1600, by_sea = true,
            sells = [(Resource.grain, 2500), (Resource.flax, 2500), (Resource.granite, 2500)],
            buys = [(Resource.weapons, 2500), (Resource.timber, 1500), (Resource.oil, 4000)])
        m.cities.add(name = "Timna", kind = EmpireCity.foreign_trading, idx = 31, pos = int2(898, 469), route = 6,
            cost_to_open = 450, sells = [(Resource.gems, 2500), (Resource.copper, 4000)],
            buys = [(Resource.chickpeas, 2500), (Resource.linen, 2500), (Resource.timber, 1500)])
        m.cities.add(name = "Jericho", kind = EmpireCity.foreign_trading, idx = 29, pos = int2(901, 253), route = 7,
            cost_to_open = 210, sells = [(Resource.luxury_goods, 2500), (Resource.oil, 2500)],
            buys = [(Resource.linen, 2500)])
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign_trading, idx = 8, pos = int2(965, 22), route = 9,
            cost_to_open = 65, is_open = true, sells = [(Resource.luxury_goods, 2500), (Resource.oil, 1500)],
            buys = [(Resource.linen, 1500), (Resource.papyrus, 1500)])
        m.cities.add(name = "Enkomi", kind = EmpireCity.foreign_trading, idx = 30, pos = int2(692, 56), route = 10,
            cost_to_open = 185, by_sea = true,
            sells = [(Resource.timber, 2500), (Resource.copper, 2500), (Resource.oil, 2500)],
            buys = [(Resource.linen, 2500), (Resource.granite, 2500)])
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.foreign, idx = 0, pos = int2(425, 653))
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.foreign, idx = 1, pos = int2(334, 1056))
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian, idx = 2, pos = int2(594, 551))
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 3, pos = int2(175, 131))
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 5, pos = int2(578, 720))
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign, idx = 7, pos = int2(1133, 1325))
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 10, pos = int2(861, 152))

        m.routes.add(route = 1, by_sea = true, points = [
            (572, 518), (555, 478), (567, 442), (556, 414), (563, 399), (563, 379), (573, 350), (598, 331),
            (672, 356), (718, 338), (767, 338), (814, 310), (845, 266), (866, 135), (871, 96), (887, 65)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (631, 392), (639, 356), (676, 362), (719, 344), (770, 343), (820, 316), (853, 268), (858, 202),
            (871, 131), (883, 64)
        ])
        m.routes.add(route = 3, by_sea = true, points = [
            (592, 562), (587, 539), (584, 523), (573, 514), (569, 504), (559, 498), (555, 475), (573, 430),
            (587, 420), (593, 398), (616, 388), (623, 366), (651, 342), (710, 333), (764, 327), (804, 304),
            (838, 260), (854, 133), (877, 63)
        ])
        m.routes.add(route = 4, by_sea = true, points = [
            (825, 945), (827, 927), (812, 906), (790, 917), (777, 935), (756, 915), (745, 918), (720, 895),
            (716, 886), (699, 880), (676, 857), (650, 827), (610, 812), (596, 791), (593, 774), (580, 744),
            (567, 722), (569, 668), (581, 644), (601, 607), (591, 580), (585, 517), (562, 497), (552, 475),
            (544, 454), (541, 432), (532, 418), (522, 393), (521, 347), (541, 334), (596, 327), (643, 337),
            (756, 321), (799, 297), (830, 254), (846, 133), (876, 60), (879, 61)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (1168, 1333), (1178, 1315), (1164, 1253), (1097, 1072), (1025, 913), (891, 724), (852, 686), (722, 561),
            (703, 505), (692, 469), (673, 446), (621, 430), (650, 407), (649, 383), (635, 366), (640, 351),
            (680, 345), (766, 332), (814, 301), (842, 250), (860, 134), (879, 63)
        ])
        m.routes.add(route = 6, points = [
            (916, 476), (931, 439), (928, 391), (922, 347), (888, 287), (891, 204), (911, 151), (916, 105),
            (902, 62)
        ])
        m.routes.add(route = 7, points = [(916, 253), (902, 215), (915, 144), (919, 105), (916, 76), (908, 62)])
        m.routes.add(route = 8, points = [(887, 160), (897, 122), (904, 87), (890, 63)])
        m.routes.add(route = 9, points = [(966, 38), (951, 31), (941, 37), (934, 49), (907, 52)])
        m.routes.add(route = 10, by_sea = true, points = [
            (729, 73), (761, 62), (806, 61), (833, 50), (846, 47), (877, 49)
        ])
        m.routes.add(route = 11, by_sea = true, points = [
            (213, 138), (257, 129), (350, 122), (579, 158), (615, 167), (647, 157), (692, 134), (736, 94), (807, 66),
            (874, 53)
        ])
        m.routes.add(route = 12, points = [
            (451, 664), (480, 583), (536, 557), (597, 546), (686, 493), (713, 486), (787, 410), (860, 325),
            (876, 233), (898, 156), (921, 92), (913, 68)
        ])
        m.routes.add(route = 13, points = [(931, 51), (913, 51)])

        m.add_region_labels()
        m.move_label("#palestine", int2(865, 144))
        m.move_label("#canaan", int2(854, 294))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_sumur"
        t.image_packs.set([Pack.enemy_hittite, Pack.enemy_egyptian])
        t.start_year = -1300
        t.monuments.set([GoalMonument.small_obelisk, GoalMonument.none, GoalMonument.none])
        t.empire_map = 23
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hittite

        t.scenario_events.add(tag = 7030, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 23,
            amount_range = int2(19, 28), months = 10, point = 9, target = EventAttack.troops, warships = 3)

        t.chained.add(tag = KINGDOM_UP_4, event = EventType.reputation_increase, amount = 4)
        t.chained.add(tag = KINGDOM_UP_1, event = EventType.reputation_increase, amount = 1)
        t.chained.add(tag = KINGDOM_DOWN_3, event = EventType.reputation_decrease, amount = 3)
        t.chained.add(tag = LETTUCE_21, event = EventType.gift_from_pharaoh, resource = Resource.lettuce,
            amount = 21)
        t.chained.add(tag = LETTUCE_14, event = EventType.gift_from_pharaoh, resource = Resource.lettuce,
            amount = 14)
        t.chained.add(tag = LETTUCE_12, event = EventType.gift_from_pharaoh, resource = Resource.lettuce,
            amount = 12)
        t.chained.add(tag = GRANITE_8, event = EventType.gift_from_pharaoh, resource = Resource.granite, amount = 8)
        t.chained.add(tag = GRAIN_15, event = EventType.gift_from_pharaoh, resource = Resource.grain, amount = 15)
        t.chained.add(tag = 3600, event = EventType.request, resource = Resource.timber, amount = 21, months = 8,
            subtype = EventSubtype.construction_project, city = "Qadesh", sender = EventSender.city)
        t.chained_group("chain_leaves_wired")
        t.chained.add(tag = 1010, event = EventType.request, resource = Resource.weapons, amount = 20, months = 4,
            subtype = EventSubtype.city_generic_trouble, city = "Men-nefer", sender = EventSender.city,
            ok_reason = EventReason.in_spite_of, refused_reason = EventReason.direct_result,
            late_reason = EventReason.in_spite_of)
        t.chained.add(tag = 1012, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.lost_trade_route, city = "Qadesh")
        t.chained.add(tag = 1021, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.new_trade_route, city = "Knossos")
        t.chained.add(tag = 1022, event = EventType.request, resource = Resource.fish, amount = 9, months = 5,
            subtype = EventSubtype.famine, city = "Qadesh", sender = EventSender.city, ok = 1021, late = 1021,
            late_reason = EventReason.in_spite_of)
        t.chained.add(tag = 1029, event = EventType.city_status_change, amount = 8, months = 12,
            subtype = EventSubtype.new_trade_route, city = "Men-nefer")

        t.gates.add(name = "timber6_recurring", resource = Resource.timber)
        t.gates.add(name = "oil_recurring", resource = Resource.oil)
        t.gates.add(name = "timber24_recurring", resource = Resource.timber)
        t.gates.add(name = "copper5_recurring", resource = Resource.copper)

        t.calendar.add(tag = 2000, event = EventType.gift_from_pharaoh, year = 0, month = Month.march,
            or_later = true, resource = Resource.grain, amount = 16, city = "Men-nefer", done = "event0_gift_done")
        t.calendar.add(tag = 2001, event = EventType.request, year = 0, month = Month.march,
            resource = Resource.copper, amount = 8, months = 12, city = "Men-nefer", sender = EventSender.city)
        t.calendar.add(tag = 3500, event = EventType.gift_from_pharaoh, year = 5, month = Month.october,
            every_year = true, resource = Resource.grain, amount = 20, city = "Pwenet",
            done = "event5_gift_last_year")
        t.calendar.add(tag = 7100, event = EventType.request, year = 5, month = Month.october, every_year = true,
            resource = Resource.copper, amount = 8, months = 12, city = "Men-nefer", sender = EventSender.city,
            gate = "copper5_recurring")
        t.calendar.add(tag = 3600, year = 7, month = Month.march, every_year = true, resource = Resource.timber,
            gate = "timber6_recurring")
        t.calendar.add(tag = 2009, event = EventType.request, year = 5, month = Month.february, or_later = true,
            resource = Resource.gems, amount = 9, months = 4, subtype = EventSubtype.city_generic_trouble,
            city = "Pwenet", sender = EventSender.city, ok = 1010, ok_reason = EventReason.no_cause, refused = 1012,
            refused_reason = EventReason.direct_result, late = 1012, late_reason = EventReason.in_spite_of,
            done = "event9_gems_done")
        t.calendar.add(tag = 4300, event = EventType.contaminated_water, year = 14, month = Month.august,
            every_year = true, amount = 7, done = "event13_water_last_year")
        t.calendar.add(tag = 2014, event = EventType.demand_increase, year = 8, month = Month.july, or_later = true,
            resource = Resource.copper, amount = 8, city = "Rowarty", done = "event14_demand_done")
        t.calendar.add(tag = 2015, event = EventType.demand_increase, year = 11, month = Month.october,
            or_later = true, resource = Resource.timber, amount = 8, city = "Men-nefer",
            done = "event15_demand_done")
        t.calendar.add(tag = 4600, event = EventType.request, year = 4, month = Month.april, every_year = true,
            resource = Resource.oil, amount = 7, months = 9, city = "Menat Khufu", sender = EventSender.city,
            gate = "oil_recurring")
        t.calendar.add(tag = 2018, event = EventType.sea_trade_problem, year = 12, month = Month.june,
            or_later = true, amount = 8, done = "event18_sea_done")
        t.calendar.add(tag = 2019, event = EventType.wage_increase, year = 7, month = Month.january, amount = 4,
            done = "event19_wage_done")
        t.calendar.add(tag = 2020, event = EventType.request, year = 3, month = Month.july, or_later = true,
            resource = Resource.grain, amount = 7, months = 6, subtype = EventSubtype.famine, city = "Knossos",
            sender = EventSender.city, ok = 1021, refused = 1022, refused_reason = EventReason.no_cause,
            late = 1021, late_reason = EventReason.in_spite_of, done = "event20_grain_done")
        t.calendar.add(tag = 2023, event = EventType.wage_increase, year = 20, month = Month.january, amount = 4,
            done = "event23_wage_done")
        t.calendar.add(tag = 5400, event = EventType.request, year = 16, month = Month.march, every_year = true,
            resource = Resource.timber, amount = 14, months = 10, city = "Men-nefer", sender = EventSender.city,
            gate = "timber24_recurring")
        t.calendar.add(tag = 2027, event = EventType.sea_trade_problem, year = 13, month = Month.september,
            or_later = true, amount = 8, done = "event27_sea_done")
        t.calendar.add(tag = 2028, event = EventType.request, year = 8, month = Month.january,
            resource = Resource.timber, amount = 19, months = 12, subtype = EventSubtype.construction_project,
            city = "Pwenet", sender = EventSender.city, ok = 1029, late = 1029,
            late_reason = EventReason.in_spite_of, done = "event28_timber_done")

        t.raids.add(key = "i11", id = 11, size = 42, months = 10, point_range = int2(1, 3))
        t.raids.add(key = "i31", id = 31, year = 12, month = Month.april, size = 33, months = 7, point = 5,
            target = EventAttack.best_buildings)
    }

    function on_month(year, month : int) {
        let now = year * 12 + month
        event5_gift_armed = now >= 5 * 12 + int(Month.october)
        event6_timber_armed = now >= 7 * 12 + int(Month.march)
        event13_water_armed = now >= 14 * 12 + int(Month.august)
        event16_oil_armed = now >= 4 * 12 + int(Month.april)
        event24_timber_armed = now >= 16 * 12 + int(Month.march)
    }

    function on_due(tag : int) {
        if (tag < 3600 + 16) {
            self.send(3600, tag)
        }
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        let yearly = tag / 100 * 100
        if (tag == 2001 || yearly == 7100) {
            self.answer(outcome, KINGDOM_UP_4, KINGDOM_DOWN_3, KINGDOM_UP_1)
        } elif (yearly == 3600) {
            self.answer(outcome, LETTUCE_21, KINGDOM_DOWN_3, LETTUCE_14)
        } elif (yearly == 4600) {
            self.answer(outcome, GRANITE_8, KINGDOM_DOWN_3, KINGDOM_UP_1)
        } elif (yearly == 5400) {
            self.answer(outcome, GRAIN_15, KINGDOM_DOWN_3, LETTUCE_12)
        } elif ((tag == 1022 || tag == 2028) && outcome == RequestOutcome.refused) {
            self.send_answer(KINGDOM_DOWN_3)
        } elif (tag == 1010 || tag == 2009 && outcome != RequestOutcome.ok) {
            self.lose_qadesh()
        }
    }

    function answer(outcome : RequestOutcome; ok, refused, late : int) {
        self.send_answer(outcome == RequestOutcome.ok ? ok : outcome == RequestOutcome.refused ? refused : late)
    }

    function send_answer(row : int) {
        if (row <= KINGDOM_DOWN_3) {
            kr_seq++
            self.send(row, 8000 + kr_seq)
        } else {
            gift_seq++
            self.send(row, 8500 + gift_seq)
        }
    }

    function send(row, tag : int) {
        for (i in 0..plan.first_grouped()) {
            if (plan.chained[i].tag == row) {
                self.run_event(plan.chained[i], tag)
            }
        }
    }

    function lose_qadesh() {
        if (!inv_lost_qadesh_done) {
            inv_lost_qadesh_done = true
            self.schedule_raid("i11", 0, 1012)
        }
    }
}
