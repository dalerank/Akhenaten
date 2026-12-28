module m_035_baki

require mission_base

// Mission 35 — Baki (Kuban), "The Glory of Egypt". Rank 10 (Pharaoh).
//
// - Kerma has no route, so the event that opens it only shows a message.
// - Gems for Heh (2011): sent or late costs kingdom rating, refused raises it, as in the original.
// - The "city saved" message (1018) starts the first gems request again in the original; that loop is cut.
// - No army is sent except Pharaoh's; the Kushites are only the scenario enemy.
// - Point 2 of Pharaoh's army is a sea point.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 3000 + i * 100 + year
//   yearly requests, 7000 + i Pharaoh's army; i is the event index of the original scenario.
[mission(id = 35)]
struct Baki : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Baki"
        m.map_file = "data/maps/m_035_baki.map"
        m.briefing_speech = "Voice/Mission/235_mission.mp3"
        m.victory_speech = "Voice/Mission/235_victory.mp3"
        m.next_mission = 37

        m.player_rank = 10
        m.initial_funds.set(14000, 7000, 7000, 7000, 5250)
        m.rescue_loans.set(5000, 3300, 2500, 1700, 1300)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 10000
        m.goals.culture = 70
        m.goals.prosperity = 70
        m.goals.monuments = 35
        m.goals.kingdom = 85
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
            BuildingType.chariots_workshop, BuildingType.military_academy, BuildingType.fort_infantry,
            BuildingType.fort_archers, BuildingType.fort_charioteers, BuildingType.mud_wall,
            BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.fishing_wharf, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.figs_farm, BuildingType.chickpeas_farm,
            BuildingType.henna_farm, BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.sandstone_quarry, BuildingType.gold_mine, BuildingType.copper_mine,
            BuildingType.gemstone_mine, BuildingType.mausoleum, BuildingType.medium_mudbrick_pyramid,
            BuildingType.small_mudbrick_pyramid, BuildingType.temple_osiris, BuildingType.shrine_osiris,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_seth, BuildingType.shrine_seth, BuildingType.temple_complex_osiris,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah, BuildingType.temple_complex_seth,
            BuildingType.festival_square, BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand,
            BuildingType.conservatory, BuildingType.pavillion, BuildingType.dance_school, BuildingType.senet_house,
            BuildingType.scribal_school, BuildingType.library, BuildingType.zoo
        ])
        m.burial_provisions.set([
            (Resource.weapons, 32), (Resource.pottery, 32), (Resource.linen, 32), (Resource.luxury_goods, 32),
            (Resource.chariots, 32)
        ])

        m.entry_point = int2(87, 26)
        m.exit_point = int2(186, 74)
        m.river_entry_point = int2(36, 77)
        m.river_exit_point = int2(37, 76)
        m.disembark_points.set([(-1, -1), (-1, -1), (53, 111)])
        m.invasion_points_land.set([(187, 137)])
        m.invasion_points_sea.set([(75, 198)])
        m.predators.add(tile = int2(55, 129))
        m.predators.add(tile = int2(72, 180))
        m.predators.add(tile = int2(156, 84))
        m.prey.add(tile = int2(202, 115))
        m.prey.add(tile = int2(177, 103))
        m.prey.add(tile = int2(114, 182))
        m.prey.add(tile = int2(34, 125))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Baki", kind = EmpireCity.ours, idx = 1, pos = int2(902, 1218),
            produces = [Resource.figs, Resource.gamemeat, Resource.clay, Resource.gems, Resource.copper,
                Resource.sandstone])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(874, 1158), route = 9,
            cost_to_open = 200,
            sells = [(Resource.straw, 1500), (Resource.flax, 2500), (Resource.linen, 1500), (Resource.gems, 1500),
                (Resource.granite, 1500), (Resource.sandstone, 1500)],
            buys = [(Resource.clay, 1500), (Resource.pottery, 1500), (Resource.reeds, 1500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(568, 557), route = 1,
            cost_to_open = 1015, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.straw, 4000), (Resource.pottery, 2500),
                (Resource.linen, 2500), (Resource.papyrus, 2500)], buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(545, 487),
            route = 10, cost_to_open = 1085, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.reeds, 1500),
                (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 12, pos = int2(1133, 1325),
            route = 8, cost_to_open = 300, sells = [(Resource.luxury_goods, 2500)])
        m.cities.add(name = "Qadesh", kind = EmpireCity.foreign_trading, idx = 13, pos = int2(962, 10), route = 2,
            cost_to_open = 1845, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)],
            buys = [(Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Rowarty", kind = EmpireCity.egyptian_trading, idx = 14, pos = int2(612, 389),
            route = 5, cost_to_open = 1230, by_sea = true,
            sells = [(Resource.bricks, 2500), (Resource.pottery, 2500), (Resource.barley, 4000),
                (Resource.beer, 1500), (Resource.linen, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.gems, 2500), (Resource.copper, 2500), (Resource.sandstone, 2500)])
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian_trading, idx = 16, pos = int2(811, 968), route = 6,
            cost_to_open = 325, by_sea = true,
            sells = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.stone, 2500),
                (Resource.limestone, 2500), (Resource.granite, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 10, pos = int2(578, 720), route = 7,
            cost_to_open = 860, by_sea = true)
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 2, pos = int2(891, 68), route = 11)
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 3, pos = int2(846, 280), route = 3)
        m.cities.add(name = "Heh", kind = EmpireCity.foreign, idx = 4, pos = int2(698, 1414), route = 13)
        m.cities.add(name = "Iken", kind = EmpireCity.foreign, idx = 5, pos = int2(735, 1380), route = 12)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 7, pos = int2(732, 1491), route = 14)
        m.cities.add(name = "Knossos", kind = EmpireCity.foreign, idx = 8, pos = int2(175, 131), route = 15)
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign, idx = 15, pos = int2(877, 121), route = 4,
            cost_to_open = 1665, by_sea = true)

        m.ornaments.add(pos = int2(536, 437), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(420, 656), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(484, 511), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(563, 587), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(612, 712), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(632, 712), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(615, 417), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(602, 505), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(616, 737), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(623, 761), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(643, 802), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(515, 526), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(582, 487), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(863, 839), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(669, 1417), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(843, 977), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(861, 895), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(392, 1049), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(815, 1205), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(774, 1337), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(711, 1384), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(844, 894), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(840, 961), image = "pharaoh_general/empire_bits_00115")

        m.add_region_labels()
        m.move_label("#palestine", int2(889, 174))
        m.move_label("#upper_egypt", int2(688, 998))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_kuban"
        t.image_packs.set([Pack.enemy_kushite, Pack.enemy_egyptian])
        t.monuments.set([
            GoalMonument.mausoleum_a, GoalMonument.medium_mudbrick_pyramid, GoalMonument.small_mudbrick_pyramid
        ])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.kushite

        t.scenario_events.add(tag = 7023, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 60, months = 5, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7027, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 5, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7028, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 15, point = 3, ok = 3,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7029, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 20, point = 4, ok = 4,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7030, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 20, point = 8)

        t.chained_group("shared_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.reputation_increase, amount = 5, months = 24,
            subtype = EventSubtype.construction_project)
        t.chained.add(tag = 1002, event = EventType.reputation_decrease, amount = 2, months = 2,
            subtype = EventSubtype.construction_project)
        t.chained.add(tag = 1003, event = EventType.reputation_decrease, amount = 15, months = 2)
        t.chained.add(tag = 1024, event = EventType.reputation_increase, amount = 5, months = 2)
        t.chained.add(tag = 1025, event = EventType.reputation_decrease, amount = 5, months = 2)
        t.chained.add(tag = 1026, event = EventType.reputation_decrease, amount = 10, months = 2)

        t.chained_group("henna_iken_leaves_wired")
        t.chained.add(tag = 1005, event = EventType.request, resource = Resource.henna, amount = 16, months = 12,
            subtype = EventSubtype.distant_battle, city = "Iken", sender = EventSender.city, ok = 1006,
            refused = 1003, late = 1007)
        t.chained.add(tag = 1006, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Iken", ok = 1008)
        t.chained.add(tag = 1007, event = EventType.request, resource = Resource.henna, amount = 32, months = 2,
            subtype = EventSubtype.distant_battle, city = "Iken", sender = EventSender.city, ok = 1006,
            refused = 1003, late = 1006)
        t.chained.add(tag = 1008, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Kerma")

        t.chained_group("heh_gems_leaves_wired")
        t.chained.add(tag = 1012, event = EventType.reputation_increase, amount = 10, months = 2, ok = 1013)
        t.chained.add(tag = 1013, event = EventType.request, resource = Resource.henna, amount = 24, months = 9,
            subtype = EventSubtype.distant_battle, city = "Gaza", sender = EventSender.city, ok = 1014,
            refused = 1017, late = 1018, defeat = 1017)
        t.chained.add(tag = 1014, event = EventType.message, amount = 6, months = 2,
            subtype = EventSubtype.msg_battle_won, city = "Kerma", ok = 1015)
        t.chained.add(tag = 1015, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Itjtawy", ok = 1016)
        t.chained.add(tag = 1016, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Itjtawy", ok = 1020)
        t.chained.add(tag = 1017, event = EventType.message, amount = 7, months = 2,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Heh", ok = 1003)
        t.chained.add(tag = 1018, event = EventType.message, amount = 5, months = 2,
            subtype = EventSubtype.msg_city_saved, city = "Iken")
        t.chained.add(tag = 1020, event = EventType.reputation_increase, amount = 12, months = 2)

        t.gates.add(name = "sandstone_recurring", resource = Resource.sandstone)
        t.gates.add(name = "gems_recurring", resource = Resource.gems)

        t.calendar.add(tag = 2000, event = EventType.request, year = 1, month = Month.may, resource = Resource.gems,
            amount = 12, months = 12, city = "Kerma", sender = EventSender.city, ok = 1001, refused = 1003,
            late = 1002, done = "event0_gems_done")
        t.calendar.add(tag = 2004, event = EventType.request, year = 2, month = Month.february,
            resource = Resource.henna, amount = 16, months = 12, subtype = EventSubtype.distant_battle,
            city = "Gaza", sender = EventSender.city, ok = 1005, refused = 1003, late = 1005,
            done = "event4_henna_done")
        t.calendar.add(tag = 2009, event = EventType.request, year = 4, month = Month.january,
            resource = Resource.luxury_goods, amount = 10, months = 9, city = "Gaza", sender = EventSender.city,
            ok = 1001, refused = 1003, late = 1002, done = "event9_luxury_done")
        t.calendar.add(tag = 2010, event = EventType.request, year = 4, month = Month.june,
            resource = Resource.gamemeat, amount = 24, months = 6, subtype = EventSubtype.famine, city = "Itjtawy",
            sender = EventSender.city, ok = 1001, refused = 1003, late = 1003, done = "event10_gamemeat_done")
        t.calendar.add(tag = 2011, event = EventType.request, year = 5, month = Month.december,
            resource = Resource.gems, amount = 64, months = 5, subtype = EventSubtype.city_generic_trouble,
            city = "Heh", sender = EventSender.city, ok = 1003, refused = 1012, late = 1003,
            done = "event11_gems_done")
        t.calendar.add(tag = 2019, event = EventType.request, year = 7, month = Month.february,
            resource = Resource.copper, amount = 31, months = 12, city = "Itjtawy", sender = EventSender.city,
            ok = 1001, refused = 1003, late = 1002, done = "event19_copper_done")
        t.calendar.add(tag = 5100, event = EventType.request, year = 9, month = Month.july, every_year = true,
            resource = Resource.sandstone, amount = 24, months = 12, city = "Itjtawy", sender = EventSender.city,
            ok = 1001, refused = 1003, late = 1002, gate = "sandstone_recurring",
            done = "event21_sandstone_last_year")
        t.calendar.add(tag = 5200, event = EventType.request, year = 10, month = Month.january, every_year = true,
            resource = Resource.gems, amount = 20, months = 10, city = "Heh", sender = EventSender.city, ok = 1024,
            refused = 1026, late = 1025, gate = "gems_recurring", done = "event22_gems_last_year")
    }
}
