module m_020_djedu

require mission_base

// Mission 20 — Djedu (Abusir), "The Temple of the Sun". Rank 7 (Nomarch).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - Iunet, Saqqara, Dahshur and Abedju have no goods here, unlike in the original, so opening their routes adds no
//   trade.
// - The scenario enemy is Libyan, but no Libyan army is sent.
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

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_46(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.request(0, Resource.deben, 500, year = 2, months = 6, subtype = EventSubtype.festival, city = "Men-nefer",
            sender = EventSender.pharaoh, ok = 1, refused = 2, late = 3)
        t.reputation(1, amount_range = int2(5, 10), delay = 1)
        t.reputation(2, amount_range = int2(-6, -4), delay = 1)
        t.reputation(3, 2, delay = 1)
        t.wages(4, amount_range = int2(1, 3), year_range = int2(9, 12), month = Month.september, recurring = true)
        t.request(5, Resource.grain, or_resources = [Resource.fish, Resource.gamemeat], amount_range = int2(5, 10),
            year = 4, months = 6, city = "Dunqul Oasis", ok = 6, refused = 7, late = 8)
        t.demand_rises(6, Resource.sandstone, delay = 1, city = "Dunqul Oasis")
        t.city_status(7, EventSubtype.lost_trade_route, delay_range = int2(1, 3), city = "Dunqul Oasis", ok = 8)
        t.request(8, Resource.grain, or_resources = [Resource.gamemeat, Resource.fish], amount_range = int2(10, 15),
            delay_range = int2(9, 18), months = 6, city = "Dunqul Oasis", ok = 9, refused = 10, late = 10)
        t.city_status(9, EventSubtype.new_trade_route, delay = 1, city = "Dunqul Oasis", ok = 11)
        t.reputation(10, amount_range = int2(-9, -4), delay = 1, ok = 8)
        t.request(11, Resource.grain, or_resources = [Resource.fish, Resource.gamemeat], amount_range = int2(5, 15),
            delay_range = int2(12, 24), months = 3, city = "Dunqul Oasis", ok = 6, refused = 7, late = 7)
        t.request(12, Resource.grain, or_resources = [Resource.fish, Resource.gamemeat], amount_range = int2(5, 10),
            year = 6, month = Month.february, months = 6, city = "Iunet", ok = 13, refused = 16, late = 16)
        t.city_status(13, EventSubtype.new_trade_route, delay_range = int2(2, 4), city = "Iunet", ok = 14)
        t.demand_rises(14, Resource.meat, delay = 1, city = "On", ok = 15)
        t.price(15, Resource.meat, amount_range = int2(5, 15), delay_range = int2(3, 9))
        t.request(16, Resource.grain, or_resources = [Resource.gamemeat, Resource.fish], amount_range = int2(5, 10),
            delay_range = int2(18, 36), months = 6, city = "Iunet", ok = 13, refused = 17, late = 17)
        t.reputation(17, amount_range = int2(-9, -4), delay = 1, ok = 16)
        t.request(18, Resource.timber, or_resources = [Resource.papyrus, Resource.pottery],
            amount_range = int2(8, 16), year_range = int2(10, 80), month = Month.march, recurring = true, months = 6,
            city = "Dunqul Oasis", ok = 19, refused = 2, late = 2)
        t.reputation(19, amount_range = int2(1, 3), delay = 1, ok = 20)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.gift(20, Resource.sandstone, amount_range = int2(8, 16), city = "Dunqul Oasis")
        t.request(21, Resource.grain, or_resources = [Resource.fish, Resource.timber], amount_range = int2(5, 10),
            year = 4, month = Month.april, months = 12, city = "Dahshur", ok = 22, refused = 26, late = 26)
        t.city_status(22, EventSubtype.new_trade_route, delay = 1, city = "Dahshur", ok = 23)
        t.demand_rises(23, Resource.beer, delay_range = int2(2, 4), city = "On", ok = 24)
        t.price(24, Resource.beer, amount_range = int2(10, 15), delay_range = int2(5, 8), ok = 25)
        t.price(25, Resource.barley, amount_range = int2(3, 6), delay = 1)
        t.request(26, Resource.timber, or_resources = [Resource.grain, Resource.gamemeat],
            amount_range = int2(12, 16), delay_range = int2(18, 24), months = 8, city = "Dahshur", ok = 22,
            refused = 27, late = 27)
        t.reputation(27, amount_range = int2(-9, -4), delay = 1, ok = 26)
        t.request(28, Resource.timber, or_resources = [Resource.gamemeat, Resource.grain], amount_range = int2(4, 12),
            year_range = int2(5, 8), month = Month.may, months = 12, city = "Abedju", ok = 29, refused = 32,
            late = 32)
        t.city_status(29, EventSubtype.new_trade_route, delay = 1, city = "Abedju", ok = 30)
        t.demand_rises(30, Resource.timber, delay_range = int2(3, 6), city = "On", ok = 31)
        t.price(31, Resource.timber, amount_range = int2(5, 15), delay_range = int2(3, 9))
        t.request(32, Resource.timber, or_resources = [Resource.beer, Resource.linen], amount_range = int2(8, 16),
            delay_range = int2(18, 24), months = 6, city = "Abedju", ok = 29, refused = 33, late = 33)
        t.reputation(33, amount_range = int2(-2, 0), delay = 1, ok = 32)
        t.request(34, Resource.timber, or_resources = [Resource.fish, Resource.gamemeat], amount_range = int2(8, 16),
            delay_range = int2(3, 6), months = 9, city = "Saqqara", ok = 35, refused = 46, late = 46)
        t.city_status(35, EventSubtype.new_trade_route, delay = 1, city = "Saqqara", ok = 36)
        t.demand_rises(36, Resource.timber, delay_range = int2(2, 6), city = "On", ok = 37)
        t.demand_rises(37, Resource.timber, delay = 1, city = "Abedju", ok = 31)
        t.request(38, Resource.timber, or_resources = [Resource.linen, Resource.pottery], amount_range = int2(5, 10),
            year_range = int2(21, 64), month = Month.july, recurring = true, months = 6,
            cities = ["On", "Iunet", "Dunqul Oasis", "Saqqara", "Dahshur"], ok = 39, refused = 40, late = 2)
        t.reputation(39, amount_range = int2(5, 10), delay = 1,
            cities = ["On", "Iunet", "Dunqul Oasis", "Saqqara", "Dahshur"])
    }

    function events_40_to_46(var t : mission_timeline_t) {
        t.event(40, EventType.land_trade_problem, delay = 1)
        t.invasion(41, EventInvader.pharaoh, 25, by_favour = true, months = 9, point = 1, ok = 42,
            ok_reason = EventReason.specific)
        t.invasion(42, EventInvader.pharaoh, 25, point = 2, ok = 43, ok_reason = EventReason.specific)
        t.invasion(43, EventInvader.pharaoh, 25, point = 3, ok = 44, ok_reason = EventReason.specific)
        t.invasion(44, EventInvader.pharaoh, 45, point = 4)
        t.event(45, EventType.contaminated_water, year = 16, month = Month.may, ok = 34)
        t.reputation(46, -5, delay_range = int2(6, 9), city = "Saqqara", ok = 34, ok_reason = EventReason.no_cause)
    }
}
