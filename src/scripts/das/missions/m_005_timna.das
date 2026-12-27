module m_005_timna

require mission_tools

// Mission 5 — Timna, "An Expedition to Sinai". Rank 2 (Royal Scholar).
//
// - The raids are Bedouin, as the original events name them; the scenario enemy (Canaanite) sends no army.
[mission(id = 5)]
struct Timna : ChainMission {
    function config(var m : mission_config_t) {
        m.title = "Timna"
        m.map_file = "data/maps/m_005_timna.map"
        m.briefing_speech = "Voice/Mission/205_mission.mp3"
        m.victory_speech = "Voice/Mission/205_victory.mp3"

        m.choice_title = int2(144, 19)
        m.choice.add(id = 6, name = "Behdet", tooltip = int2(144, 20), pos = int2(640, 480))
        m.choice.add(id = 7, name = "Abydos", tooltip = int2(144, 21), pos = int2(620, 420))

        m.player_rank = 2
        m.initial_funds.set(12000, 6000, 6000, 6000, 4500)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)
        m.env.hide_nilometer = true

        m.goals.population = 2000
        m.goals.prosperity = 15
        m.goals.kingdom = 70
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.roadblock, BuildingType.low_bridge, BuildingType.firehouse,
            BuildingType.architect_post, BuildingType.police_station, BuildingType.village_palace,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.fort_infantry, BuildingType.fort_archers, BuildingType.weaponsmith,
            BuildingType.scribal_school, BuildingType.clay_pit, BuildingType.gemstone_mine, BuildingType.gold_mine,
            BuildingType.copper_mine, BuildingType.pottery_workshop, BuildingType.weaver_workshop,
            BuildingType.hunting_lodge, BuildingType.temple_seth, BuildingType.shrine_seth,
            BuildingType.festival_square, BuildingType.mortuary, BuildingType.stonemasons_guild,
            BuildingType.carpenters_guild
        ])

        m.entry_point = int2(47, 117)
        m.exit_point = int2(41, 28)
        m.invasion_points_land.set([(62, 9), (105, 35), (21, 51), (41, 109)])
        m.prey.add(tile = int2(82, 96))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Timna", kind = EmpireCity.ours, idx = 6, pos = int2(906, 456),
            produces = [Resource.gamemeat, Resource.weapons, Resource.clay, Resource.pottery, Resource.gems,
                Resource.copper],
            buys = [(Resource.fish, NO_LIMIT), (Resource.beer, NO_LIMIT), (Resource.linen, NO_LIMIT),
                (Resource.papyrus, NO_LIMIT)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 2, pos = int2(797, 1011), route = 4,
            cost_to_open = 1020,
            sells = [(Resource.clay, 1500), (Resource.pottery, 2500), (Resource.beer, 1500), (Resource.flax, 1500),
                (Resource.linen, 1500)], buys = [(Resource.papyrus, 1500)])
        m.cities.add(name = "Nubt", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(800, 933), route = 1,
            cost_to_open = 850, sells = [(Resource.gamemeat, 4000)])
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian_trading, idx = 5, pos = int2(687, 871), route = 2,
            cost_to_open = 800,
            sells = [(Resource.chickpeas, 1500), (Resource.pottery, 1500), (Resource.beer, 1500)],
            buys = [(Resource.copper, 4000)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh, idx = 0, pos = int2(535, 486), route = 5,
            cost_to_open = 460,
            sells = [(Resource.chickpeas, 1500), (Resource.pottery, 1500), (Resource.papyrus, 1500)],
            buys = [(Resource.lettuce, 1500), (Resource.bricks, 1500), (Resource.barley, 1500),
                (Resource.beer, 1500), (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Perwadjyt", kind = EmpireCity.egyptian, idx = 4, pos = int2(494, 364),
            cost_to_open = 5)

        m.routes.add(route = 1, points = [
            (817, 943), (820, 899), (807, 844), (790, 811), (788, 790), (785, 777), (778, 749), (767, 733),
            (765, 692), (779, 656), (767, 646), (753, 629), (741, 622), (716, 589), (691, 556), (682, 548),
            (690, 504), (700, 498), (722, 497), (756, 503), (778, 503), (794, 495), (831, 496), (895, 499),
            (932, 478)
        ])
        m.routes.add(route = 2, points = [
            (709, 885), (758, 834), (779, 810), (757, 728), (779, 654), (759, 638), (739, 620), (721, 596),
            (717, 574), (701, 564), (683, 547), (683, 522), (688, 508), (728, 499), (774, 501), (790, 495),
            (845, 500), (856, 500), (904, 497), (934, 481)
        ])
        m.routes.add(route = 4, points = [
            (811, 1023), (816, 950), (761, 935), (736, 848), (759, 832), (777, 812), (771, 765), (765, 751),
            (759, 715), (771, 679), (779, 655), (759, 640), (752, 629), (716, 590), (683, 551), (682, 524),
            (705, 497), (744, 501), (765, 503), (784, 504), (816, 497), (840, 497), (853, 503), (930, 479)
        ])
        m.routes.add(route = 5, points = [
            (572, 514), (661, 502), (693, 501), (765, 506), (788, 496), (804, 495), (833, 495), (855, 503),
            (897, 499), (936, 477)
        ])
        m.routes.add(route = 15, points = [(1131, 629), (1068, 551), (1018, 520), (934, 479)])
        m.routes.add(route = 16, points = [(992, 349), (946, 411), (934, 480)])
        m.routes.add(route = 17, points = [(873, 343), (895, 418), (918, 443)])
        m.routes.add(route = 18, points = [(894, 655), (918, 567), (877, 525)])

        m.ornaments.add(pos = int2(522, 492), image = "pharaoh_general/empire_bits_00120")

        m.add_region_labels()
        m.move_label("#eastern_africa", int2(1002, 1557))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_history_military"
        t.image_packs.set([Pack.enemy_canaanite, Pack.enemy_egyptian])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open

        t.scenario_events.add(tag = 7013, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 45, months = 12, point = 3,
            point_range = int2(1, 4))

        t.chained.add(tag = 101, event = EventType.reputation_increase, amount = 4)
        t.chained.add(tag = 102, event = EventType.reputation_decrease, amount = 2)
        t.chained.add(tag = 103, event = EventType.reputation_decrease, amount = 1)
        t.chained.add(tag = 201, event = EventType.reputation_increase, amount = 4, ok = 204)
        t.chained.add(tag = 202, event = EventType.reputation_decrease, amount = 2)
        t.chained.add(tag = 203, event = EventType.reputation_decrease, amount = 1)
        t.chained.add(tag = 204, event = EventType.city_status_change, subtype = EventSubtype.new_trade_route,
            city = "Men-nefer")
        t.chained.add(tag = 301, event = EventType.reputation_increase, amount = 4, ok = 304)
        t.chained.add(tag = 302, event = EventType.reputation_decrease, amount = 2)
        t.chained.add(tag = 303, event = EventType.reputation_decrease, amount = 3)
        t.chained.add(tag = 304, event = EventType.gift_from_pharaoh, resource = Resource.chickpeas, amount = 16)
        t.chained.add(tag = 401, event = EventType.reputation_increase, amount = 4, ok = 404)
        t.chained.add(tag = 402, event = EventType.reputation_decrease, amount = 2)
        t.chained.add(tag = 404, event = EventType.city_status_change, subtype = EventSubtype.new_trade_route,
            city = "Men-nefer")

        t.calendar.add(tag = 1, event = EventType.request, year = 0, month = Month.september, or_later = true,
            resource = Resource.copper, amount = 5, months = 9, ok = 101, refused = 102, late = 103,
            done = "pharaoh_requested_copper")
        t.calendar.add(tag = 2, event = EventType.request, year = 2, month = Month.may, or_later = true,
            resource = Resource.gems, amount = 15, months = 12, ok = 201, refused = 202, late = 203,
            done = "pharaoh_requested_gems")
        t.calendar.add(tag = 3, event = EventType.request, year = 2, month = Month.september, or_later = true,
            resource = Resource.deben, amount = 885, months = 12, ok = 301, refused = 302, late = 303,
            done = "pharaoh_requested_deben")
        t.calendar.add(tag = 4, event = EventType.request, year = 7, month = Month.april, or_later = true,
            resource = Resource.weapons, amount = 11, months = 12, ok = 401, refused = 402,
            done = "pharaoh_requested_weapons")

        t.raids.add(key = "i4", id = 4, year = 2, month = Month.august, invader = EventInvader.beduins, size = 9,
            months = 12, point = 2)
        t.raids.add(key = "i8", id = 8, year = 3, month = Month.october, invader = EventInvader.beduins, size = 16,
            months = 9, point = 1, target = EventAttack.vaults, recurring = true)
        t.raids.add(key = "i9", id = 9, year = 5, month = Month.january, invader = EventInvader.beduins, size = 24,
            months = 7, point_range = int2(1, 4), target = EventAttack.vaults, recurring = true)
    }

    function goal_tooltip() : string {
        if (!built(BuildingType.hunting_lodge) || !built(BuildingType.granary) || !built(BuildingType.bazaar)) {
            return "#mission5_goal_food"
        }
        if (!built(BuildingType.water_supply)) {
            return "#mission5_goal_water"
        }
        if (!built(BuildingType.copper_mine) || !built(BuildingType.gemstone_mine)
                || !built(BuildingType.storage_yard)) {
            return "#mission5_goal_mines"
        }
        if (!mission_flag("pharaoh_requested_copper") && yards_stored(Resource.copper) < 5) {
            return "#mission5_goal_stock_copper"
        }
        if (!built(BuildingType.weaponsmith) || !built(BuildingType.recruiter)) {
            return "#mission5_goal_military_industry"
        }
        if (!built(BuildingType.fort_infantry) && !built(BuildingType.fort_archers)) {
            return "#mission5_goal_fort"
        }
        if (!mission_flag("pharaoh_requested_gems") && yards_stored(Resource.gems) < 15) {
            return "#mission5_goal_gems_trade"
        }
        if (!mission_flag("pharaoh_requested_deben") && city_finance_treasury() < 885) {
            return "#mission5_goal_deben"
        }
        if (!mission_flag("pharaoh_requested_weapons") && yards_stored(Resource.weapons) < 11) {
            return "#mission5_goal_weapons"
        }
        return "#mission5_goal_win"
    }
}
