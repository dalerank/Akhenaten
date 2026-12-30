module m_033_sauty

require mission_base

// Mission 33 — Sauty (Lykopolis), "Egypt Reclaimed". Rank 10 (Pharaoh).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - Kerma has no goods here, unlike in the original, so the event that opens it only shows a message.
// - No army is sent except Pharaoh's; the Hyksos are only the scenario enemy.
[mission(id = 33)]
struct Sauty : MissionBase {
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

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_47(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.city_status(0, EventSubtype.city_fell_to_enemy, year = 1, city = "Heh")
        t.city_status(1, EventSubtype.city_fell_to_enemy, year = 3, city = "Iken", ok = 2)
        t.request(2, Resource.pomegranates, 16, delay_range = int2(2, 4), months = 6, subtype = EventSubtype.festival,
            city = "Kerma", ok = 4, refused = 3, late = 3)
        t.city_status(3, EventSubtype.new_trade_route, delay_range = int2(2, 4), city = "Kerma", ok = 5,
            ok_reason = EventReason.no_cause)
        t.request(4, Resource.pomegranates, 16, delay = 12, months = 6, subtype = EventSubtype.festival,
            city = "Kerma", ok = 3, refused = 2, late = 2)
        t.request(5, Resource.pomegranates, 32, delay_range = int2(60, 72), months = 12,
            subtype = EventSubtype.famine, city = "Kerma", ok = 6, refused = 7,
            refused_reason = EventReason.direct_result, late = 7, late_reason = EventReason.direct_result)
        t.gift(6, Resource.deben, 2500, delay = 1, city = "Kerma", ok = 8, refused = 8, late = 8)
        t.city_status(7, EventSubtype.lost_trade_route, delay = 1, city = "Kerma")
        t.demand_rises(8, Resource.luxury_goods, or_resources = [Resource.linen], delay = 2, city = "Kerma", ok = 9)
        t.price(9, Resource.linen, 30, delay_range = int2(24, 36))
        t.request(10, Resource.deben, 1000, year = 7, month = Month.august, months = 6,
            subtype = EventSubtype.city_generic_trouble, city = "Rowarty", ok = 11, refused = 15, late = 15)
        t.request(11, Resource.deben, 1000, delay = 12, months = 6, subtype = EventSubtype.city_generic_trouble,
            city = "Rowarty", ok = 12, refused = 15, late = 15)
        t.request(12, Resource.deben, 1500, delay = 12, months = 6, city = "Rowarty", ok = 13, refused = 15,
            late = 15)
        t.request(13, Resource.deben, 2000, delay = 6, months = 3, subtype = EventSubtype.city_generic_trouble,
            city = "Rowarty", ok = 14, refused = 15, late = 15)
        t.request(14, Resource.deben, 2500, delay = 12, months = 6, city = "Rowarty", ok = 13, refused = 15,
            late = 15)
        t.demand_falls(15, Resource.timber, or_resources = [Resource.papyrus, Resource.luxury_goods],
            delay_range = int2(1, 3), city = "Bubastis", ok = 16, ok_reason = EventReason.no_cause)
        t.request(16, Resource.troops, 32, delay = 2, months = 6, subtype = EventSubtype.city_asks_for_troops,
            city = "Bubastis", ok = 33, refused = 17, late = 32, defeat = 32)
        t.city_status(17, EventSubtype.city_fell_to_enemy, delay = 2, city = "Bubastis", ok = 18)
        t.city_status(18, EventSubtype.lost_trade_route, delay = 1, city = "Bubastis", ok = 19)
        t.demand_falls(19, Resource.bricks, or_resources = [Resource.papyrus, Resource.meat], delay = 9,
            city = "Itjtawy", ok = 20)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.request(20, Resource.troops, 24, delay_range = int2(6, 9), months = 9,
            subtype = EventSubtype.city_asks_for_troops, city = "Itjtawy", ok = 29, refused = 21, late = 28,
            defeat = 28)
        t.city_status(21, EventSubtype.city_fell_to_enemy, delay_range = int2(6, 12), city = "Itjtawy", ok = 22)
        t.city_status(22, EventSubtype.lost_trade_route, delay = 1, city = "Itjtawy", ok = 23)
        t.request(23, Resource.troops, 16, delay_range = int2(12, 18), months = 12,
            subtype = EventSubtype.distant_battle, city = "Itjtawy", ok = 26, refused = 24, late = 24, defeat = 24)
        t.request(24, Resource.troops, 24, delay_range = int2(12, 18), months = 12,
            subtype = EventSubtype.distant_battle, city = "Itjtawy", ok = 26, refused = 25, late = 25, defeat = 25)
        t.request(25, Resource.troops, 24, delay_range = int2(12, 18), months = 12,
            subtype = EventSubtype.distant_battle, city = "Itjtawy", ok = 26, refused = 24, late = 24, defeat = 24)
        t.city_status(26, EventSubtype.foreign_city_conquered, delay = 1, city = "Itjtawy", ok = 27)
        t.city_status(27, EventSubtype.new_trade_route, delay = 1, city = "Itjtawy", ok = 29)
        t.request(28, Resource.troops, 16, delay_range = int2(18, 24), months = 12,
            subtype = EventSubtype.distant_battle, city = "Itjtawy", ok = 29, refused = 21, late = 21, defeat = 21)
        t.demand_rises(29, Resource.bricks, or_resources = [Resource.papyrus, Resource.meat], delay = 1,
            city = "Itjtawy", ok = 30)
        t.request(30, Resource.troops, 32, delay_range = int2(12, 24), months = 12,
            subtype = EventSubtype.distant_battle, city = "Bubastis", ok = 34, refused = 19, late = 31, defeat = 31)
        t.request(31, Resource.troops, 16, delay_range = int2(6, 12), months = 6,
            subtype = EventSubtype.distant_battle, city = "Bubastis", ok = 34, refused = 19, late = 19, defeat = 19)
        t.request(32, Resource.troops, 20, delay_range = int2(3, 6), months = 9,
            subtype = EventSubtype.city_asks_for_troops, city = "Bubastis", ok = 33, refused = 17, late = 17,
            defeat = 17)
        t.demand_rises(33, Resource.luxury_goods, or_resources = [Resource.timber, Resource.papyrus], delay = 1,
            city = "Bubastis", ok = 36)
        t.city_status(34, EventSubtype.foreign_city_conquered, delay = 1, city = "Bubastis", ok = 35)
        t.city_status(35, EventSubtype.new_trade_route, delay = 1, city = "Bubastis", ok = 33)
        t.request(36, Resource.troops, 32, delay_range = int2(12, 24), months = 12,
            subtype = EventSubtype.distant_battle, city = "Rowarty", ok = 38, refused = 15, late = 37, defeat = 37)
        t.request(37, Resource.troops, 16, delay_range = int2(6, 12), months = 9,
            subtype = EventSubtype.distant_battle, city = "Rowarty", ok = 38, refused = 15, late = 15, defeat = 15)
        t.city_status(38, EventSubtype.foreign_city_conquered, delay = 1, city = "Rowarty", ok = 39)
        t.demand_rises(39, Resource.luxury_goods, or_resources = [Resource.timber, Resource.papyrus], delay = 2,
            city = "Bubastis", ok = 40, ok_reason = EventReason.incidentally)
    }

    function events_40_to_47(var t : mission_timeline_t) {
        t.request(40, Resource.troops, 32, delay = 24, months = 12, subtype = EventSubtype.distant_battle,
            city = "Sharuhen", ok = 42, refused = 44, late = 41, defeat = 41)
        t.request(41, Resource.troops, 16, delay_range = int2(3, 6), months = 6,
            subtype = EventSubtype.distant_battle, city = "Sharuhen", ok = 42, refused = 44, late = 44, defeat = 44)
        t.city_status(42, EventSubtype.foreign_city_conquered, delay = 1, city = "Sharuhen")
        t.demand_rises(43, Resource.straw, or_resources = [Resource.bricks, Resource.meat], year = 1,
            recurring = true, city = "Itjtawy")
        t.request(44, Resource.troops, 48, delay_range = int2(24, 36), months = 12,
            subtype = EventSubtype.distant_battle, city = "Sharuhen", ok = 42, refused = 45, late = 40, defeat = 40)
        t.request(45, Resource.troops, 48, delay_range = int2(24, 36), months = 12,
            subtype = EventSubtype.distant_battle, city = "Sharuhen", ok = 42, refused = 44, late = 40, defeat = 40)
        t.invasion(46, EventInvader.egypt, 50, by_favour = true, months = 9, point = 1, ok = 47,
            ok_reason = EventReason.specific)
        t.invasion(47, EventInvader.egypt, 50, point = 2)
    }
}
