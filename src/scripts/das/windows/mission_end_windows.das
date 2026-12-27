module mission_end_windows

require window_base
require strings
require game/city/mission_flow
require game/city/monument_rating
require game/city/victory

let END_ART = 18
let WON_WIDTH = 38
let WON_HEIGHT = 28
let LOST_WIDTH = 34
let LOST_HEIGHT = 16
let CUSTOM_VICTORY_TEXT = 53
let SCORE_TEXTS = 148
let LOST_TEXTS = 62
let VICTORY_VIDEO = "gameopt_victory_video"
let RECORD_TEXTS = fixed_array(0, 10, 11, 12, 13, 14, 16)
let DIFFICULTY_NAMES = fixed_array("very_easy", "easy", "normal", "hard", "very_hard")

[window(kind=window)]
struct WindowMissionWon : WindowBase {
    record_result : int

    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(WON_WIDTH)) / 2, sh(-px(WON_HEIGHT)) / 2)

            Background splash {
                pack = Pack.unloaded
                id = END_ART
            }

            OuterPanel background { size = (WON_WIDTH, WON_HEIGHT) }

            TextCenter title {
                pos = (0, 16)
                size = (px(WON_WIDTH), 20)
                text = loc(LOST_TEXTS, 0)
                font = Font.large_black_on_light
            }

            InnerPanel description_panel {
                pos = (32, 48)
                size = (34, 7)
            }

            Text victory_text {
                pos = (48, 56)
                size = (px(32), px(6))
                multiline = true
                wrap = px(32)
                font = Font.normal_white_on_dark
            }

            for (name, i in fixed_array("culture", "prosperity", "kingdom", "funds", "population"), count()) {
                ui.add("{name}_line", self.line(int2(48, 180 + 20 * i)))
            }

            var header = self.line(int2(320, 180))
            header.text = loc(SCORE_TEXTS, 6)
            ui.add("monuments_header", header)
            ui.add("monuments_list", self.text_block(int2(320, 200), 16))
            self.add_centered(ui, "months_line", 284)
            self.add_centered(ui, "difficulty_line", 304)
            self.add_centered(ui, "score_line", 324)
            var compare = self.text_block(int2(32, 352), 34)
            compare.align = "center"
            ui.add("compare_line", compare)

            TextCenter continue_hint {
                margin = Margin(left = 0, bottom = -40)
                size = (px(WON_WIDTH), 20)
                text = loc(13, 1)
                font = Font.normal_black_on_light
            }
        }
    }

    function line(pos : int2) : Text {
        return Text(pos = pos, font = Font.normal_black_on_light)
    }

    function text_block(pos : int2; blocks : int) : Text {
        return Text(pos = pos, size = int2(px(blocks), -1), multiline = true, wrap = px(blocks),
            font = Font.normal_black_on_light)
    }

    function add_centered(var ui : WindowParams; name : string; y : int) {
        ui {
            TextCenter "{name}" {
                pos = (0, y)
                size = (px(WON_WIDTH), 20)
                font = Font.normal_black_on_light
            }
        }
    }

    function init() {
        log_marker("window_show:window_mission_won")
        let campaign = mission().mode == ScenarioMode.normal
        w.splash.image = image_id(Pack.unloaded, END_ART, campaign ? 0 : 2)

        music_stop()
        speech_stop()
        let speech = campaign ? mission_card(mission().id).victory_speech : ""
        if (!empty(speech)) {
            play_speech(speech)
        }
        w.victory_text.text = loc(147, campaign ? mission().id : CUSTOM_VICTORY_TEXT)

        w.culture_line.text = "{loc("#mission_won_culture_rating")} {city().culture_rating}"
        w.prosperity_line.text = "{loc("#mission_won_prosperity_rating")} {city().prosperity_rating}"
        w.kingdom_line.text = "{loc("#mission_won_kingdom_rating")} {city().kingdom_rating}"
        w.funds_line.text = "{loc(SCORE_TEXTS, 5)} {city_finance_treasury()}"
        w.population_line.text = "{loc("#mission_won_population")} {population().current}"
        w.monuments_list.text = finished_monument_names()

        let months = months_to_victory()
        let difficulty = loc("#difficulty_{DIFFICULTY_NAMES[game_difficulty()]}")
        w.months_line.text = "{loc(SCORE_TEXTS, 7)} {months} {loc(SCORE_TEXTS, 15)}"
        w.difficulty_line.text = "{loc(SCORE_TEXTS, 8)} {difficulty}"
        w.score_line.text = "{loc(SCORE_TEXTS, 9)} {victory_score()}"
        w.compare_line.text = self.record_text()
    }

    function record_text() : string {
        if (record_result <= 0 || record_result >= length(RECORD_TEXTS)) {
            return ""
        }
        return replace(loc(SCORE_TEXTS, RECORD_TEXTS[record_result]), "[player_name]", highscores_previous_name())
    }

    function on_go_back() {
        music_stop()
        speech_stop()
        advance_to_next_mission()
    }

    function on_event_mission_end(won : bool) {
        if (!won) {
            window_show_by_id("window_mission_lost")
        } elif (campaign_ends_with(mission().id)) {
            w.play_victory_video("smk/win_game.smk", "video_done")
        } else {
            set_game_feature(VICTORY_VIDEO, !game_feature(VICTORY_VIDEO))
            w.play_victory_video(game_feature(VICTORY_VIDEO) ? "smk/victory_balcony.smk" : "smk/victory_senate.smk",
                "video_done")
        }
    }

    function on_video_done() {
        record_result = (mission().mode != ScenarioMode.normal ? 0 : highscores_record_mission(mission().id,
            months_to_victory(), victory_score(), finished_monuments_count()))
        window_show_by_id("window_mission_won")
    }
}

function months_to_victory() : int {
    return abs(city().year - city().start_year) * 12 + city().month
}

function victory_score() : int {
    return city_score(months_to_victory(), finished_monuments_weight())
}

function finished_monument_names() : string {
    var names = ""
    for (i in 0..city_monuments_list_refresh()) {
        let id = city_monuments_list_id_at(i)
        if (id == 0 || get_building(id).monument_stage != FINISHED_STAGE) {
            continue
        }
        let menu_name = building_static_text(int(monument_type(id)), "build_menu_text")
        let name = empty(menu_name) ? string(building_display_name(id)) : string(menu_name)
        if (!empty(name)) {
            names = empty(names) ? name : "{names}\n{name}"
        }
    }
    return names
}

[window(kind=window)]
struct WindowMissionLost : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(LOST_WIDTH)) / 2, sh(-px(LOST_HEIGHT)) / 2)

            Image splash {
                pos = int2(px(LOST_WIDTH) - 1024, px(LOST_HEIGHT) - 768) / 2
                pack = Pack.unloaded
                id = END_ART
            }

            OuterPanel background { size = (LOST_WIDTH, LOST_HEIGHT) }

            TextCenter title {
                pos = (0, 32)
                size = (px(32), 20)
                font = Font.large_black_on_light
            }

            Text warning_text {
                pos = (32, 72)
                wrap = px(32)
                font = Font.normal_black_on_light
                multiline = true
            }

            Button lower_difficulty {
                pos = (32, 215)
                size = (px(9), 20)
                text = loc(LOST_TEXTS, 40)
            }

            Button new_game {
                pos = (64, 215)
                size = (px(26), 20)
                text = loc(LOST_TEXTS, 6)
            }

            Button replay_mission {
                pos = (352, 215)
                size = (px(9), 20)
                text = loc(LOST_TEXTS, 37)
            }
        }
    }

    function init() {
        w.splash.image = image_id(Pack.unloaded, END_ART, 0)
        music_stop()
        speech_stop()
        play_speech("Wavs/FANFARE2.WAV")

        let choice = defeat_choice()
        let lower = choice == DefeatChoice.lower_difficulty
        w.title.text = loc(LOST_TEXTS, lower ? 38 : 1)
        w.warning_text.text = loc(LOST_TEXTS, lower ? 39 : 16)
        w.lower_difficulty.enabled = lower
        w.new_game.pos = int2(lower ? 208 : 64, 215)
        w.new_game.size = int2(px(choice == DefeatChoice.new_game ? 26 : 9), 20)
        w.replay_mission.enabled = choice != DefeatChoice.new_game
        w.replay_mission.pos = int2(lower ? 384 : 352, 215)
        log_marker("mission_lost_options:{int(choice)}")
    }

    function on_lower_difficulty() {
        lower_difficulty()
        log_marker("mission_lost_lower_difficulty:{game_difficulty()}")
        ui_window_city_show()
    }

    function on_new_game() {
        leave_finished_city()
        top_menu_clear()
        emit(event_show_main_menu(play_intro = true))
    }

    function on_replay_mission() {
        replay_mission()
    }
}
