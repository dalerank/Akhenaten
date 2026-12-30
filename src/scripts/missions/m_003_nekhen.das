module m_003_nekhen

require mission_tools

// Mission 3 — Nekhen (Hierakonpolis), "The First Pharaoh". Rank 0 (Village Elder). Tutorial.
//
// - modest_houses_reached (10 modest homesteads) only drives the goal tooltip; it is not a victory step.
// - Victory also waits a few days after the last tutorial step (victory_last_action_delay).
[mission(id = 3)]
struct Nekhen : MissionBase {
    beer_stored : int = 300
    modest_houses_needed : int = 10
    victory_last_action_delay : int = 3
    beer_stored_handled : bool = false
    tax_collector_built : bool = false
    modest_houses_reached : bool = false
    last_action_time : int = 0

    function config(var m : mission_config_t) {
        m.title = "Nekhen"
        m.map_file = "data/maps/m_003_nekhen.map"
        m.briefing_speech = "Voice/Mission/203_mission.mp3"
        m.victory_speech = "Voice/Mission/203_victory.mp3"

        m.player_rank = 0
        m.initial_funds.set(20000, 10000, 10000, 10000, 7500)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)

        m.goals.population = 1000
        m.goals.housing_count = 10
        m.goals.housing_level = 8

        m.buildings.set([
            BuildingType.roadblock, BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.village_palace, BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician,
            BuildingType.grain_farm, BuildingType.barley_farm, BuildingType.work_camp, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.bazaar,
            BuildingType.granary, BuildingType.low_bridge, BuildingType.ferry, BuildingType.clay_pit,
            BuildingType.pottery_workshop, BuildingType.storage_yard, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_bast,
            BuildingType.shrine_bast, BuildingType.festival_square, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens, BuildingType.plaza,
            BuildingType.brewery_workshop
        ])
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_developing_culture"
        t.empire_access = EmpireAccess.closed
    }

    function on_start() {
        if (beer_stored_handled) {
            self.allow_taxes()
        }
        set_advisor(Advisor.military, false)
        set_advisor(Advisor.fleet, false)
        set_advisor(Advisor.ratings, false)
        set_advisor(Advisor.trade, false)
        set_advisor(Advisor.education, false)
        set_advisor(Advisor.financial, beer_stored_handled)
        set_advisor(Advisor.chief, beer_stored_handled)
        set_advisor(Advisor.monuments, false)
    }

    function on_event_storageyard_stocks_calculated() {
        if (beer_stored_handled || yards_stored(Resource.beer) < beer_stored) {
            return
        }
        beer_stored_handled = true
        last_action_time = game_absolute_day()
        self.allow_taxes()
        allow_advisor(Advisor.financial)
        allow_advisor(Advisor.chief)
        popup_message("message_tutorial_finances")
    }

    function on_event_building_create(bid : int) {
        if (tax_collector_built || !city_building_is_tax_collector(bid)) {
            return
        }
        last_action_time = game_absolute_day()
        tax_collector_built = true
    }

    function on_event_advance_day() {
        if (!modest_houses_reached && self.enough_modest_houses()) {
            modest_houses_reached = true
        }
    }

    function update_victory() {
        victory_reason("beer_stored_handled", beer_stored_handled)
        victory_reason("tax_collector_built", tax_collector_built)
        victory_reason("some_days_after_last_action",
            game_absolute_day() - last_action_time > victory_last_action_delay)
    }

    function goal_tooltip() : string {
        if (!beer_stored_handled) {
            return "#mission3_brew_beer"
        }
        if (!tax_collector_built) {
            return "#build_tax_collector"
        }
        return self.enough_modest_houses() ? "" : "#reach_modest_houses_number"
    }

    function enough_modest_houses() : bool {
        let modest_homestead = 6
        return city_count_houses_at_least(modest_homestead) >= modest_houses_needed
    }

    function allow_taxes() {
        use_building(BuildingType.tax_collector)
        use_building(BuildingType.personal_mansion)
    }
}
