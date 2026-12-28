module m_031_bubastis

require mission_base

// Mission 31 — Bubastis, "The City of Bast". Rank 10 (Pharaoh).
//
// - The original has no event that opens Gaza; opening it once two warship wharves stand is a rule of the remake, so
//   that the sea trade of the briefing can be reached (temporary).
// - The original gives Gaza and Kerma no goods and Kerma no route; goods and route 7 are added so that the routes the
//   events open can be used.
// - No army is sent except Pharaoh's; the Hyksos are only the scenario enemy.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 3000 + i * 100 + year
//   yearly requests, 7000 + i Pharaoh's army; i is the event index of the original scenario.
[mission(id = 31)]
struct Bubastis : MissionBase {
    gaza_trade_done : bool = false

    function config(var m : mission_config_t) {
        m.title = "Bubastis"
        m.map_file = "data/maps/m_031_bubastis.map"
        m.briefing_speech = "Voice/Mission/231_mission.mp3"
        m.victory_speech = "Voice/Mission/231_victory.mp3"

        m.choice_title = int2(144, 64)
        m.choice.add(id = 32, name = "Khmun", tooltip = int2(144, 65), pos = int2(620, 420))
        m.choice.add(id = 33, name = "Sauty", tooltip = int2(144, 66), pos = int2(640, 480))

        m.player_rank = 10
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(0, 0, 0, 0, 0)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.culture = 85
        m.goals.prosperity = 85
        m.goals.monuments = 15
        m.goals.kingdom = 65
        m.goals.housing_count = 4
        m.goals.housing_level = 19

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace,
            BuildingType.hunting_lodge, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.fishing_wharf, BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.flax_farm,
            BuildingType.pomegranates_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm,
            BuildingType.henna_farm, BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.granite_quarry, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ptah, BuildingType.shrine_ptah, BuildingType.temple_bast,
            BuildingType.shrine_bast, BuildingType.temple_complex_osiris, BuildingType.temple_complex_ptah,
            BuildingType.temple_complex_bast, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library, BuildingType.zoo,
            BuildingType.large_obelisk
        ])

        m.entry_point = int2(129, 80)
        m.exit_point = int2(81, 128)
        m.river_entry_point = int2(18, 86)
        m.river_exit_point = int2(120, 50)
        m.disembark_points.set([(-1, -1), (-1, -1), (51, 72)])
        m.fishing_points.set([(75, 55), (64, 54), (67, 48), (-1, -1), (19, 83)])
        m.predators.add(tile = int2(27, 87))
        m.predators.add(tile = int2(98, 43))
        m.predators.add(tile = int2(124, 58))
        m.predators.add(tile = int2(86, 34))
        m.prey.add(tile = int2(91, 38))
        m.prey.add(tile = int2(127, 63))
        m.prey.add(tile = int2(26, 92))
        m.prey.add(tile = int2(80, 39))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Bubastis", kind = EmpireCity.ours, idx = 0, pos = int2(573, 416),
            produces = [Resource.grain, Resource.meat, Resource.fish, Resource.gamemeat, Resource.clay,
                Resource.flax, Resource.timber, Resource.reeds],
            buys = [(Resource.beer, NO_LIMIT), (Resource.luxury_goods, NO_LIMIT), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Heh", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(698, 1414), route = 6,
            cost_to_open = 1750, by_sea = true, sells = [(Resource.gems, 1500), (Resource.luxury_goods, 1500)],
            buys = [(Resource.weapons, 4000), (Resource.pottery, 2500), (Resource.beer, NO_LIMIT),
                (Resource.linen, 2500), (Resource.timber, 4000), (Resource.papyrus, 2500),
                (Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Iken", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(735, 1380), route = 5,
            cost_to_open = 1750, by_sea = true, sells = [(Resource.beer, 4000)],
            buys = [(Resource.weapons, 2500), (Resource.timber, 4000), (Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 11, pos = int2(1133, 1325),
            route = 1, cost_to_open = 1500, sells = [(Resource.luxury_goods, 1500)])
        m.cities.add(name = "Sawu", kind = EmpireCity.egyptian_trading, idx = 12, pos = int2(907, 834), route = 3,
            cost_to_open = 500,
            sells = [(Resource.pottery, NO_LIMIT), (Resource.granite, 1500), (Resource.copper, 1500)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(811, 968), route = 4,
            cost_to_open = 800,
            sells = [(Resource.clay, NO_LIMIT), (Resource.pottery, NO_LIMIT), (Resource.stone, NO_LIMIT),
                (Resource.limestone, NO_LIMIT), (Resource.granite, 1500), (Resource.copper, 1500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 1, pos = int2(891, 68))
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 2, pos = int2(846, 280), route = 2,
            cost_to_open = 500, by_sea = true, sells = [(Resource.clay, 2500), (Resource.copper, 1500)],
            buys = [(Resource.linen, 2500), (Resource.papyrus, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian, idx = 5, pos = int2(584, 560))
        m.cities.add(name = "Kebet", kind = EmpireCity.egyptian, idx = 6, pos = int2(829, 900))
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 7, pos = int2(732, 1491), route = 7,
            cost_to_open = 0, by_sea = true, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.linen, 2500), (Resource.luxury_goods, 2500), (Resource.beer, 2500),
                (Resource.timber, 2500), (Resource.granite, 1500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian, idx = 8, pos = int2(545, 487), route = 19)
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 9, pos = int2(578, 720))
        m.cities.add(name = "Toshka", kind = EmpireCity.egyptian, idx = 13, pos = int2(789, 1298))

        m.ornaments.add(pos = int2(534, 426), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(418, 650), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(485, 514), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(547, 566), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(615, 712), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(634, 714), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(511, 485), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(590, 457), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(600, 512), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(499, 557), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(569, 598), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(614, 739), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(511, 533), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(577, 495), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(847, 976), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(825, 1194), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(781, 1324), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(380, 1041), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(881, 901), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(861, 901), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(819, 883), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(670, 889), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(842, 1089), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(842, 961), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(725, 1386), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(877, 843), image = "pharaoh_general/empire_bits_00125")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(691, 997))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_bubastis"
        t.image_packs.set([
            Pack.enemy_egyptian, Pack.obelisk_extra, Pack.obelisk_x5_a, Pack.obelisk_x5_b, Pack.obelisk_x5_c,
            Pack.obelisk_x5_d, Pack.obelisk_x5_e, Pack.obelisk_x5_f
        ])
        t.empire_map = 20
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hyksos

        t.scenario_events.add(tag = 7017, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 50, months = 5, point = 1,
            target = EventAttack.food, ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7018, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 50, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7019, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 20, point = 3)

        t.chained_group("misc_leaves_wired")
        t.chained.add(tag = 1007, event = EventType.demand_increase, resource = Resource.beer, amount = 18,
            months = 2, city = "Kerma")
        t.chained.add(tag = 1008, event = EventType.demand_decrease, resource = Resource.beer, amount = 8,
            months = 2, city = "Kerma")
        t.chained.add(tag = 1010, event = EventType.demand_increase, resource = Resource.luxury_goods, amount = 7,
            months = 2, city = "Kebet")
        t.chained.add(tag = 1011, event = EventType.demand_decrease, resource = Resource.timber, amount = 8,
            months = 2, city = "Kerma")
        t.chained.add(tag = 1014, event = EventType.demand_increase, resource = Resource.granite, amount = 5,
            months = 2, city = "Heh")
        t.chained.add(tag = 1015, event = EventType.demand_decrease, resource = Resource.granite, amount = 7,
            months = 2, city = "Kerma")
        t.chained.add(tag = 1016, event = EventType.reputation_decrease, amount = 3, months = 2)
        t.chained.add(tag = 1001, event = EventType.city_status_change, amount = 12, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Kerma")
        t.chained.add(tag = 1005, event = EventType.message, amount = 17, months = 2,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Iken")
        t.chained.add(tag = 1002, event = EventType.request, resource = Resource.troops, amount = 48, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Itjtawy", sender = EventSender.city, ok = 1001,
            refused = 1005, refused_reason = EventReason.direct_result, late = 1003, defeat = 1003)
        t.chained.add(tag = 1003, event = EventType.request, resource = Resource.troops, amount = 16, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Heh", sender = EventSender.city, ok = 1001,
            refused = 1002, late = 1004, defeat = 1004)
        t.chained.add(tag = 1004, event = EventType.request, resource = Resource.troops, amount = 8, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Itjtawy", sender = EventSender.city, ok = 1001,
            refused = 1002, late = 1003, defeat = 1003)

        t.gates.add(name = "timber_recurring", resource = Resource.timber)
        t.gates.add(name = "fish_recurring", resource = Resource.fish)

        t.calendar.add(tag = 2000, event = EventType.request, year = 5, month = Month.january,
            resource = Resource.troops, amount = 32, months = 12, subtype = EventSubtype.city_asks_for_troops,
            city = "Itjtawy", sender = EventSender.city, ok = 1001, refused = 1002, late = 1003, defeat = 1003,
            queued = true, done = "event0_troops_done")
        t.calendar.add(year = 8, month = Month.september, done = "event6_timber_armed")
        t.calendar.add(tag = 3600, event = EventType.request, year = 8, month = Month.september, every_year = true,
            resource = Resource.timber, amount = 24, months = 12, city = "Itjtawy", sender = EventSender.city,
            ok = 1007, refused = 1008, late = 1008, queued = true, gate = "timber_recurring")
        t.calendar.add(tag = 2009, event = EventType.request, year = 10, month = Month.august,
            resource = Resource.weapons, amount = 8, months = 18, city = "Kebet", sender = EventSender.city,
            ok = 1010, refused = 1010, late = 1011, queued = true, done = "event9_weapons_done")
        t.calendar.add(year = 6, month = Month.march, done = "event13_fish_armed")
        t.calendar.add(tag = 4300, event = EventType.request, year = 6, month = Month.march, every_year = true,
            resource = Resource.fish, amount = 12, months = 12, city = "Kerma", sender = EventSender.city,
            ok = 1014, refused = 1015, late = 1016, queued = true, gate = "fish_recurring")
        t.calendar.add(tag = 2020, event = EventType.city_status_change, amount = 1,
            subtype = EventSubtype.new_trade_route, city = "Gaza", queued = true)
    }

    function on_month(year, month : int) {
        if (!gaza_trade_done && city_count_total_buildings(int(BuildingType.warship_wharf)) >= 2) {
            gaza_trade_done = true
            self.open_gaza()
        }
    }

    function open_gaza() {
        for (i in 0..length(plan.calendar)) {
            let row & = unsafe(plan.calendar[i])
            if (row.tag == 2020) {
                self.run_event(row, row.tag)
            }
        }
    }
}
