module scenario_selection_window

require scenario_info_window

let ALL_PERIODS = -1
let FREE_PLAY = -2
let FREE_PLAY_MISSIONS = 100
let PERIOD_TEXTS = 294
let INDIVIDUAL_MISSIONS_TEXT = 38
let HISTORY_TEXTS = 297

[window(kind=window, name=window_scenario_selection)]
struct ScenarioSelectionWindow : ScenarioInfoWindow {
    scores_shown : bool

    function config(var p : WindowParams) {
        self.set_history_art(p)
        p.add("debug_file_schema", Text(pos = self.slot(int2(265, 170), int2(0, 20)),
            size = int2(self.scaled_px(160), 20), font = Font.normal_black_on_dark))
        self.add_map(p, int2(270, 200), int2(180, 142), ScrollableList())
        p.add("btn_scores", LargeButton(pos = self.slot(int2(550, 542), int2(0, 30)), size = self.button_size(240, 30),
            body = int2(2), font = Font.normal_black_on_dark, onclick_event = "show_scores"))

        let plain = Font.normal_black_on_dark
        p.add("side_hdr_period", self.panel_header(165, 20, Font.normal_black_on_light))
        var title = self.panel_header(192, 36, Font.large_black_on_dark)
        title.clip_area = true
        p.add("side_mission_title", title)
        p.add("side_subtitle", self.panel_header(220, 20, Font.normal_white_on_dark))
        p.add("side_year", self.panel_header(245, 17, plain))
        p.add("side_scores_intro", self.panel_block(280, 100))
        p.add("side_scores_body", self.panel_block(280, 130))
        self.add_info(p, 272, 377)
    }

    function is_free_play() : bool {
        return w.argument == FREE_PLAY
    }

    function init() {
        if (self.is_free_play()) {
            log_marker("window_show:window_scenario_selection_free_play")
            mission().mode = ScenarioMode.selected
        }
        scores_shown = false
        w.scenario_map_list.clear_items()
        let missions <- self.listed_missions()
        for (id in missions) {
            w.scenario_map_list.add_item(mission_title(id), id)
        }
        if (empty(missions)) {
            self.show_mission()
        } else {
            w.scenario_map_list.select_index(0)
            self.choose(missions[0])
        }
    }

    function listed_missions() : array<int> {
        var missions : array<int>
        if (self.is_free_play()) {
            for (id in 0..FREE_PLAY_MISSIONS) {
                if (mission_card(id).found) {
                    missions.push(id)
                }
            }
        } elif (w.argument == ALL_PERIODS) {
            for (period in 0..game_campaign_count()) {
                add_period_missions(missions, period)
            }
        } else {
            add_period_missions(missions, w.argument)
        }
        return <- missions
    }

    function choose(id : int) {
        game_load_mission(id, 0)
        if (self.is_free_play()) {
            mission().mode = ScenarioMode.selected
        }
        self.show_mission()
    }

    function show_mission() {
        let id = mission().id
        let period = w.argument >= 0 ? w.argument : game_campaign_id_for_scenario(id)
        w.side_hdr_period.text = loc(PERIOD_TEXTS, period >= 0 ? period * 4 : INDIVIDUAL_MISSIONS_TEXT)
        w.side_mission_title.text = mission_title(id)
        w.side_subtitle.text = lang_message_subtitle_text(MISSION_TITLES + id)
        w.debug_file_schema.text = "{loc("#scenario_selection_file_schema")} {game_io_file_schema_version()}"
        self.show_map()
        self.show_page()
    }

    function show_page() {
        self.show_info(!scores_shown)
        self.show_scores()
        w.btn_scores.text = loc(MAP_TEXTS, scores_shown ? 220 : 221)
    }

    function show_scores() {
        let id = mission().id
        let beaten = game_mission_scenario_beaten(id) != 0
        w.side_scores_intro.enabled = scores_shown
        w.side_scores_intro.text = beaten ? loc(HISTORY_TEXTS, id) : loc(305, 0)
        w.side_scores_intro.font = beaten ? Font.normal_black_on_dark : Font.normal_yellow
        w.side_scores_body.enabled = scores_shown && beaten
        w.side_scores_body.text = beaten ? record_lines(id) : ""
    }

    function on_click_item(user_data : int) {
        self.choose(user_data)
    }

    function on_show_scores() {
        scores_shown = !scores_shown
        self.show_page()
    }

    function on_btn_start() {
        if (mission().id < 0) {
            return
        }
        forget_previous_mission()
        if (self.is_free_play()) {
            mission().mode = ScenarioMode.selected
        }
        game_start_loaded_file()
    }
}

function period_missions(period : int) : array<int> {
    var missions : array<int>
    add_period_missions(missions, period)
    return <- missions
}

function add_period_missions(var missions : array<int>; period : int) {
    var step = 0
    while (game_campaign_has_mission_step(period, step) != 0) {
        let id = game_campaign_mission_step_scenario_id(period, step)
        if (id >= 0) {
            missions.push(id)
        }
        step++
    }
}

function record_lines(id : int) : string {
    let difficulty = loc(153, 1 + game_player_scenario_record_difficulty(id))
    return ("{loc(RECORD_TEXTS, 6)} {months_text(game_player_scenario_record_completion_months(id))}\n"
        + "{loc(RECORD_TEXTS, 4)} {game_player_scenario_record_final_population(id)}\n"
        + "{loc(RECORD_TEXTS, 5)} {game_player_scenario_record_final_funds(id)}\n"
        + "{loc(RECORD_TEXTS, 0)} {game_player_scenario_record_rating_culture(id)}\n"
        + "{loc(RECORD_TEXTS, 1)} {game_player_scenario_record_rating_prosperity(id)}\n"
        + "{loc(RECORD_TEXTS, 3)} {game_player_scenario_record_rating_kingdom(id)}\n"
        + "{loc(RECORD_TEXTS, 7)} {difficulty}\n"
        + "{loc(RECORD_TEXTS, 8)} {game_player_scenario_record_score(id)}")
}
