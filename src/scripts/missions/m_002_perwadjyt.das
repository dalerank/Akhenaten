module m_002_perwadjyt

require mission_base

// Mission 2 — Perwadjyt (Buto), "The Precarious Nile". Rank 0 (Village Elder). Tutorial.
//
// - Victory also waits a few days after the last tutorial step (victory_last_action_delay).
// - The map has a sea invasion point, but nothing is sent.
[mission(id = 2)]
struct Perwadjyt : MissionBase {
    figs_stored : int = 800
    figs_stored_handled : bool = false
    pottery_stored : int = 200
    pottery_stored_handled : bool = false
    disease_handled : bool = false
    last_action_time : int = 0
    victory_last_action_delay : int = 3

    function config(var m : mission_config_t) {
        m.title = "Perwadjyt"
        m.map_file = "data/maps/m_002_perwadjyt.map"
        m.briefing_speech = "Voice/Mission/202_mission.mp3"
        m.victory_speech = "Voice/Mission/202_victory.mp3"

        m.player_rank = 0
        m.initial_funds.set(12000, 6000, 6000, 6000, 4500)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)
        m.env.gods_least_mood = 50

        m.goals.population = 600
        m.goals.housing_count = 10
        m.goals.housing_level = 6

        m.buildings.set([
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.village_palace, BuildingType.water_supply, BuildingType.figs_farm, BuildingType.work_camp,
            BuildingType.booth, BuildingType.juggler_school, BuildingType.bazaar, BuildingType.granary,
            BuildingType.temple_osiris, BuildingType.shrine_osiris, BuildingType.festival_square
        ])

        m.invasion_points_sea.set([(36, 22)])
        m.predators.add(tile = int2(71, 36))
        m.predators.add(tile = int2(17, 65))
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_farming_along_the_nile"
        t.empire_access = EmpireAccess.closed
    }

    function on_start() {
        for (advisor in 0..int(Advisor.diplomacy) + 1) {
            city_set_advisor_available(advisor, 0)
        }
        if (figs_stored_handled) {
            self.allow_pottery()
        }
        if (pottery_stored_handled) {
            self.allow_municipal_structures()
        }
        if (disease_handled) {
            self.allow_healthcare()
        }
        allow_advisor(Advisor.population)
        allow_advisor(Advisor.entertainment)
        allow_advisor(Advisor.religion)
    }

    function on_event_granary_stocks_calculated() {
        if (figs_stored_handled || granary_stored(Resource.figs) < figs_stored) {
            return
        }
        figs_stored_handled = true
        last_action_time = game_absolute_day()
        self.allow_pottery()
        popup_message("message_tutorial_industry")
    }

    function on_event_storageyard_stocks_calculated() {
        if (pottery_stored_handled || yards_stored(Resource.pottery) < pottery_stored) {
            return
        }
        pottery_stored_handled = true
        last_action_time = game_absolute_day()
        self.allow_municipal_structures()
        popup_message("message_tutorial_municipal_structures")
    }

    function on_event_city_disease() {
        if (disease_handled) {
            return
        }
        last_action_time = game_absolute_day()
        disease_handled = true
        use_building(BuildingType.water_supply)
        self.allow_healthcare()
        popup_message("message_basic_healthcare")
    }

    function update_victory() {
        victory_reason("figs_stored_handled", figs_stored_handled)
        victory_reason("pottery_stored_handled", pottery_stored_handled)
        victory_reason("some_days_after_last_action",
            game_absolute_day() - last_action_time > victory_last_action_delay)
    }

    function goal_tooltip() : string {
        if (!figs_stored_handled) {
            return "#mission2_store_figs"
        }
        return !pottery_stored_handled ? "#mission2_pottery_step1" : "#mission2_pottery_step2"
    }

    function allow_pottery() {
        use_building(BuildingType.clay_pit)
        use_building(BuildingType.pottery_workshop)
        use_building(BuildingType.storage_yard)
        allow_advisor(Advisor.labor)
    }

    function allow_municipal_structures() {
        use_building(BuildingType.roadblock)
        use_building(BuildingType.small_statue)
        use_building(BuildingType.medium_statue)
        use_building(BuildingType.large_statue)
        use_building(BuildingType.gardens)
        use_building(BuildingType.plaza)
        use_building(BuildingType.low_bridge)
        use_building(BuildingType.ferry)
    }

    function allow_healthcare() {
        use_building(BuildingType.apothecary)
        use_building(BuildingType.physician)
        allow_advisor(Advisor.health)
    }
}
