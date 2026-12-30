module m_001_thinis

require mission_tools

// Mission 1 — Thinis, "The Dawn of Civilization". Rank 0 (Village Elder). Tutorial.
//
// - Victory also waits a few days after the last tutorial step (victory_last_action_delay).
[mission(id = 1)]
struct Thinis : MissionBase {
    gold_mined : int = 500
    victory_last_action_delay : int = 4
    nogranary_population_cap : int = 150
    gold_mined_handled : bool = false
    temples_built : bool = false
    booth_built : bool = false
    juggler_school_built : bool = false
    last_action_time : int = 0

    function config(var m : mission_config_t) {
        m.title = "Thinis"
        m.map_file = "data/maps/m_001_thinis.map"
        m.briefing_speech = "Voice/Mission/201_mission.mp3"
        m.victory_speech = "Voice/Mission/201_victory.mp3"

        m.player_rank = 0
        m.initial_funds.set(6000, 3000, 3000, 3000, 2250)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)
        m.env.gods_least_mood = 50
        m.env.hide_nilometer = true

        m.goals.housing_count = 10
        m.goals.housing_level = 5

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.architect_post,
            BuildingType.firehouse, BuildingType.police_station, BuildingType.bazaar, BuildingType.granary,
            BuildingType.water_supply, BuildingType.gold_mine, BuildingType.village_palace,
            BuildingType.hunting_lodge
        ])

        m.prey.add(tile = int2(67, 84), animal = FigureType.ostrich, count = 8, radius = 16)
        m.prey.add(tile = int2(55, 95), animal = FigureType.ostrich, count = 8, radius = 16)
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_gold_and_crime"
        t.empire_access = EmpireAccess.closed
    }

    function on_start() {
        for (advisor in 0..int(Advisor.diplomacy) + 1) {
            city_set_advisor_available(advisor, 0)
        }
        self.allow_religion(gold_mined_handled)
        self.allow_entertainment(temples_built)
        allow_advisor(Advisor.population)
    }

    function on_event_advance_day() {
        self.check_gold_mined()
        self.check_temple()
        if (!booth_built && built(BuildingType.booth)) {
            last_action_time = game_absolute_day()
            booth_built = true
        }
        if (!juggler_school_built && built(BuildingType.juggler_school)) {
            last_action_time = game_absolute_day()
            juggler_school_built = true
        }
    }

    function on_event_migration_update() {
        migration_set_population_cap("no_granary_population_cap",
            built(BuildingType.granary) ? 0 : nogranary_population_cap)
    }

    function update_victory() {
        victory_reason("gold_mined_handled", gold_mined_handled)
        victory_reason("temples_built", temples_built)
        victory_reason("booth_built", booth_built)
        victory_reason("juggler_school_built", juggler_school_built)
        victory_reason("some_days_after_last_action",
            game_absolute_day() - last_action_time > victory_last_action_delay)
    }

    function goal_tooltip() : string {
        if (!gold_mined_handled) {
            return "#mission1_goal_build_mines"
        }
        if (!temples_built) {
            return "#mission1_goal_build_temples"
        }
        if (!booth_built || !juggler_school_built) {
            return "#mission1_goal_build_entertainment"
        }
        return housing_goal_met() ? "" : "#mission1_goal_evolve_housing"
    }

    function check_gold_mined() {
        if (gold_mined_handled || finance_this_year().income.gold_delivered < gold_mined) {
            return
        }
        last_action_time = game_absolute_day()
        gold_mined_handled = true
        self.allow_religion(true)
        popup_message("message_tutorial_the_gods_of_egypt")
    }

    function check_temple() {
        if (temples_built || !built(BuildingType.temple_bast)) {
            return
        }
        self.allow_entertainment(true)
        last_action_time = game_absolute_day()
        temples_built = true
        popup_message("message_tutorial_entertainment")
    }

    function allow_religion(on : bool) {
        use_building(BuildingType.temple_bast, on)
        use_building(BuildingType.shrine_bast, on)
        use_building(BuildingType.festival_square, on)
        set_advisor(Advisor.religion, on)
    }

    function allow_entertainment(on : bool) {
        use_building(BuildingType.booth, on)
        use_building(BuildingType.juggler_school, on)
        set_advisor(Advisor.entertainment, on)
    }
}

function housing_goal_met() : bool {
    let win & = unsafe(win_criteria())
    let houses = city_count_houses_at_least(win.housing_level.target)
    return !win.housing_count.enabled || houses >= win.housing_count.goal
}
