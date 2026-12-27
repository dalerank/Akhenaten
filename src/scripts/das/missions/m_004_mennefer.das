module m_004_mennefer

require mission_tools

// Mission 4 — Men-nefer (Memphis), "A Capital is Founded". Rank 1 (Village Noble). Tutorial.
//
// - Victory also waits a few days after the last tutorial step (victory_last_action_delay).
// - The housing count of the original goal is 0 and left out.
[mission(id = 4)]
struct Mennefer : ChainMission {
    spacious_apartment_needed : int = 1
    papyrus_stored : int = 100
    bricks_stored_needed : int = 100
    victory_last_action_delay : int = 3
    spacious_apartment_built : bool = false
    papyrus_made_handled : bool = false
    bricks_bought_handled : bool = false
    last_action_time : int = 0

    function config(var m : mission_config_t) {
        m.title = "Mennefer"
        m.map_file = "data/maps/m_004_mennefer.map"
        m.briefing_speech = "Voice/Mission/204_mission.mp3"
        m.victory_speech = "Voice/Mission/204_victory.mp3"

        m.player_rank = 1
        m.initial_funds.set(18000, 9000, 9000, 9000, 6750)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)

        m.goals.population = 1500
        m.goals.culture = 15
        m.goals.prosperity = 20
        m.goals.monuments = 9
        m.goals.kingdom = 40
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.roadblock, BuildingType.low_bridge, BuildingType.firehouse,
            BuildingType.architect_post, BuildingType.police_station, BuildingType.village_palace,
            BuildingType.tax_collector, BuildingType.courthouse, BuildingType.personal_mansion,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.temple_ptah,
            BuildingType.shrine_ptah, BuildingType.temple_bast, BuildingType.shrine_bast,
            BuildingType.festival_square, BuildingType.clay_pit, BuildingType.pottery_workshop,
            BuildingType.brewery_workshop, BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard,
            BuildingType.chickpeas_farm, BuildingType.barley_farm, BuildingType.work_camp, BuildingType.mud_wall,
            BuildingType.decorative_gatehouse, BuildingType.mud_tower
        ])

        m.entry_point = int2(34, 35)
        m.exit_point = int2(110, 99)
        m.river_entry_point = int2(70, 2)
        m.river_exit_point = int2(137, 69)
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Men-nefer", kind = EmpireCity.ours, idx = 0, pos = int2(541, 491),
            produces = [Resource.chickpeas, Resource.clay, Resource.barley, Resource.reeds],
            buys = [(Resource.lettuce, NO_LIMIT), (Resource.bricks, NO_LIMIT), (Resource.barley, NO_LIMIT),
                (Resource.beer, NO_LIMIT), (Resource.luxury_goods, NO_LIMIT)])
        m.cities.add(name = "Perwadjyt", kind = EmpireCity.egyptian_trading, idx = 3, pos = int2(489, 350),
            route = 1, cost_to_open = 300,
            sells = [(Resource.figs, 4000), (Resource.clay, 2500), (Resource.bricks, 4000),
                (Resource.pottery, 4000), (Resource.reeds, 4000)])
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian_trading, idx = 22, pos = int2(803, 1009),
            route = 4, cost_to_open = 550,
            sells = [(Resource.clay, 2500), (Resource.pottery, 1500), (Resource.beer, 2500)],
            buys = [(Resource.papyrus, 2500)])
        m.cities.add(name = "Nubt", kind = EmpireCity.egyptian, idx = 2, pos = int2(800, 933), route = 3,
            cost_to_open = 450)
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian, idx = 4, pos = int2(687, 871), route = 2,
            cost_to_open = 550)

        m.routes.add(route = 1, points = [
            (508, 382), (520, 399), (530, 416), (534, 441), (540, 466), (551, 486), (555, 506), (555, 506)
        ])
        m.routes.add(route = 2, points = [(421, 880), (418, 942), (489, 927), (480, 886), (456, 883), (430, 883)])
        m.routes.add(route = 4, points = [
            (821, 1024), (812, 996), (808, 982), (810, 973), (804, 958), (788, 946), (773, 940), (760, 926),
            (754, 922), (744, 919), (735, 910), (708, 892), (679, 864), (651, 846), (632, 828), (608, 815),
            (590, 798), (580, 781), (567, 739), (562, 722), (565, 702), (565, 683), (567, 671), (575, 646),
            (583, 618), (588, 608), (588, 598), (586, 585), (584, 565), (581, 546), (576, 525), (560, 511),
            (560, 511)
        ])

        m.add_region_labels()
        m.move_label("#eastern_africa", int2(1019, 1560))
        m.move_label("#lower_egypt", int2(429, 476))
        m.move_label("#fayuum", int2(462, 606))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_trade_on_the_water"
        t.empire_map = 1
        t.empire_access = EmpireAccess.closed

        t.chained.add(tag = 110, event = EventType.reputation_increase, amount = 5, ok = 113)
        t.chained.add(tag = 111, event = EventType.reputation_decrease, amount = 6)
        t.chained.add(tag = 112, event = EventType.reputation_decrease, amount = 6)
        t.chained.add(tag = 113, event = EventType.gift_from_pharaoh, resource = Resource.bricks, amount = 20)
        t.chained.add(tag = 201, event = EventType.demand_increase, resource = Resource.papyrus, amount = 8,
            ok = 202)
        t.chained.add(tag = 202, event = EventType.reputation_increase, amount = 5)
        t.chained.add(tag = 203, event = EventType.demand_decrease, resource = Resource.papyrus, amount = 8,
            ok = 204)
        t.chained.add(tag = 204, event = EventType.reputation_decrease, amount = 4)
        t.chained.add(tag = 301, event = EventType.reputation_increase, amount = 9)
        t.chained.add(tag = 302, event = EventType.reputation_decrease, amount = 6)
        t.chained.add(tag = 303, event = EventType.reputation_decrease, amount = 6)
        t.chained.add(tag = 401, event = EventType.reputation_increase, amount = 9)
        t.chained.add(tag = 402, event = EventType.reputation_decrease, amount = 6)
        t.chained.add(tag = 403, event = EventType.reputation_decrease, amount = 6)

        t.calendar.add(tag = 10, event = EventType.request, year = 6, month = Month.september, or_later = true,
            resource = Resource.beer, amount = 9, months = 12, ok = 110, refused = 111, late = 112,
            done = "pharaoh_requested_beer")
        t.calendar.add(tag = 20, event = EventType.request, year = 8, month = Month.november, or_later = true,
            resource = Resource.papyrus, amount = 8, months = 9, ok = 201, refused = 203, late = 203,
            done = "pharaoh_requested_papyrus")
        t.calendar.add(tag = 12, event = EventType.request, year = 10, month = Month.june, or_later = true,
            resource = Resource.barley, amount = 10, months = 18, ok = 301, refused = 302, late = 303,
            done = "pharaoh_requested_barley")
        t.calendar.add(tag = 13, event = EventType.request, year = 15, month = Month.may, or_later = true,
            resource = Resource.pottery, amount = 8, months = 12, ok = 401, refused = 402, late = 403,
            done = "pharaoh_requested_pottery")
    }

    function on_start() {
        set_advisor(Advisor.military, false)
        set_advisor(Advisor.fleet, false)
        set_advisor(Advisor.trade, papyrus_made_handled)
        set_advisor(Advisor.education, spacious_apartment_built)
        set_advisor(Advisor.monuments, bricks_bought_handled)
        if (papyrus_made_handled) {
            self.allow_trade()
        }
        if (spacious_apartment_built) {
            self.allow_papyrus()
        }
        if (bricks_bought_handled) {
            self.allow_mastaba()
        }
    }

    function on_event_advance_day() {
        if (spacious_apartment_built
                || city_count_total_buildings(int(BuildingType.house_spacious_apartment)) < spacious_apartment_needed) {
            return
        }
        spacious_apartment_built = true
        last_action_time = game_absolute_day()
        allow_advisor(Advisor.education)
        self.allow_papyrus()
        popup_message("message_tutorial_education")
    }

    function on_event_storageyard_stocks_calculated() {
        self.check_papyrus()
        self.check_bricks()
    }

    function update_victory() {
        victory_reason("spacious_apartment_built", spacious_apartment_built)
        victory_reason("papyrus_made", papyrus_made_handled)
        victory_reason("bricks_bought", bricks_bought_handled)
        victory_reason("some_days_after_last_action",
            game_absolute_day() - last_action_time > victory_last_action_delay)
    }

    function goal_tooltip() : string {
        if (!spacious_apartment_built) {
            return "#mission4_goal_spacious_apartment"
        }
        if (!papyrus_made_handled) {
            if (!built(BuildingType.reed_gatherer)) {
                return "#mission4_goal_reed_gatherer"
            }
            if (!built(BuildingType.papyrus_workshop)) {
                return "#mission4_goal_papyrus_maker"
            }
            return built(BuildingType.scribal_school) ? "#mission4_goal_store_papyrus" : "#mission4_goal_scribal_school"
        }
        if (!bricks_bought_handled) {
            return "#mission4_goal_import_bricks"
        }
        if (!built(BuildingType.bricklayers_guild) || !built(BuildingType.small_mastaba)) {
            return "#mission4_goal_build_mastaba"
        }
        return "#mission4_goal_export_papyrus"
    }

    function check_papyrus() {
        if (papyrus_made_handled || yards_stored(Resource.papyrus) < papyrus_stored) {
            return
        }
        papyrus_made_handled = true
        last_action_time = game_absolute_day()
        allow_advisor(Advisor.trade)
        self.allow_trade()
        popup_message("message_tutorial_trade_with_other_cities")
    }

    function check_bricks() {
        if (bricks_bought_handled || yards_stored(Resource.bricks) < bricks_stored_needed) {
            return
        }
        bricks_bought_handled = true
        last_action_time = game_absolute_day()
        self.allow_mastaba()
        allow_advisor(Advisor.monuments)
        popup_message("message_tutorial_monuments")
    }

    function allow_trade() {
        use_building(BuildingType.dock)
        city_set_empire_available(1)
    }

    function allow_papyrus() {
        use_building(BuildingType.reed_gatherer)
        use_building(BuildingType.papyrus_workshop)
        use_building(BuildingType.scribal_school)
    }

    function allow_mastaba() {
        use_building(BuildingType.bricklayers_guild)
        use_building(BuildingType.small_mastaba)
    }
}
