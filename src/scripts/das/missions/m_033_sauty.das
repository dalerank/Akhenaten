module m_033_sauty

require mission_base

// Mission 33 — Sauty (Lykopolis), "Egypt Reclaimed". Rank 10 (Pharaoh).
//
// - Kerma and Pwenet have no goods here, so the events that open them only show a message.
// - The original names Pwenet and Itjtawy in the two "city fell" events; Heh and Iken fall here.
// - The request loops of the original (2/4, 13/14, 24/25, 40/44/45) go round once and then move on, see the *_done flags.
// - Most chained events go on to another one in the original, here they stop: those links were set before their target
//   existed and never worked, so they are left out.
// - No army is sent except Pharaoh's; the Hyksos are only the scenario enemy.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 7000 + i Pharaoh's army; i is the
//   event index of the original scenario.
[mission(id = 33)]
struct Sauty : MissionBase {
    hub15_done : bool = false
    hub33_done : bool = false
    oil_ladder_loop_done : bool = false
    pom_bounce_done : bool = false
    henna24_bounce_done : bool = false
    henna48_bounce_done : bool = false

    function config(var m : mission_config_t) {
        m.title = "Sauty"
        m.map_file = "data/maps/m_033_sauty.map"
        m.briefing_speech = "Voice/Mission/233_mission.mp3"
        m.victory_speech = "Voice/Mission/233_victory.mp3"

        m.choice_title = int2(144, 67)
        m.choice.add(id = 34, name = "Byblos", tooltip = int2(144, 68), pos = int2(620, 420))
        m.choice.add(id = 35, name = "Baki", tooltip = int2(144, 69), pos = int2(640, 480))

        m.player_rank = 10
        m.initial_funds.set(18000, 9000, 9000, 9000, 6750)
        m.rescue_loans.set(0, 0, 0, 0, 0)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 6500
        m.goals.culture = 70
        m.goals.prosperity = 75
        m.goals.monuments = 40
        m.goals.kingdom = 60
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
            BuildingType.papyrus_workshop, BuildingType.bricks_workshop, BuildingType.tax_collector,
            BuildingType.courthouse, BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar,
            BuildingType.granary, BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.chariots_workshop, BuildingType.military_academy, BuildingType.fort_infantry,
            BuildingType.fort_archers, BuildingType.fort_charioteers, BuildingType.mud_wall,
            BuildingType.decorative_gatehouse, BuildingType.mud_tower, BuildingType.tower,
            BuildingType.warship_wharf, BuildingType.transport_wharf, BuildingType.shipwright, BuildingType.dock,
            BuildingType.low_bridge, BuildingType.ferry, BuildingType.fishing_wharf, BuildingType.grain_farm,
            BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.chickpeas_farm, BuildingType.henna_farm,
            BuildingType.pomegranates_farm, BuildingType.clay_pit, BuildingType.reed_gatherer,
            BuildingType.stone_quarry, BuildingType.limestone_quarry, BuildingType.gold_mine,
            BuildingType.gemstone_mine, BuildingType.medium_mudbrick_pyramid, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_seth,
            BuildingType.shrine_seth, BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra,
            BuildingType.temple_complex_seth, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.scribal_school, BuildingType.library,
            BuildingType.zoo
        ])
        m.burial_provisions.set([
            (Resource.pottery, 32), (Resource.linen, 16), (Resource.luxury_goods, 16), (Resource.chariots, 8)
        ])

        m.entry_point = int2(132, 62)
        m.exit_point = int2(56, 126)
        m.river_entry_point = int2(41, 108)
        m.river_exit_point = int2(35, 103)
        m.disembark_points.set([(-1, -1), (-1, -1), (80, 61)])
        m.predators.add(tile = int2(71, 95))
        m.predators.add(tile = int2(62, 60))
        m.predators.add(tile = int2(73, 57))
        m.predators.add(tile = int2(67, 112))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Sauty", kind = EmpireCity.ours, idx = 10, pos = int2(627, 801),
            produces = [Resource.pomegranates, Resource.clay, Resource.flax, Resource.gems, Resource.stone,
                Resource.limestone])
        m.cities.add(name = "Bubastis", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(573, 416),
            route = 2, cost_to_open = 450, by_sea = true,
            sells = [(Resource.meat, 1500), (Resource.pottery, NO_LIMIT), (Resource.linen, NO_LIMIT),
                (Resource.timber, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.beer, 2500), (Resource.luxury_goods, 2500), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(575, 549), route = 1,
            cost_to_open = 425, by_sea = true,
            sells = [(Resource.meat, 2500), (Resource.straw, 1500), (Resource.bricks, 2500),
                (Resource.pottery, NO_LIMIT), (Resource.linen, NO_LIMIT), (Resource.papyrus, 2500)],
            buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 5, pos = int2(545, 487),
            route = 5, cost_to_open = 350, by_sea = true,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, NO_LIMIT), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, NO_LIMIT), (Resource.bricks, 2500), (Resource.barley, 1500),
                (Resource.beer, 1500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian_trading, idx = 6, pos = int2(578, 720),
            route = 3, cost_to_open = 150,
            sells = [(Resource.barley, 1500), (Resource.beer, 2500), (Resource.stone, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.limestone, 2500), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Heh", kind = EmpireCity.egyptian, idx = 1, pos = int2(698, 1414), route = 7)
        m.cities.add(name = "Iken", kind = EmpireCity.egyptian, idx = 2, pos = int2(735, 1380), route = 6)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 4, pos = int2(732, 1491), route = 4,
            cost_to_open = 1500)
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign, idx = 8, pos = int2(1133, 1325))
        m.cities.add(name = "Rowarty", kind = EmpireCity.foreign, idx = 9, pos = int2(612, 389), route = 9)
        m.cities.add(name = "Sharuhen", kind = EmpireCity.foreign, idx = 11, pos = int2(836, 359), route = 10)
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 12, pos = int2(811, 968), route = 8)

        m.ornaments.add(pos = int2(534, 435), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(418, 650), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(485, 512), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(565, 576), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(613, 714), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(633, 713), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(607, 423), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(600, 517), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(618, 737), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(578, 500), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(514, 528), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(859, 836), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(666, 1419), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(836, 979), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(868, 909), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(818, 1204), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(392, 1052), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(775, 1334), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(847, 909), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(712, 1381), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(844, 964), image = "pharaoh_general/empire_bits_00115")

        m.add_region_labels()
        m.move_label("#upper_egypt", int2(682, 1002))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_lykopolis"
        t.image_packs.set([Pack.enemy_hyksos, Pack.enemy_egyptian])
        t.monuments.set([
            GoalMonument.medium_mudbrick_pyramid, GoalMonument.medium_mudbrick_pyramid,
            GoalMonument.medium_mudbrick_pyramid
        ])
        t.empire_map = 21
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hyksos

        t.scenario_events.add(tag = 7046, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 50, months = 9, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7047, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 50, point = 2)

        t.chained_group("chain_leaves_wired")
        t.chained.add(tag = 1002, event = EventType.request, resource = Resource.pomegranates, amount = 16,
            months = 6, subtype = EventSubtype.festival, city = "Men-nefer", sender = EventSender.city)
        t.chained.add(tag = 1003, event = EventType.city_status_change, amount = 33, months = 6,
            subtype = EventSubtype.new_trade_route, city = "Men-nefer")
        t.chained.add(tag = 1004, event = EventType.request, resource = Resource.pomegranates, amount = 16,
            months = 6, subtype = EventSubtype.festival, city = "Men-nefer", sender = EventSender.city, ok = 1003,
            refused = 1002, late = 1002, defeat = 1002)
        t.chained.add(tag = 1005, event = EventType.request, resource = Resource.pomegranates, amount = 32,
            months = 12, subtype = EventSubtype.famine, city = "Men-nefer", sender = EventSender.city)
        t.chained.add(tag = 1006, event = EventType.gift_from_pharaoh, resource = Resource.oil, amount = 2500,
            months = 6, city = "Menat Khufu")
        t.chained.add(tag = 1007, event = EventType.city_status_change, amount = 38, months = 6,
            subtype = EventSubtype.lost_trade_route, city = "Menat Khufu")
        t.chained.add(tag = 1008, event = EventType.demand_increase, resource = Resource.linen, amount = 38,
            months = 6, city = "Itjtawy")
        t.chained.add(tag = 1009, event = EventType.price_increase, resource = Resource.linen, amount = 30,
            months = 6, city = "Kerma")
        t.chained.add(tag = 1011, event = EventType.request, resource = Resource.oil, amount = 1000, months = 6,
            subtype = EventSubtype.city_generic_trouble, city = "Kerma", sender = EventSender.city)
        t.chained.add(tag = 1012, event = EventType.request, resource = Resource.oil, amount = 1500, months = 6,
            city = "Kerma", sender = EventSender.city)
        t.chained.add(tag = 1013, event = EventType.request, resource = Resource.oil, amount = 2000, months = 3,
            subtype = EventSubtype.city_generic_trouble, city = "Menat Khufu", sender = EventSender.city)
        t.chained.add(tag = 1014, event = EventType.request, resource = Resource.oil, amount = 2500, months = 6,
            city = "Pwenet", sender = EventSender.city)
        t.chained.add(tag = 1015, event = EventType.demand_decrease, resource = Resource.timber, amount = 47,
            months = 6, city = "Itjtawy")
        t.chained.add(tag = 1016, event = EventType.request, resource = Resource.troops, amount = 32, months = 6,
            subtype = EventSubtype.city_asks_for_troops, city = "Pwenet", sender = EventSender.city)
        t.chained.add(tag = 1017, event = EventType.city_status_change, amount = 29, months = 6,
            subtype = EventSubtype.city_fell_to_enemy, city = "Menat Khufu")
        t.chained.add(tag = 1018, event = EventType.city_status_change, amount = 16, months = 6,
            subtype = EventSubtype.lost_trade_route, city = "Men-nefer")
        t.chained.add(tag = 1019, event = EventType.demand_decrease, resource = Resource.bricks, amount = 17,
            months = 6, city = "Itjtawy")
        t.chained.add(tag = 1020, event = EventType.request, resource = Resource.troops, amount = 24, months = 9,
            subtype = EventSubtype.city_asks_for_troops, city = "Menat Khufu", sender = EventSender.city)
        t.chained.add(tag = 1021, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.city_fell_to_enemy, city = "Kerma")
        t.chained.add(tag = 1022, event = EventType.city_status_change, amount = 9, months = 2,
            subtype = EventSubtype.lost_trade_route, city = "Pwenet")
        t.chained.add(tag = 1023, event = EventType.request, resource = Resource.henna, amount = 16, months = 12,
            subtype = EventSubtype.distant_battle, city = "Kerma", sender = EventSender.city)
        t.chained.add(tag = 1024, event = EventType.request, resource = Resource.henna, amount = 24, months = 12,
            subtype = EventSubtype.distant_battle, city = "Pwenet", sender = EventSender.city)
        t.chained.add(tag = 1025, event = EventType.request, resource = Resource.henna, amount = 24, months = 12,
            subtype = EventSubtype.distant_battle, city = "Pwenet", sender = EventSender.city, refused = 1024,
            late = 1024, defeat = 1024)
        t.chained.add(tag = 1026, event = EventType.city_status_change, amount = 9, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Men-nefer")
        t.chained.add(tag = 1027, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Pwenet")
        t.chained.add(tag = 1028, event = EventType.request, resource = Resource.henna, amount = 16, months = 12,
            subtype = EventSubtype.distant_battle, city = "Kerma", sender = EventSender.city, refused = 1021,
            late = 1021, defeat = 1021)
        t.chained.add(tag = 1029, event = EventType.demand_increase, resource = Resource.bricks, amount = 7,
            months = 2, city = "Kerma")
        t.chained.add(tag = 1030, event = EventType.request, resource = Resource.henna, amount = 32, months = 12,
            subtype = EventSubtype.distant_battle, city = "Kerma", sender = EventSender.city, refused = 1019)
        t.chained.add(tag = 1031, event = EventType.request, resource = Resource.henna, amount = 16, months = 6,
            subtype = EventSubtype.distant_battle, city = "Menat Khufu", sender = EventSender.city, refused = 1019,
            late = 1019, defeat = 1019)
        t.chained.add(tag = 1032, event = EventType.request, resource = Resource.troops, amount = 20, months = 9,
            subtype = EventSubtype.city_asks_for_troops, city = "Kerma", sender = EventSender.city, refused = 1017,
            late = 1017, defeat = 1017)
        t.chained.add(tag = 1033, event = EventType.demand_increase, resource = Resource.papyrus, amount = 5,
            months = 2, city = "Pwenet")
        t.chained.add(tag = 1034, event = EventType.city_status_change, amount = 7, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Menat Khufu")
        t.chained.add(tag = 1035, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Kerma", ok = 1033)
        t.chained.add(tag = 1036, event = EventType.request, resource = Resource.henna, amount = 32, months = 12,
            subtype = EventSubtype.distant_battle, city = "Itjtawy", sender = EventSender.city)
        t.chained.add(tag = 1037, event = EventType.request, resource = Resource.henna, amount = 16, months = 9,
            subtype = EventSubtype.distant_battle, city = "Men-nefer", sender = EventSender.city)
        t.chained.add(tag = 1038, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Men-nefer")
        t.chained.add(tag = 1039, event = EventType.demand_increase, resource = Resource.papyrus, amount = 6,
            months = 2, city = "Kerma")
        t.chained.add(tag = 1040, event = EventType.request, resource = Resource.henna, amount = 32, months = 12,
            subtype = EventSubtype.distant_battle, city = "Men-nefer", sender = EventSender.city)
        t.chained.add(tag = 1041, event = EventType.request, resource = Resource.henna, amount = 16, months = 6,
            subtype = EventSubtype.distant_battle, city = "Men-nefer", sender = EventSender.city)
        t.chained.add(tag = 1042, event = EventType.city_status_change, amount = 8, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Itjtawy")
        t.chained.add(tag = 1043, event = EventType.demand_increase, trigger = EventTriggerType.recurring,
            resource = Resource.meat, amount = 5, months = 2, city = "Men-nefer")
        t.chained.add(tag = 1044, event = EventType.request, resource = Resource.henna, amount = 48, months = 12,
            subtype = EventSubtype.distant_battle, city = "Menat Khufu", sender = EventSender.city, ok = 1042,
            late = 1040, defeat = 1040)
        t.chained.add(tag = 1045, event = EventType.request, resource = Resource.henna, amount = 48, months = 12,
            subtype = EventSubtype.distant_battle, city = "Menat Khufu", sender = EventSender.city, ok = 1042,
            refused = 1044, late = 1040, defeat = 1040)

        t.calendar.add(tag = 2000, event = EventType.city_status_change, year = 1, month = Month.january,
            amount = 8, subtype = EventSubtype.city_fell_to_enemy, city = "Heh", queued = true,
            done = "event0_heh_fell_done")
        t.calendar.add(tag = 2001, event = EventType.city_status_change, year = 3, month = Month.january,
            amount = 5, subtype = EventSubtype.city_fell_to_enemy, city = "Iken", queued = true,
            done = "event1_iken_fell_done")
        t.calendar.add(tag = 2002, event = EventType.request, year = 3, month = Month.january,
            resource = Resource.pomegranates, amount = 16, months = 6, subtype = EventSubtype.festival,
            city = "Men-nefer", sender = EventSender.city, ok = 1004, refused = 1003, late = 1003, defeat = 1003,
            queued = true, done = "event2_pom_done")
        t.calendar.add(tag = 2010, event = EventType.request, year = 7, month = Month.august,
            resource = Resource.oil, amount = 1000, months = 6, subtype = EventSubtype.city_generic_trouble,
            city = "Men-nefer", sender = EventSender.city, ok = 1011, refused = 1015, late = 1015, defeat = 1015,
            queued = true, done = "event10_oil_done")
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        let ok = outcome == RequestOutcome.ok
        if (tag == 1004 && !ok) {
            if (pom_bounce_done) {
                self.fire(1003)
            }
            pom_bounce_done = true
        } elif (tag == 1014 && ok) {
            if (!oil_ladder_loop_done) {
                oil_ladder_loop_done = true
                self.fire(1013)
            }
        } elif (!ok && (tag == 2010 || (tag >= 1011 && tag <= 1014))) {
            hub15_done = true
        } elif (!ok && (tag == 1036 || tag == 1037)) {
            if (!hub15_done) {
                hub15_done = true
                self.fire(1015)
            }
        } elif (tag == 1024 && !ok && henna24_bounce_done) {
            self.fire(1026)
        } elif (tag == 1025 && !ok) {
            henna24_bounce_done = true
        } elif (tag == 1044 && !ok && henna48_bounce_done) {
            self.fire(1042)
        } elif (tag == 1045 && !ok) {
            henna48_bounce_done = true
        } elif (tag == 1033) {
            hub33_done = true
        }
    }
}
