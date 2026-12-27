module mission_briefing_window

require window_base
require game/city/mission_flow

let WIDTH = 38
let HEIGHT = 27
let GOALS = 6
let BRIEFING_TEXTS = 200
let GOAL_TEXTS = 62
let HOUSE_TEXTS = 29
let LATE_CAMPAIGN_MISSION = 20
let IRONWILL = "gameopt_ironwill"
let DIFFICULTY_NAMES = fixed_array("very_easy", "easy", "normal", "hard", "very_hard")

[window(kind=window)]
struct MissionBriefingWindow : WindowBase {
    goals_shown : int

    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(WIDTH)) / 2, sh(-px(HEIGHT)) / 2)

            Background splash {
                pack = Pack.unloaded
                id = 18
                offset = 1
            }

            OuterPanel background {
                pos = (16, 32)
                size = (WIDTH, HEIGHT)
            }

            Text title {
                pos = (32, 48)
                font = Font.large_black_on_light
            }

            Text subtitle {
                pos = (32, 78)
                font = Font.normal_black_on_light
            }

            InnerPanel objectives_panel {
                pos = (32, 96)
                size = (36, 6)

                Label objectives_label {
                    pos = (16, 8)
                    text = loc(GOAL_TEXTS, 10)
                }

                for (i in 0..GOALS) {
                    Label "goal_{i}" {
                        pos = (16 + 256 * (i % 2), 26 + 22 * (i / 2))
                        body = (15, 1)
                        font = Font.normal_yellow
                        enabled = false
                    }
                }

                Label goal_immediate {
                    pos = (16, 72)
                    body = (31, 1)
                    font = Font.normal_yellow
                    enabled = false
                }
            }

            InnerPanel description_panel {
                pos = (32, 200)
                size = (33, 14)

                Text description_text {
                    pos = (8, 0)
                    size = (px(34), px(14))
                    wrap = px(34)
                    text_margin = TextMargin(right = 30, top = 3)
                    font = Font.normal_white_on_dark
                    rich = true
                    clip_area = true
                }
            }

            ImageButton back {
                pos = (26, 428)
                size = (31, 20)
                pack = Pack.general
                id = 90
                offset = 8
                enabled = false
                onclick_event = "go_back"
            }

            ImageButton dec_difficulty {
                pos = (65, 428)
                size = (17, 17)
                pack = Pack.general
                id = 212
                offset = 3
                onclick_event = "easier"
            }

            ImageButton inc_difficulty {
                pos = (83, 428)
                size = (17, 17)
                pack = Pack.general
                id = 212
                onclick_event = "harder"
            }

            Label difficulty_label {
                pos = (105, 433)
                size = (80, 14)
                font = Font.normal_black_on_light
            }

            Checkbox ironwill_check {
                pos = (200, 428)
                checkedfn = "ironwill"
                onclick_event = "toggle_ironwill"
            }

            Label ironwill_label {
                pos = (226, 433)
                size = (100, 14)
                font = Font.normal_black_on_light
                text = "#ironwill_briefing_label"
            }

            Label tocity_label {
                margin = Margin(right = -140, bottom = 0)
                text = loc(GOAL_TEXTS, 7)
                font = Font.normal_black_on_light
            }

            NextButton start_mission { margin = Margin(right = -40, bottom = -3) }
        }
    }

    function init() {
        let review = self.is_review()
        let card & = unsafe(mission_card(mission().id))
        let text_id = BRIEFING_TEXTS + mission().id
        let late = mission().mode != ScenarioMode.custom_map && mission().id >= LATE_CAMPAIGN_MISSION
        w.splash.image = image_id(Pack.unloaded, 18, late ? 2 : 1)

        music_stop()
        speech_stop()
        if (!empty(card.briefing_speech)) {
            play_speech(card.briefing_speech)
        }

        if (!review) {
            game_set_mission_options_locked(false)
            discord_rpc_set_activity(lang_message_title_text(text_id), "")
        }
        w.dec_difficulty.enabled = !review
        w.inc_difficulty.enabled = !review
        w.ironwill_check.readonly = review
        w.ironwill_check.darkened = review ? 1 : 0

        w.title.text = lang_message_title_text(text_id)
        w.subtitle.text = lang_message_subtitle_text(text_id)
        w.description_text.text = lang_message_content_text(text_id)
        w.back.enabled = self.came_from_fork()
        self.show_goals()
    }

    function show_goals() {
        goals_shown = 0
        for (i in 0..GOALS) {
            w.element("goal_{i}").enabled = false
        }
        self.show_goal(loc(GOAL_TEXTS, 11), mission_goal("population"))
        if (mission_goal("housing_level") > 0) {
            self.show_goal(loc(HOUSE_TEXTS, 20 + mission_goal("housing_level")), mission_goal("housing_count"))
        }
        self.show_goal(loc(GOAL_TEXTS, 12), mission_goal("culture"))
        self.show_goal(loc(GOAL_TEXTS, 13), mission_goal("prosperity"))
        self.show_goal(loc(GOAL_TEXTS, 14), mission_goal("monuments"))
        self.show_goal(loc(GOAL_TEXTS, 15), mission_goal("kingdom"))

        let hint = mission_goal_hint(mission().id)
        w.goal_immediate.enabled = !empty(hint)
        w.goal_immediate.text = hint
    }

    function show_goal(name : string; value : int) {
        if (value <= 0 || goals_shown >= GOALS) {
            return
        }
        var line & = unsafe(w.element("goal_{goals_shown}"))
        line.enabled = true
        line.text = "{name}: {value}"
        goals_shown++
    }

    function draw_background() {
        w.difficulty_label.text = "#difficulty_{DIFFICULTY_NAMES[game_difficulty()]}"
    }

    function is_review() : bool {
        return w.argument != 0
    }

    function came_from_fork() : bool {
        return (!self.is_review() && mission().mode == ScenarioMode.normal
            && is_branch_of(mission_fork_host(), mission().id))
    }

    function ironwill() : bool {
        return game_feature(IRONWILL)
    }

    function on_toggle_ironwill() {
        if (!game_mission_options_locked()) {
            set_game_feature(IRONWILL, !game_feature(IRONWILL))
        }
    }

    function on_easier() {
        if (!game_mission_options_locked()) {
            game_decrease_difficulty()
        }
    }

    function on_harder() {
        if (!game_mission_options_locked()) {
            game_increase_difficulty()
        }
    }

    function on_start_mission() {
        game_set_mission_options_locked(true)
        speech_stop()
        music_update()
        ui_window_city_show()
    }

    function on_go_back() {
        if (self.came_from_fork()) {
            speech_stop()
            open_mission_fork(mission_fork_host())
        }
    }

    function on_event_mission_briefing_show_after_load(scenario_id : int) {
        open_window("mission_briefing_window", 0)
    }
}
