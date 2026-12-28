module m_020_djedu

require mission_base

// Mission 20 — Djedu (Abusir), "The Temple of the Sun". Rank 7 (Nomarch).
//
// - The original's Dunqul route event names Djedu itself; it is pointed at Dunqul Oasis.
// - Dahshur and Byblos have no goods in the original, so opening their routes adds no trade. Byblos has no route in the
//   original either and gets a stub one, so the event has something to open.
// - The scenario enemy is Libyan, but no Libyan army is sent.
// - Tags: 1000 + i chained events and requests, 2000 + i calendar events, 3000 + i * 100 + year yearly events,
//   7000 + i Pharaoh's army; i is the event index of the original scenario.
[mission(id = 20)]
struct Djedu : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Djedu"
        m.map_file = "data/maps/m_020_djedu.map"
        m.briefing_speech = "Voice/Mission/220_mission.mp3"
        m.victory_speech = "Voice/Mission/220_victory.mp3"

        m.choice_title = int2(144, 46)
        m.choice.add(id = 21, name = "Dunqul", tooltip = int2(144, 47), pos = int2(620, 420))
        m.choice.add(id = 22, name = "Dakhla", tooltip = int2(144, 48), pos = int2(640, 480))

        m.player_rank = 7
        m.initial_funds.set(15000, 7500, 7500, 7500, 5625)
        m.rescue_loans.set(5000, 3300, 2500, 1700, 1300)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 4500
        m.goals.culture = 45
        m.goals.prosperity = 40
        m.goals.monuments = 13
        m.goals.kingdom = 50
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace,
            BuildingType.hunting_lodge, BuildingType.fishing_wharf, BuildingType.shipwright, BuildingType.dock,
            BuildingType.work_camp, BuildingType.wood_cutters, BuildingType.stonemasons_guild,
            BuildingType.carpenters_guild, BuildingType.bricklayers_guild, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.jewels_workshop,
            BuildingType.weaver_workshop, BuildingType.papyrus_workshop, BuildingType.bricks_workshop,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.military_academy,
            BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.fort_charioteers,
            BuildingType.mud_wall, BuildingType.decorative_gatehouse, BuildingType.mud_tower,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_bast, BuildingType.shrine_bast, BuildingType.temple_complex_osiris,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_bast, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.lettuce_farm,
            BuildingType.pomegranates_farm, BuildingType.chickpeas_farm, BuildingType.figs_farm,
            BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.booth, BuildingType.sun_temple, BuildingType.festival_square, BuildingType.juggler_school,
            BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school,
            BuildingType.scribal_school, BuildingType.library
        ])

        m.entry_point = int2(30, 98)
        m.exit_point = int2(9, 62)
        m.river_entry_point = int2(106, 101)
        m.river_exit_point = int2(37, 34)
        m.disembark_points.set([(69, 62), (83, 99)])
        m.fishing_points.set([(93, 102), (84, 39)])
        m.invasion_points_land.set([(128, 104), (77, 33)])
        m.invasion_points_sea.set([(60, 103), (130, 38)])
        m.predators.add(tile = int2(61, 106))
        m.predators.add(tile = int2(66, 110))
        m.predators.add(tile = int2(41, 32))
        m.prey.add(tile = int2(73, 97))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Djedu", kind = EmpireCity.ours, idx = 6, pos = int2(527, 390),
            produces = [Resource.grain, Resource.meat, Resource.fish, Resource.gamemeat, Resource.timber,
                Resource.reeds],
            buys = [(Resource.beer, NO_LIMIT), (Resource.linen, NO_LIMIT), (Resource.stone, NO_LIMIT),
                (Resource.limestone, NO_LIMIT), (Resource.sandstone, NO_LIMIT)])
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(795, 1191),
            route = 3, cost_to_open = 1300,
            sells = [(Resource.gamemeat, 1500), (Resource.gems, 1500), (Resource.timber, 2500),
                (Resource.granite, 2500), (Resource.sandstone, 2500)],
            buys = [(Resource.clay, 1500), (Resource.pottery, 1500), (Resource.beer, 2500), (Resource.reeds, 1500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "On", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(572, 454), route = 1,
            cost_to_open = 300, by_sea = true,
            sells = [(Resource.meat, 1500), (Resource.clay, 1500), (Resource.reeds, 1500),
                (Resource.limestone, 1500)],
            buys = [(Resource.beer, 1500), (Resource.linen, 1500), (Resource.gems, 1500),
                (Resource.luxury_goods, 1500), (Resource.timber, 1500), (Resource.granite, 1500)])
        m.cities.add(name = "Iunet", kind = EmpireCity.egyptian, idx = 9, pos = int2(783, 892), route = 2,
            cost_to_open = 1000, by_sea = true)
        m.cities.add(name = "Saqqara", kind = EmpireCity.egyptian, idx = 15, pos = int2(523, 539), route = 4,
            cost_to_open = 300)
        m.cities.add(name = "Dahshur", kind = EmpireCity.egyptian, idx = 5, pos = int2(570, 526), route = 5,
            cost_to_open = 400)
        m.cities.add(name = "Abedju", kind = EmpireCity.egyptian, idx = 0, pos = int2(696, 907), route = 6,
            cost_to_open = 800)
        m.cities.add(name = "Bahariya Oasis", kind = EmpireCity.egyptian, idx = 1, pos = int2(372, 654))
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian, idx = 2, pos = int2(836, 1069),
            cost_to_open = 1200)
        m.cities.add(name = "Buhen", kind = EmpireCity.egyptian, idx = 3, pos = int2(766, 1345))
        m.cities.add(name = "Byblos", kind = EmpireCity.egyptian, idx = 4, pos = int2(891, 68), route = 7,
            cost_to_open = 0, by_sea = true)
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.egyptian, idx = 8, pos = int2(534, 626))
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.egyptian, idx = 10, pos = int2(623, 1129))
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 11, pos = int2(548, 475), route = 19)
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 13, pos = int2(797, 1011))

        m.routes.add(route = 1, by_sea = true, points = [
            (592, 474), (578, 491), (577, 506), (564, 494), (560, 477), (550, 468), (547, 460), (544, 443),
            (544, 432), (543, 427), (535, 412)
        ])
        m.routes.add(route = 2, by_sea = true, points = [
            (805, 910), (789, 926), (764, 928), (746, 919), (706, 885), (640, 825), (622, 810), (596, 795),
            (586, 761), (571, 714), (574, 672), (587, 647), (587, 627), (600, 609), (600, 593), (591, 576),
            (588, 529), (565, 495), (549, 470), (539, 453), (539, 438), (538, 411)
        ])
        m.routes.add(route = 3, points = [
            (812, 1210), (814, 1113), (774, 1053), (717, 1007), (642, 921), (584, 880), (522, 778), (515, 713),
            (499, 634), (474, 573), (485, 439), (542, 416)
        ])
        m.routes.add(route = 4, points = [
            (537, 556), (531, 523), (527, 497), (518, 470), (504, 448), (517, 434), (538, 417)
        ])
        m.routes.add(route = 5, points = [(593, 544), (615, 530), (615, 488), (616, 455), (595, 437), (558, 417)])
        m.routes.add(route = 6, points = [
            (713, 930), (599, 845), (541, 762), (535, 700), (520, 630), (489, 579), (493, 536), (494, 492),
            (492, 439), (544, 415)
        ])
        m.routes.add(route = 7, by_sea = true, deviation = 40, points = [(891, 68), (527, 390)])
        m.routes.add(route = 19, deviation = 40, points = [(548, 475), (527, 390)])

        m.ornaments.add(pos = int2(602, 529), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(569, 592), image = "pharaoh_general/empire_bits_00116")
        m.ornaments.add(pos = int2(498, 546), image = "pharaoh_general/empire_bits_00117")
        m.ornaments.add(pos = int2(522, 488), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(606, 447), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(483, 502), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(507, 516), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(840, 1093), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(681, 883), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(820, 889), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(783, 1327), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(622, 548), image = "pharaoh_general/empire_bits_00118")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_abusir"
        t.image_packs.set([
            Pack.enemy_libian, Pack.enemy_egyptian, Pack.sun_temple_1, Pack.sun_temple_2, Pack.sun_temple_3,
            Pack.sun_temple_extra
        ])
        t.empire_map = 19
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.libian

        t.scenario_events.add(tag = 7041, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 25, months = 9, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7042, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 25, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7043, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 25, point = 3, ok = 3,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7044, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 45, point = 4)

        t.chained_group("oil_kr_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.reputation_increase, amount = 8, months = 2, ok = 1005)
        t.chained.add(tag = 1002, event = EventType.reputation_decrease, amount = 6, months = 2)
        t.chained.add(tag = 1003, event = EventType.reputation_increase, amount = 2, months = 2)
        t.chained.add(tag = 1006, event = EventType.demand_increase, resource = Resource.sandstone, amount = 6,
            months = 2)
        t.chained.add(tag = 1007, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.lost_trade_route, city = "Dahshur", ok = 1008)
        t.chained.add(tag = 1010, event = EventType.reputation_decrease, amount = 6, months = 2, ok = 1008)
        t.chained.add(tag = 1009, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Dunqul Oasis", ok = 1011)
        t.chained.add(tag = 1008, event = EventType.request, resource = Resource.gamemeat, amount = 13, months = 6,
            sender = EventSender.city, ok = 1009, refused = 1010, late = 1010)
        t.chained.add(tag = 1011, event = EventType.request, resource = Resource.gamemeat, amount = 8, months = 3,
            sender = EventSender.city, ok = 1006, refused = 1007, late = 1007)
        t.chained.add(tag = 1005, event = EventType.request, resource = Resource.gamemeat, amount = 5, months = 6,
            sender = EventSender.city, ok = 1006, refused = 1007, late = 1008)

        t.chained_group("fish12_leaves_wired")
        t.chained.add(tag = 1013, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Byblos", ok = 1014)
        t.chained.add(tag = 1014, event = EventType.demand_increase, resource = Resource.meat, amount = 6,
            months = 2, ok = 1015)
        t.chained.add(tag = 1015, event = EventType.price_increase, resource = Resource.meat, amount = 10,
            months = 2)
        t.chained.add(tag = 1017, event = EventType.reputation_decrease, amount = 8, months = 2, ok = 1016)
        t.chained.add(tag = 1016, event = EventType.request, resource = Resource.gamemeat, amount = 5, months = 6,
            sender = EventSender.city, ok = 1013, refused = 1017, late = 1017)

        t.chained_group("fish21_leaves_wired")
        t.chained.add(tag = 1022, event = EventType.city_status_change, amount = 9, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Dahshur", ok = 1023)
        t.chained.add(tag = 1023, event = EventType.demand_increase, resource = Resource.beer, amount = 5,
            months = 2, ok = 1024)
        t.chained.add(tag = 1024, event = EventType.price_increase, resource = Resource.beer, amount = 11,
            months = 2, ok = 1025)
        t.chained.add(tag = 1025, event = EventType.price_increase, resource = Resource.barley, amount = 4,
            months = 2)
        t.chained.add(tag = 1027, event = EventType.reputation_decrease, amount = 6, months = 2, ok = 1026)
        t.chained.add(tag = 1026, event = EventType.request, resource = Resource.timber, amount = 12, months = 8,
            sender = EventSender.city, ok = 1022, refused = 1027, late = 1027)

        t.chained_group("timber28_leaves_wired")
        t.chained.add(tag = 1029, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Dahshur", ok = 1030)
        t.chained.add(tag = 1030, event = EventType.demand_increase, resource = Resource.timber, amount = 9,
            months = 2, ok = 1031)
        t.chained.add(tag = 1031, event = EventType.price_increase, resource = Resource.timber, amount = 8,
            months = 2)
        t.chained.add(tag = 1033, event = EventType.reputation_decrease, amount = 2, months = 2, ok = 1032)
        t.chained.add(tag = 1032, event = EventType.request, resource = Resource.linen, amount = 10, months = 6,
            sender = EventSender.city, ok = 1029, refused = 1033, late = 1033)

        t.chained_group("fish34_leaves_wired")
        t.chained.add(tag = 1035, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Dahshur", ok = 1036)
        t.chained.add(tag = 1036, event = EventType.demand_increase, resource = Resource.timber, amount = 5,
            months = 2, ok = 1037)
        t.chained.add(tag = 1037, event = EventType.demand_increase, resource = Resource.timber, amount = 7,
            months = 2, ok = 1031)
        t.chained.add(tag = 1046, event = EventType.reputation_decrease, amount = 5, months = 2, ok = 1034,
            ok_reason = EventReason.no_cause)
        t.chained.add(tag = 1034, event = EventType.request, resource = Resource.fish, amount = 12, months = 9,
            sender = EventSender.city, ok = 1035, refused = 1046, late = 1046)

        t.chained_group("timber_recurring_ok_wired")
        t.chained.add(tag = 1019, event = EventType.reputation_increase, amount = 1, months = 2, ok = 1020)
        t.chained.add(tag = 1020, event = EventType.gift_from_pharaoh, resource = Resource.sandstone, amount = 13,
            months = 2)

        t.chained_group("linen_leaves_wired")
        t.chained.add(tag = 1039, event = EventType.reputation_increase, amount = 7, months = 2)
        t.chained.add(tag = 1040, event = EventType.land_trade_problem, amount = 6, months = 2)

        t.gates.add(name = "linen_recurring", resource = Resource.linen)

        t.calendar.add(tag = 2000, event = EventType.request, year = 2, month = Month.january,
            resource = Resource.oil, amount = 500, months = 6, subtype = EventSubtype.festival, ok = 1001,
            refused = 1002, late = 1003, done = "event0_oil_done")
        t.calendar.add(year = 4, month = Month.january, fires = 1005, done = "event5_gamemeat_done")
        t.calendar.add(tag = 2012, event = EventType.request, year = 6, month = Month.february,
            resource = Resource.fish, amount = 6, months = 6, sender = EventSender.city, ok = 1013, refused = 1016,
            late = 1016, done = "event12_fish_done")
        t.calendar.add(tag = 2021, event = EventType.request, year = 4, month = Month.april,
            resource = Resource.fish, amount = 7, months = 12, sender = EventSender.city, ok = 1022, refused = 1026,
            late = 1026, done = "event21_fish_done")
        t.calendar.add(tag = 2028, event = EventType.request, year = 5, month = Month.may,
            resource = Resource.timber, amount = 10, months = 12, sender = EventSender.city, ok = 1029,
            refused = 1032, late = 1032, done = "event28_timber_done")
        t.calendar.add(tag = 2045, event = EventType.contaminated_water, year = 16, month = Month.may, amount = 5,
            ok = 1034, done = "event45_water_done")
        t.calendar.add(tag = 3400, event = EventType.wage_increase, year = 10, month = Month.september,
            every_year = true, amount = 2, done = "event4_wage_last_year")
        t.calendar.add(tag = 4800, event = EventType.request, year = 43, month = Month.march, every_year = true,
            resource = Resource.timber, amount = 15, months = 6, sender = EventSender.city, ok = 1019,
            refused = 1002, late = 1002, done = "event18_timber_last_year")
        t.calendar.add(tag = 6800, event = EventType.request, year = 31, month = Month.july, every_year = true,
            resource = Resource.linen, amount = 9, months = 6, sender = EventSender.city, ok = 1039, refused = 1040,
            late = 1002, gate = "linen_recurring", done = "event38_linen_last_year")
    }
}
