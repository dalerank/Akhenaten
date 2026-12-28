module m_000_nubt

require mission_tools

// Mission 0 — Nubt (Naqada), "A Village is Born". Rank 0 (Village Elder). Tutorial.
//
// - Victory also waits a few days after the last tutorial step (victory_last_action_delay).
[mission(id = 0)]
struct Nubt : MissionBase {
    granary_open_population : int = 150
    granary_meat_stored : int = 400
    victory_last_action_delay : int = 4
    population_cap : int = 250
    tutorial_fire_handled : bool = false
    tutorial_collapsed_handled : bool = false
    tutorial_firehouse_built : bool = false
    tutorial_granary_opened : bool = false
    tutorial_gamemeat_stored : bool = false
    granary_built : bool = false
    last_action_time : int = 0

    function config(var m : mission_config_t) {
        m.title = "Nubt"
        m.map_file = "data/maps/m_000_nubt.map"
        m.briefing_speech = "Voice/Mission/200_mission.mp3"
        m.victory_speech = "Voice/Mission/200_victory.mp3"

        m.player_rank = 0
        m.initial_funds.set(5000, 2500, 2500, 2500, 1875)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)
        m.env.gods_least_mood = 50
        m.env.hide_nilometer = true

        m.goals.housing_count = 6
        m.goals.housing_level = 2

        m.buildings.set([BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road])

        m.prey.add(tile = int2(44, 58), animal = FigureType.ostrich, count = 8, radius = 16)
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_housing_and_roads"
        t.empire_access = EmpireAccess.closed
    }

    function on_start() {
        for (advisor in 0..int(Advisor.diplomacy) + 1) {
            city_set_advisor_available(advisor, 0)
        }
        self.allow_food(tutorial_granary_opened)
        use_building(BuildingType.firehouse, tutorial_fire_handled)
        use_building(BuildingType.architect_post, tutorial_collapsed_handled)
        use_building(BuildingType.water_supply, tutorial_gamemeat_stored)
        migration_set_population_cap("first_mission_population_cap", population_cap)
    }

    function on_event_advance_day() {
        if (!tutorial_firehouse_built && built(BuildingType.firehouse)) {
            last_action_time = game_absolute_day()
            tutorial_firehouse_built = true
        }
        if (!granary_built && built(BuildingType.granary)) {
            last_action_time = game_absolute_day()
            granary_built = true
        }
    }

    function on_event_fire_damage() {
        if (tutorial_fire_handled) {
            return
        }
        last_action_time = game_absolute_day()
        tutorial_fire_handled = true
        use_building(BuildingType.firehouse)
        popup_message("message_fire_in_the_village")
    }

    function on_event_collase_damage() {
        if (tutorial_collapsed_handled) {
            return
        }
        last_action_time = game_absolute_day()
        tutorial_collapsed_handled = true
        use_building(BuildingType.architect_post)
        popup_message("message_tutorial_collapsed_building")
    }

    function on_event_population_changed(value : int) {
        if (tutorial_granary_opened || value < granary_open_population) {
            return
        }
        self.allow_food(true)
        last_action_time = game_absolute_day()
        tutorial_granary_opened = true
        popup_message("message_tutorial_food_or_famine")
    }

    function on_event_granary_resource_added(bid : int) {
        if (tutorial_gamemeat_stored || granary_get_amount(bid, int(Resource.gamemeat)) < granary_meat_stored) {
            return
        }
        tutorial_gamemeat_stored = true
        last_action_time = game_absolute_day()
        use_building(BuildingType.water_supply)
        popup_message("message_tutorial_clean_water")
    }

    function on_event_migration_update() {
        migration_set_unemployments_cap("mission_0_unemployment_cap", -10, 10)
    }

    function update_victory() {
        victory_reason("gamemeat_stored", tutorial_gamemeat_stored)
        victory_reason("tutorial_granary_opened", tutorial_granary_opened)
        victory_reason("granary_built", granary_built)
        victory_reason("tutorial_firehouse_built", tutorial_firehouse_built)
        victory_reason("some_days_after_last_action",
            game_absolute_day() - last_action_time > victory_last_action_delay)
    }

    function goal_tooltip() : string {
        return tutorial_granary_opened ? "#mission0_goal_build_granary" : "#mission0_goal_create_housing"
    }

    function allow_food(on : bool) {
        use_building(BuildingType.hunting_lodge, on)
        use_building(BuildingType.granary, on)
        use_building(BuildingType.bazaar, on)
        set_advisor(Advisor.population, on)
    }
}
