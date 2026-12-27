module m_008_selima

require mission_tools

// Mission 8 — Selima, "The Road to Africa". Rank 3 (Royal Scribe).
//
// - The luxury request comes every 2 years from year 1 with the tags 10, 20, 30, ... and 1 to 4 more for its outcomes.
// - The original troops request opens a route to Kyrene, which is display-only; Men-nefer is opened instead so the reward
//   is playable.
// - The request for 4 troops is made once, by the luxury request or raid i25, whichever is first; later ones lead to it.
[mission(id = 8)]
struct Selima : ChainMission {
    pharaoh_luxury_request_count : int = 0
    pharaoh_troops_requested_2 : bool = false

    function config(var m : mission_config_t) {
        m.title = "Selima"
        m.map_file = "data/maps/m_008_selima.map"
        m.briefing_speech = "Voice/Mission/208_mission.mp3"
        m.victory_speech = "Voice/Mission/208_victory.mp3"
        m.next_mission = 10

        m.player_rank = 3
        m.initial_funds.set(12000, 6000, 6000, 6000, 4500)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)
        m.debt_interest.set(10, 15, 20, 25, 30)
        m.env.hide_nilometer = true

        m.goals.population = 3000
        m.goals.culture = 20
        m.goals.prosperity = 20
        m.goals.kingdom = 55
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.low_bridge, BuildingType.firehouse, BuildingType.architect_post,
            BuildingType.police_station, BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician,
            BuildingType.dentist, BuildingType.village_palace, BuildingType.hunting_lodge, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.wood_cutters, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.papyrus_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.recruiter, BuildingType.weaponsmith, BuildingType.fort_charioteers,
            BuildingType.fort_archers, BuildingType.fort_infantry, BuildingType.temple_seth,
            BuildingType.shrine_seth, BuildingType.temple_ra, BuildingType.shrine_ra,
            BuildingType.temple_complex_seth, BuildingType.temple_complex_altar_anubis,
            BuildingType.temple_complex_oracle_sekhmet, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school
        ])

        m.entry_point = int2(35, 20)
        m.exit_point = int2(90, 77)
        m.invasion_points_land.set([(99, 65), (8, 62), (69, 13)])
        m.prey.add(tile = int2(70, 49))
        m.prey.add(tile = int2(53, 87))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Selima Oasis", kind = EmpireCity.ours, idx = 9, pos = int2(615, 1354),
            produces = [Resource.gamemeat, Resource.timber],
            buys = [(Resource.clay, NO_LIMIT), (Resource.pottery, NO_LIMIT), (Resource.beer, NO_LIMIT),
                (Resource.linen, NO_LIMIT), (Resource.papyrus, NO_LIMIT), (Resource.copper, NO_LIMIT)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.pharaoh_trading, idx = 5, pos = int2(530, 485),
            route = 1, cost_to_open = 1100,
            sells = [(Resource.chickpeas, 2500), (Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Timna", kind = EmpireCity.egyptian_trading, idx = 10, pos = int2(906, 456), route = 2,
            cost_to_open = 1650,
            sells = [(Resource.weapons, 2500), (Resource.clay, 2500), (Resource.pottery, 2500),
                (Resource.copper, 2500)],
            buys = [(Resource.fish, 2500), (Resource.beer, 2500), (Resource.linen, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Behdet", kind = EmpireCity.egyptian_trading, idx = 1, pos = int2(836, 1069), route = 3,
            cost_to_open = 400,
            sells = [(Resource.fish, 2500), (Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500),
                (Resource.reeds, 2500), (Resource.papyrus, 2500), (Resource.granite, 2500)],
            buys = [(Resource.bricks, 2500), (Resource.linen, 2500), (Resource.gems, 2500),
                (Resource.luxury_goods, 2500), (Resource.timber, 2500)])
        m.cities.add(name = "Abedju", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(696, 907), route = 4,
            cost_to_open = 500,
            sells = [(Resource.fish, 2500), (Resource.barley, 2500), (Resource.beer, 2500), (Resource.linen, 2500),
                (Resource.stone, 2500)],
            buys = [(Resource.gamemeat, 2500), (Resource.clay, 2500), (Resource.bricks, 2500),
                (Resource.timber, 2500), (Resource.papyrus, 2500), (Resource.limestone, 2500),
                (Resource.granite, 2500), (Resource.sandstone, 2500)])
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign_trading, idx = 3, pos = int2(729, 1489), route = 9,
            cost_to_open = 450, sells = [(Resource.luxury_goods, 1500)],
            buys = [(Resource.linen, 2500), (Resource.luxury_goods, 1500)])
        m.cities.add(name = "Byblos", kind = EmpireCity.foreign, idx = 2, pos = int2(891, 68), route = 10)
        m.cities.add(name = "Kyrene", kind = EmpireCity.foreign, idx = 4, pos = int2(22, 341), route = 8)
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 7, pos = int2(797, 1011), route = 6)
        m.cities.add(name = "Nubt", kind = EmpireCity.egyptian, idx = 8, pos = int2(800, 933), route = 7)

        m.routes.add(route = 1, points = [
            (631, 1376), (458, 804), (404, 622), (394, 578), (395, 551), (409, 527), (432, 515), (465, 509),
            (561, 505)
        ])
        m.routes.add(route = 2, points = [
            (647, 1370), (894, 1182), (1020, 1205), (1056, 1206), (1074, 1187), (1074, 1167), (1061, 1110),
            (1058, 1065), (1043, 1041), (1041, 1013), (1007, 930), (926, 850), (915, 848), (883, 859), (869, 862),
            (854, 855), (837, 837), (831, 813), (846, 799), (861, 798), (871, 789), (871, 773), (841, 738),
            (827, 712), (788, 673), (720, 624), (677, 562), (666, 512), (681, 486), (733, 473), (921, 472)
        ])
        m.routes.add(route = 3, points = [(636, 1367), (689, 1296), (852, 1083)])
        m.routes.add(route = 4, points = [(633, 1375), (708, 924)])
        m.routes.add(route = 9, points = [
            (746, 1511), (733, 1532), (722, 1546), (706, 1544), (686, 1536), (669, 1531), (671, 1518), (669, 1505),
            (667, 1498), (662, 1479), (657, 1462), (648, 1448), (638, 1418), (634, 1391), (633, 1375)
        ])
        m.routes.add(route = 6, points = [(56, 427), (357, 975), (622, 1372)])
        m.routes.add(route = 7, deviation = 40, points = [(633, 1375), (800, 933)])
        m.routes.add(route = 8, deviation = 60, points = [(633, 1375), (22, 341)])
        m.routes.add(route = 10, deviation = 50, points = [(633, 1375), (891, 68)])

        m.ornaments.add(pos = int2(510, 490), image = "pharaoh_general/empire_bits_00120")
        m.ornaments.add(pos = int2(839, 1095), image = "pharaoh_general/empire_bits_00119")
        m.ornaments.add(pos = int2(666, 891), image = "pharaoh_general/empire_bits_00119")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_the_finer_things_tutorial"
        t.image_packs.set([Pack.enemy_libian, Pack.enemy_egyptian, Pack.temple_seth])
        t.empire_map = 0
        t.empire_access = EmpireAccess.open

        t.scenario_events.add(tag = 7018, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.pharaoh, amount = 63,
            amount_range = int2(40, 75), months = 9, point = 1)

        t.chained.add(tag = 10, event = EventType.request, resource = Resource.luxury_goods, amount = 2, months = 4,
            ok = 11, refused = 12, late = 13)
        t.chained.add(tag = 11, event = EventType.reputation_increase, amount = 10)
        t.chained.add(tag = 12, event = EventType.reputation_decrease, amount = 19)
        t.chained.add(tag = 13, event = EventType.reputation_increase, amount = 2, ok = 14)
        t.chained.add(tag = 14, event = EventType.city_status_change, amount = 3,
            subtype = EventSubtype.city_under_siege, city = "Kerma")
        t.chained.add(tag = 310, event = EventType.message, amount = 2, subtype = EventSubtype.msg_city_saved,
            city = "Nubt", ok = 311)
        t.chained.add(tag = 311, event = EventType.city_status_change, amount = 4,
            subtype = EventSubtype.new_trade_route, city = "Men-nefer")
        t.chained.add(tag = 312, event = EventType.message, amount = 3,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Nubt", ok = 313)
        t.chained.add(tag = 313, event = EventType.reputation_decrease, amount = 10)
        t.chained.add(tag = 801, event = EventType.reputation_increase, amount = 2, ok = 710)
        t.chained.add(tag = 710, event = EventType.city_status_change, amount = 3,
            subtype = EventSubtype.city_under_siege, city = "Kerma")
        t.chained.add(tag = 1011, event = EventType.reputation_increase, amount = 2)
        t.chained_group("troops4_wired")
        t.chained.add(tag = 4, event = EventType.request, resource = Resource.troops, amount = 4, months = 16,
            subtype = EventSubtype.distant_battle, ok = 410, refused = 413, late = 415)
        t.chained.add(tag = 410, event = EventType.message, amount = 5, subtype = EventSubtype.msg_battle_won,
            city = "Men-nefer", ok = 411)
        t.chained.add(tag = 411, event = EventType.city_status_change, amount = 2,
            subtype = EventSubtype.new_trade_route, city = "Men-nefer", ok = 412)
        t.chained.add(tag = 412, event = EventType.reputation_increase, amount = 2)
        t.chained.add(tag = 413, event = EventType.message, amount = 7,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Kyrene", ok = 414)
        t.chained.add(tag = 414, event = EventType.reputation_decrease, amount = 2)
        t.chained.add(tag = 415, event = EventType.message, amount = 5,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Men-nefer")

        t.calendar.add(tag = 901, event = EventType.price_decrease, year = 0, month = Month.march,
            resource = Resource.luxury_goods, amount = 10, done = "luxury_price_decreased")
        t.calendar.add(tag = 10, year = 1, month = Month.january, every_year = true)
        t.calendar.add(tag = 700, event = EventType.city_status_change, year = 7, month = Month.september,
            or_later = true, amount = 12, subtype = EventSubtype.city_under_siege, city = "Kerma",
            done = "kerma_siege_done")
        t.calendar.add(tag = 3, event = EventType.request, year = 7, month = Month.september, or_later = true,
            resource = Resource.troops, amount = 7, months = 12, subtype = EventSubtype.city_asks_for_troops,
            ok = 310, refused = 312, late = 310, done = "pharaoh_troops_requested_1")
        t.calendar.add(tag = 902, event = EventType.price_increase, year = 8, month = Month.january,
            or_later = true, resource = Resource.reeds, amount = 7, done = "reeds_price_increased")
        t.calendar.add(tag = 910, event = EventType.demand_increase, year = 8, month = Month.september,
            every_year = true, resource = Resource.timber, amount = 2)
        t.calendar.add(tag = 904, event = EventType.wage_increase, year = 10, month = Month.may, or_later = true,
            amount = 4, done = "wage_increase_done")
        t.calendar.add(tag = 930, event = EventType.demand_increase, year = 19, month = Month.march,
            every_year = true, resource = Resource.luxury_goods, amount = 3)

        t.raids.add(key = "i5", id = 5, year = 2, month = Month.may, enemy = EnemyType.libian, size = 9,
            months = 12, point = 2, target = EventAttack.troops, recurring = true, fires = 1011)
        t.raids.add(key = "i25", id = 25, year = 7, month = Month.january, enemy = EnemyType.libian, size = 22,
            months = 4, point = 2, target = EventAttack.troops)
    }

    function create_groups() {
    }

    function on_due(tag : int) {
        let year = tag - 10
        if (year < 1 + pharaoh_luxury_request_count * 2) {
            return
        }
        pharaoh_luxury_request_count++
        let request = pharaoh_luxury_request_count * 10
        self.run_event(plan.chained[self.loose_row(10)], request)
        self.lead_to_troops(request + 4)
    }

    function on_raid(id, seq : int) {
        if (id == 25) {
            self.create_loose(801)
            self.lead_to_troops(710)
            city_event_fire_chain(801)
        }
    }

    function lead_to_troops(siege : int) {
        super.create_groups()
        city_request_set_completed_action(siege, 4)
    }
}
