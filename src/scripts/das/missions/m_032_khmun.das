module m_032_khmun

require mission_base

// Mission 32 — Khmun (Hermopolis), "Egypt Reclaimed". Rank 10 (Pharaoh).
//
// - Kerma has no route, so the events that open it only show a message.
// - The map has no invasion points, so raids come in by the map exit. The raid i4 follows every outcome of
//   request 2002; a refusal also starts the chained invasion 1004, so then two attacks come.
// - Most chained events of the original go on to the next one, here they stop: those links were set before their target
//   existed and never worked, so they are left out.
// - Tags: 1000 + i events that only another event starts, 2000 + i calendar events, 7000 + i Pharaoh's army; i and the
//   raid ids are event indices of the original scenario.
[mission(id = 32)]
struct Khmun : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Khmun"
        m.map_file = "data/maps/m_032_khmun.map"
        m.briefing_speech = "Voice/Mission/232_mission.mp3"
        m.victory_speech = "Voice/Mission/232_victory.mp3"

        m.choice_title = int2(144, 67)
        m.choice.add(id = 34, name = "Byblos", tooltip = int2(144, 68), pos = int2(620, 420))
        m.choice.add(id = 35, name = "Baki", tooltip = int2(144, 69), pos = int2(640, 480))

        m.player_rank = 10
        m.initial_funds.set(17996, 8998, 8998, 8998, 6748)
        m.rescue_loans.set(7000, 4700, 3500, 2300, 1800)
        m.debt_interest.set(10, 15, 20, 25, 30)
        m.reset_personal_savings = true

        m.goals.population = 6000
        m.goals.culture = 55
        m.goals.prosperity = 50
        m.goals.monuments = 18
        m.goals.kingdom = 75
        m.goals.housing_level = 14
        m.start_ratings.monument = 13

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
            BuildingType.clay_pit, BuildingType.reed_gatherer, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.copper_mine, BuildingType.small_mudbrick_pyramid,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_ptah, BuildingType.shrine_ptah,
            BuildingType.temple_seth, BuildingType.shrine_seth, BuildingType.temple_complex_ra,
            BuildingType.temple_complex_ptah, BuildingType.temple_complex_seth, BuildingType.festival_square,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.pavillion, BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library
        ])
        m.burial_provisions.set([
            (Resource.weapons, 5), (Resource.beer, 20), (Resource.linen, 32), (Resource.luxury_goods, 20),
            (Resource.papyrus, 10)
        ])

        m.entry_point = int2(16, 53)
        m.exit_point = int2(109, 39)
        m.river_entry_point = int2(41, 30)
        m.river_exit_point = int2(39, 32)
        m.disembark_points.set([(-1, -1), (-1, -1), (75, 47)])
        m.predators.add(tile = int2(50, 32))
        m.predators.add(tile = int2(79, 35))
        m.predators.add(tile = int2(30, 92))
        m.predators.add(tile = int2(38, 39))

        m.map_buildings.add(hint = "small mudbrick pyramid, finished", kind = BuildingType.small_mudbrick_pyramid,
            tile = int2(81, 81))
        m.map_buildings.add(hint = "bottom corner", kind = BuildingType.tower, tile = int2(91, 91))
        m.map_buildings.add(hint = "right corner", kind = BuildingType.tower, tile = int2(91, 77))
        m.map_buildings.add(hint = "gate in the upper left wall", kind = BuildingType.decorative_gatehouse,
            tile = int2(77, 82), orientation = 0)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(76, 85), orientation = 3, variation = 0)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(76, 83), orientation = 3, variation = 0)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(74, 85), orientation = 3, variation = 0)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(74, 83), orientation = 3, variation = 0)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(72, 85), orientation = 3, variation = 0)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(72, 83), orientation = 3, variation = 0)
        m.map_buildings.add(hint = "large statue by the pyramid", kind = BuildingType.large_statue,
            tile = int2(73, 87), orientation = 3, variation = 1)
        m.map_buildings.add(hint = "large statue by the pyramid", kind = BuildingType.large_statue,
            tile = int2(73, 79), orientation = 3, variation = 1)
        m.map_buildings.add(hint = "left corner", kind = BuildingType.tower, tile = int2(77, 91))
        m.map_buildings.add(hint = "top corner", kind = BuildingType.tower, tile = int2(77, 77))
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(77, 93), orientation = 2, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(76, 92), orientation = 3, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(92, 93), orientation = 2, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(93, 92), orientation = 1, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(93, 77), orientation = 1, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(92, 76), orientation = 0, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(77, 76), orientation = 0, variation = 1)
        m.map_buildings.add(hint = "small statue by the pyramid", kind = BuildingType.small_statue,
            tile = int2(76, 77), orientation = 3, variation = 1)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Khmun", kind = EmpireCity.ours, idx = 6, pos = int2(577, 758),
            produces = [Resource.chickpeas, Resource.barley, Resource.flax, Resource.stone],
            buys = [(Resource.pottery, NO_LIMIT), (Resource.timber, NO_LIMIT), (Resource.papyrus, NO_LIMIT)])
        m.cities.add(name = "Itjtawy", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(580, 549), route = 1,
            cost_to_open = 450, by_sea = true,
            sells = [(Resource.meat, NO_LIMIT), (Resource.straw, 4000), (Resource.pottery, 2500),
                (Resource.linen, 2500), (Resource.papyrus, 2500), (Resource.limestone, 2500)],
            buys = [(Resource.beer, 2500)])
        m.cities.add(name = "Tyre", kind = EmpireCity.foreign_trading, idx = 14, pos = int2(877, 121), route = 2,
            cost_to_open = 1250, by_sea = true,
            sells = [(Resource.luxury_goods, 2500), (Resource.timber, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Pwenet", kind = EmpireCity.foreign_trading, idx = 10, pos = int2(1133, 1325),
            route = 3, cost_to_open = 1250, sells = [(Resource.luxury_goods, 2500)])
        m.cities.add(name = "Sharuhen", kind = EmpireCity.foreign_trading, idx = 13, pos = int2(836, 359),
            route = 6, cost_to_open = 500,
            sells = [(Resource.clay, 2500), (Resource.barley, 2500), (Resource.copper, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 7, pos = int2(551, 479),
            route = 19, cost_to_open = 400, sells = [(Resource.pottery, 2500), (Resource.papyrus, 1500)],
            buys = [(Resource.bricks, 1500), (Resource.barley, 2500), (Resource.beer, 4000),
                (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Bubastis", kind = EmpireCity.egyptian, idx = 0, pos = int2(573, 416), route = 9)
        m.cities.add(name = "Gaza", kind = EmpireCity.foreign, idx = 1, pos = int2(846, 280))
        m.cities.add(name = "Heh", kind = EmpireCity.egyptian, idx = 2, pos = int2(698, 1414), route = 7)
        m.cities.add(name = "Iken", kind = EmpireCity.egyptian, idx = 3, pos = int2(735, 1380), route = 8)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 5, pos = int2(732, 1491))
        m.cities.add(name = "Menat Khufu", kind = EmpireCity.egyptian, idx = 8, pos = int2(578, 720))
        m.cities.add(name = "Rowarty", kind = EmpireCity.foreign, idx = 11, pos = int2(612, 389), route = 4,
            cost_to_open = 500)
        m.cities.add(name = "Sawu", kind = EmpireCity.egyptian, idx = 12, pos = int2(907, 834))
        m.cities.add(name = "Waset", kind = EmpireCity.egyptian, idx = 15, pos = int2(811, 968))

        m.ornaments.add(pos = int2(519, 441), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(420, 649), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(498, 512), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(558, 574), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(615, 707), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(635, 711), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(599, 512), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(616, 733), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(524, 530), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(579, 494), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(873, 841), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(845, 975), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(813, 1204), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(852, 900), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(390, 1050), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(767, 1331), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(715, 1381), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(830, 900), image = "pharaoh_general/empire_bits_00121")
        m.ornaments.add(pos = int2(840, 960), image = "pharaoh_general/empire_bits_00115")
        m.ornaments.add(pos = int2(665, 1413), image = "pharaoh_general/empire_bits_00125")
        m.ornaments.add(pos = int2(605, 422), image = "pharaoh_general/empire_bits_00121")

        m.add_region_labels()
        m.move_label("#lower_egypt", int2(417, 466))
        m.move_label("#upper_egypt", int2(684, 996))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_hermopolis"
        t.image_packs.set([Pack.enemy_hyksos, Pack.enemy_egyptian])
        t.empire_map = 21
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.hyksos

        t.scenario_events.add(tag = 7020, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 70, months = 5, point = 1,
            ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7022, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 35, point = 1,
            point_range = int2(1, 8))

        t.chained_group("chain_leaves_wired")
        t.chained.add(tag = 1003, event = EventType.demand_increase, resource = Resource.beer, amount = 5,
            months = 2, city = "Iken")
        t.chained.add(tag = 1004, event = EventType.invasion, amount = 16, months = 9)
        t.chained.add(tag = 1007, event = EventType.demand_decrease, resource = Resource.beer, amount = 5,
            months = 2, city = "Kerma")
        t.chained.add(tag = 1005, event = EventType.request, resource = Resource.troops, amount = 32, months = 6,
            subtype = EventSubtype.city_asks_for_troops, city = "Itjtawy", sender = EventSender.city,
            refused = 1007, late = 1007, defeat = 1007)
        t.chained.add(tag = 1006, event = EventType.gift_from_pharaoh, resource = Resource.papyrus, amount = 16,
            months = 2, city = "Iken")
        t.chained.add(tag = 1008, event = EventType.request, resource = Resource.henna, amount = 32, months = 9,
            subtype = EventSubtype.distant_battle, city = "Iken", sender = EventSender.city)
        t.chained.add(tag = 1009, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Itjtawy")
        t.chained.add(tag = 1010, event = EventType.invasion, amount = 32, months = 3)
        t.chained.add(tag = 1011, event = EventType.request, resource = Resource.henna, amount = 16, months = 6,
            subtype = EventSubtype.distant_battle, city = "Iken", sender = EventSender.city, ok = 1009,
            refused = 1008, late = 1008, defeat = 1008)
        t.chained.add(tag = 1012, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.new_trade_route, city = "Kerma")
        t.chained.add(tag = 1013, event = EventType.invasion, amount = 48, months = 6)
        t.chained.add(tag = 1014, event = EventType.request, resource = Resource.henna, amount = 48, months = 12,
            subtype = EventSubtype.distant_battle, city = "Khmun", sender = EventSender.city)
        t.chained.add(tag = 1015, event = EventType.city_status_change, amount = 5, months = 2,
            subtype = EventSubtype.foreign_city_conquered, city = "Iken")
        t.chained.add(tag = 1016, event = EventType.gift_from_pharaoh, resource = Resource.limestone, amount = 64,
            months = 2, subtype = EventSubtype.distant_battle, city = "Khmun")
        t.chained.add(tag = 1017, event = EventType.gift_from_pharaoh, resource = Resource.pottery, amount = 20,
            months = 2, city = "Men-nefer")
        t.chained.add(tag = 1018, event = EventType.invasion, amount = 29, months = 6,
            subtype = EventSubtype.distant_battle)
        t.chained.add(tag = 1019, event = EventType.invasion, amount = 39, months = 6)
        t.chained.add(tag = 1021, event = EventType.message, amount = 8, months = 2,
            subtype = EventSubtype.msg_city_saved, city = "Itjtawy", ok = 1006)
        t.chained.add(tag = 1022, event = EventType.invasion, amount = 35, months = 0)

        t.calendar.add(tag = 2000, event = EventType.city_status_change, year = 1, month = Month.january,
            amount = 6, subtype = EventSubtype.city_fell_to_enemy, city = "Heh", queued = true,
            done = "event0_heh_fell_done")
        t.calendar.add(tag = 2001, event = EventType.city_status_change, year = 3, month = Month.april, amount = 5,
            subtype = EventSubtype.city_fell_to_enemy, city = "Iken", queued = true, done = "event1_iken_fell_done")
        t.calendar.add(tag = 2002, event = EventType.request, year = 2, month = Month.january,
            resource = Resource.henna, amount = 16, months = 12, subtype = EventSubtype.distant_battle,
            city = "Men-nefer", sender = EventSender.city, ok = 1003, refused = 1004, late = 1004, defeat = 1004,
            queued = true, done = "event2_henna_done")
        t.calendar.add(tag = 2023, event = EventType.city_status_change, year = 5, month = Month.january,
            amount = 7, subtype = EventSubtype.new_trade_route, city = "Kerma", queued = true,
            done = "event23_kerma_done")

        t.raids.add(key = "i4", id = 4, size = 16, months = 9, point = 1, target = EventAttack.best_buildings,
            fires = 1005)
        t.raids.add(key = "i10", id = 10, size = 32, months = 3, point = 2, target = EventAttack.best_buildings,
            fires = 1008)
        t.raids.add(key = "i13", id = 13, size = 48, months = 6, point = 2, target = EventAttack.best_buildings,
            fires = 1014)
        t.raids.add(key = "i18", id = 18, size = 29, months = 6, point = 2, next = "i19", next_delay = 10)
        t.raids.add(key = "i19", id = 19, size = 39, months = 6, point = 2, next = "i18", next_delay = 11)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (tag == 2002) {
            if (outcome == RequestOutcome.ok) {
                self.fire(1003)
            }
            self.schedule_raid("i4", 12, outcome == RequestOutcome.ok ? 1003 : 0)
        } elif (tag == 1008 && outcome == RequestOutcome.refused) {
            self.schedule_raid("i10", 5)
        } elif (tag == 1008 && outcome == RequestOutcome.ok) {
            self.schedule_raid("i13", 8, 1012)
        } elif (tag == 1017 && outcome == RequestOutcome.ok) {
            self.schedule_raid("i18", 11)
        }
    }
}
