log_info("akhenaten: scenario selection window")

// Explore History art (PACK_UNLOADED 33) is a 1024x768 picture that graphics_draw_background scales to
// cover the screen. Layouts below are written in that picture's pixels and mapped onto the scaled art,
// so controls stay on the frames and panels at any resolution. Chrome that cannot grow (button art,
// single text lines, icons) keeps its size and is centred in its scaled slot.
function history_scale() { return Math.max(sw(0) / 1024, sh(0) / 768) }
function history_window_pos() {
    var k = history_scale()
    return [Math.floor((sw(0) - Math.floor(1024 * k)) / 2), Math.floor((sh(0) - Math.floor(768 * k)) / 2)]
}
function history_pos(x, y) { var k = history_scale(); return [Math.round(x * k), Math.round(y * k)] }
function history_size(w, h) { var k = history_scale(); return [Math.round(w * k), Math.round(h * k)] }
function history_px(v) { return Math.round(v * history_scale()) }
// large_button art is drawn in 16px blocks; a wider box leaves its border hanging past the body.
function history_button_w(w) { return Math.floor(history_px(w) / 16) * 16 }
// A label kept at its original distance dx from a fixed-size icon, so the pair does not drift apart.
function history_label_pos(icon_x, icon_y, icon_w, icon_h, dx, label_y) {
    return [history_slot_pos(icon_x, icon_y, icon_w, icon_h)[0] + dx, history_slot_pos(0, label_y, 0, 16)[1]]
}
// fixed_w / fixed_h: the element's unscaled size along that axis, or 0 when it scales with the art.
function history_slot_pos(x, y, fixed_w, fixed_h) {
    var k = history_scale()
    return [Math.round(x * k + (fixed_w * k - fixed_w) / 2), Math.round(y * k + (fixed_h * k - fixed_h) / 2)]
}

function scenario_selection_leave_free_play() {
    window_scenario_selection.free_play = false
}

function scenario_selection_open_free_play() {
    window_scenario_selection.free_play = true
    window_scenario_selection.individual_missions = true
    window_scenario_selection.campaign_sub_dialog = -1
    scenario.scmode = e_scenario_selected
    window_show_by_id("window_scenario_selection")
}

function scenario_selection_open_history() {
    window_scenario_selection_campaign.period_hover = -1
    window_scenario_selection_campaign.period_selected = 0
    window_scenario_selection_campaign.active_tab = 0
    window_scenario_selection.individual_missions = false
    window_scenario_selection.free_play = false
    window_show_by_id("window_scenario_selection_campaign")
}

function scenario_selection_open_custom() {
    window_scenario_selection.free_play = false
    scenario.scmode = e_scenario_custom_map
    window_show_by_id("window_scenario_selection_custom")
}

function scenario_selection_add_campaign_missions(list, campaign_id, MAX_MANUAL_ENTRIES) {
    var first_sid = -1
    for (var i = 0; i < MAX_MANUAL_ENTRIES; i++) {
        if (!__game_campaign_has_mission_step(campaign_id, i)) {
            break
        }
        var sid = __game_campaign_mission_step_scenario_id(campaign_id, i)
        if (sid < 0) {
            continue
        }
        if (first_sid < 0) {
            first_sid = sid
        }
        list.add_item(mission_selection_title(sid), sid)
    }
    return first_sid
}

// Free play: every remake mission*.js config (Pharaoh + Cleopatra). Custom Maps/
// sandbox ids stay under Custom Missions.
function scenario_selection_add_free_play_missions(list) {
    var first_sid = -1
    var skip = {}
    for (var i = 0; i < custom_missions.length; i++) {
        skip[custom_missions[i].mission_id] = true
    }
    for (var sid = 0; sid < 100; sid++) {
        if (skip[sid] || get_mission_config(sid) === undefined) {
            continue
        }
        if (first_sid < 0) {
            first_sid = sid
        }
        list.add_item(mission_selection_title(sid), sid)
    }
    return first_sid
}

function scenario_selection_apply_free_play_mode() {
    if (window_scenario_selection.free_play) {
        scenario.scmode = e_scenario_selected
    }
}

[es=(window_scenario_selection, init)]
function window_scenario_selection_on_init(ev) {
    var list = ev.scenario_map_list
    var MAX_MANUAL_ENTRIES = 300

    if (window_scenario_selection.free_play) {
        __log_marker("window_show:window_scenario_selection_free_play")
    }

    list.set_use_file_finder(false)
    list.clear()

    var individual = !!window_scenario_selection.individual_missions
    var free_play = !!window_scenario_selection.free_play
    var sub = window_scenario_selection.campaign_sub_dialog
    var first_sid = -1
    if (free_play) {
        window_scenario_selection.campaign_first_mission = -1
        first_sid = scenario_selection_add_free_play_missions(list)
    } else if (individual) {
        window_scenario_selection.campaign_first_mission = -1
        var periods = __game_campaign_count() | 0
        for (var c = 0; c < periods; c++) {
            var sid = scenario_selection_add_campaign_missions(list, c, MAX_MANUAL_ENTRIES)
            if (first_sid < 0 && sid >= 0) {
                first_sid = sid
            }
        }
    } else {
        window_scenario_selection.campaign_first_mission = __game_get_first_mission_in_campaign(sub)
        if (sub !== -1) {
            first_sid = scenario_selection_add_campaign_missions(list, sub, MAX_MANUAL_ENTRIES)
            if (first_sid < 0) {
                first_sid = window_scenario_selection.campaign_first_mission
            }
        }
    }
    window_scenario_selection.scores_or_goals = 0
    window_scenario_selection.selected_mission_index = -1
    if (list.items_count > 0 && first_sid >= 0) {
        list.select_index(0)
        __game_load_mission(first_sid, 0)
        scenario_selection_apply_free_play_mode()
        window_scenario_selection.selected_mission_index = first_sid
    }

    emit window_scenario_selection.mission_changed { id: scenario.campaign_scenario_id }
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_on_mission_changed(ev) {
    ui.invalidate_minimap_preview(ev.scenario_minimap.size)

    var sub = Math.max(0, window_scenario_selection.campaign_sub_dialog)
    if (window_scenario_selection.individual_missions) {
        var cid = __game_campaign_id_for_scenario(scenario.campaign_scenario_id)
        ev.side_hdr_period.text = (cid >= 0) ? __loc(294, cid * 4) : __loc(294, 38)
    } else {
        ev.side_hdr_period.text = __loc(294, sub * 4)
    }
    ev.side_mission_title.text = mission_selection_title(scenario.campaign_scenario_id)
    ev.side_subtitle.text = __lang_message_subtitle_text(200 + scenario.campaign_scenario_id)
    ev.side_year.text = scenario_selection_format_start_year(scenario.start_year)
}

[es=(window_scenario_selection, draw_minimap)]
function window_scenario_selection_draw_minimap(ev) {
    var elm = ev[ev.active_id]
    if (!elm) {
        return
    }
    ui.draw_minimap_preview(elm.screen_pos, elm.size, elm.size)
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_on_update_scores(ev) {
    var sid = scenario.campaign_scenario_id
    if (__game_mission_scenario_beaten(sid)) {
        ev.side_scores_intro.text = __loc(297, sid)
        ev.side_scores_intro.font = FONT_NORMAL_BLACK_ON_DARK

        var lines = []
        lines.push(__loc(298, 6) + " " + scenario_selection_score_months_suffix(__game_player_scenario_record_completion_months(sid)))
        lines.push(__loc(298, 4) + " " + String(__game_player_scenario_record_final_population(sid)))
        lines.push(__loc(298, 5) + " " + String(__game_player_scenario_record_final_funds(sid)))
        lines.push(__loc(298, 0) + " " + String(__game_player_scenario_record_rating_culture(sid)))
        lines.push(__loc(298, 1) + " " + String(__game_player_scenario_record_rating_prosperity(sid)))
        lines.push(__loc(298, 3) + " " + String(__game_player_scenario_record_rating_kingdom(sid)))
        var diff = __game_player_scenario_record_difficulty(sid)
        lines.push(__loc(298, 7) + " " + __loc(153, 1 + diff))
        lines.push(__loc(298, 8) + " " + String(__game_player_scenario_record_score(sid)))

        ev.side_scores_body.text = lines.join("\n")
        ev.side_scores_body.font = FONT_NORMAL_BLACK_ON_DARK
    } else {
        ev.side_scores_intro.text = __loc(305, 0)
        ev.side_scores_intro.font = FONT_NORMAL_YELLOW
        ev.side_scores_body.text = ""
    }
}

function scenario_info_time_suffix(months) {
    if (months >= 24) {
        return String((months / 12) | 0) + __loc(298, 9)
    }
    return String(months) + __loc(148, 15)
}

function scenario_info_goal_line(value, group, id) {
    return __loc(group, id) + " " + String(value)
}

function scenario_info_housing_goal_line(value, group, id) {
    return String(value) + " " + __loc(group, id)
}

// Pharaoh map-selection (0x0041E5C0) draws culture / prosperity / kingdom /
// population / housing only — never monuments rating (label 0x83). Mission
// briefing still lists monuments_goal separately.
function scenario_info_collect_goal_lines() {
    var goal_lines = []
    if (scenario.is_open_play) {
        goal_lines.push(__loc(145, 0))
        return goal_lines
    }
    if (scenario.culture_goal > 0)
        goal_lines.push(scenario_info_goal_line(scenario.culture_goal, 44, 129))
    if (scenario.prosperity_goal > 0)
        goal_lines.push(scenario_info_goal_line(scenario.prosperity_goal, 44, 130))
    if (scenario.kingdom_goal > 0)
        goal_lines.push(scenario_info_goal_line(scenario.kingdom_goal, 44, 132))
    if (scenario.population_goal > 0)
        goal_lines.push(scenario_info_goal_line(scenario.population_goal, 44, 133))
    if (scenario.housing_count_goal > 0)
        goal_lines.push(scenario_info_housing_goal_line(scenario.housing_count_goal, 29, scenario.housing_level_goal))
    return goal_lines
}

function scenario_selection_format_start_year(y) {
    if (y >= 0) {
        if (game.locale_year_before_ad) {
            return String(y) + " " + __loc(20, 1)
        }
        return __loc(20, 1) + " " + String(y)
    }
    return String(-y) + " " + __loc(20, 0)
}

function scenario_selection_score_months_suffix(m) {
    if (m >= 24) {
        return String((m / 12) | 0) + __loc(298, 9)
    }
    return String(m) + __loc(148, 15)
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_update_goals_or_scores(ev) {
    var on = window_scenario_selection.scores_or_goals != 1
    ev.btn_scores.text = window_scenario_selection.scores_or_goals ? __loc(44, 220) : __loc(44, 221)

    ev.info_hdr_mission.enabled = on
    ev.info_line_climate.enabled = on
    ev.info_line_mapsize.enabled = on
    ev.info_line_invasion.enabled = on
    ev.info_line_start_region.enabled = on
    ev.info_hdr_goals.enabled = on
    ev.info_goals_body.enabled = on
    ev.info_time_limit.enabled = on
    ev.info_hdr_monuments.enabled = on
    ev.info_monuments_body.enabled = on

    ev.side_scores_intro.enabled = !on
    ev.side_scores_body.enabled = !on
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_update_time_limit(ev) {
    var time_kind = { kind: 0, months: 0 }
    if (__win_criteria.survival_time.enabled) {
        time_kind = { kind: 1, months: __win_criteria.survival_time.years * 12 }
    } else if (__win_criteria.time_limit.enabled) {
        time_kind = { kind: 2, months: __win_criteria.time_limit.years * 12 }
    }

    ev.info_time_limit.text = ""
    ev.info_time_limit.enabled = false

    if (!scenario.is_open_play && time_kind.kind == 1) {
        ev.info_time_limit.text = __loc(44, 55) + ":" + scenario_info_time_suffix(time_kind.months)
        ev.info_time_limit.enabled = true
    } else if (!scenario.is_open_play && time_kind.kind == 2) {
        ev.info_time_limit.text = __loc(44, 54) + ":" + scenario_info_time_suffix(time_kind.months)
        ev.info_time_limit.enabled = true
    }
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_update_climate(ev) {
    ev.info_line_climate.text = __loc(44, 77 + scenario.climate)
    ev.info_line_mapsize.text = __loc(44, 121 + ((Math.min(4, Math.max(0, scenario.map.width - 50) / 30)) | 0))
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_update_file_schema(ev) {
    ev.debug_file_schema.text = __loc("#scenario_selection_file_schema") + " " + String(__game_io_file_schema_version())
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_update_monuments(ev) {
    var mon = []
    if (__scenario_monuments.first > 0)
        mon.push(__loc(198, __scenario_monuments.first))

    if (__scenario_monuments.second > 0)
        mon.push(__loc(198, __scenario_monuments.second))

    if (__scenario_monuments.third > 0)
        mon.push(__loc(198, __scenario_monuments.third))

    if (mon.length == 0)
        mon.push(__loc(198, 0))
    ev.info_monuments_body.text = mon.join("\n")
}

[es=(window_scenario_selection, mission_changed)]
function window_scenario_selection_update_goals(ev) {
    var invasion_id = 112 + ((__game_scenario_invasion_count() / 2) | 0)
    ev.info_line_invasion.text = __loc(44, invasion_id)
    var difficulty_keys = ["very_easy", "easy", "normal", "hard", "very_hard"]
    ev.info_line_start_region.text = __loc(44, 216) + " " + __loc("#difficulty_" + difficulty_keys[game.difficulty])

    // Open play maps have no goals: the original screen drops the
    // "Win conditions" header and the monuments block and draws only the
    // open-play sentence in their place. Only touch visibility while the
    // goals view is showing, the campaign window's scores toggle owns it
    // otherwise.
    var open_play = !!scenario.is_open_play
    var hdr = ev.info_hdr_goals.pos
    if (ev.info_hdr_mission.enabled) {
        ev.info_hdr_goals.enabled = !open_play
        ev.info_hdr_monuments.enabled = !open_play
        ev.info_monuments_body.enabled = !open_play
    }
    ev.info_goals_body.pos = { x: hdr.x, y: hdr.y + (open_play ? 8 : 27) }

    var goal_lines = scenario_info_collect_goal_lines()
    ev.info_goals_body.text = goal_lines.join("\n")

    var LINE_STEP = 19
    var anchor = ev.info_goals_body.pos
    var y = anchor.y + goal_lines.length * LINE_STEP + 6

    var time_shown = !scenario.is_open_play &&
        (__win_criteria.survival_time.enabled || __win_criteria.time_limit.enabled)
    if (time_shown) {
        ev.info_time_limit.pos = { x: anchor.x, y: y }
        y += LINE_STEP
    }

    ev.info_hdr_monuments.pos = { x: anchor.x, y: y }
    ev.info_monuments_body.pos = { x: anchor.x, y: y + 22 }
}

[es=(window_scenario_selection, show_scores)]
function scenario_selection_btn_scores(ev) {
    window_scenario_selection.scores_or_goals = !window_scenario_selection.scores_or_goals
    window_scenario_selection_update_goals_or_scores(ev)
}

function window_scenario_selection_btn_start() {
    if (scenario.campaign_scenario_id < 0) {
        return
    }
    // Menu pick is never a victory advance — drop dynasty / troop carry leftovers.
    city.kingdome.campaign_carry_personal_savings = 0
    city.kingdome.personal_savings = 0
    __campaign_carry_clear()
    scenario_selection_apply_free_play_mode()
    __game_start_loaded_file()
}

[es=(window_scenario_selection, btn_start)]
function window_scenario_selection_on_btn_start(window) {
    window_scenario_selection_btn_start()
}

[es=(window_scenario_selection, click_item)]
function window_scenario_selection_on_map_list_click(entry) {
    // user_data carries the real scenario id of the clicked step (set in
    // on_init). Load it directly: campaign scenario ids are not necessarily
    // contiguous from the first mission once choice-tree branches exist, so the
    // old "campaign_first_mission + display_index" math could load a different
    // mission than the one the player selected.
    __game_load_mission(entry.user_data | 0, 0)
    scenario_selection_apply_free_play_mode()

    emit window_scenario_selection.mission_changed { id: scenario.campaign_scenario_id }
}


[es=window]
window_scenario_selection {
    allow_rmb_goback : true
    scores_or_goals : 1
    campaign_first_mission : -1
    campaign_sub_dialog : -1
    individual_missions : false
    free_play : false
    pos : history_window_pos()

    ui {
        background             : dummy({ size: history_size(64, 48) })
        img_background         : background({ pack:PACK_UNLOADED, id:33, offset:0 })

        debug_file_schema      : text({ pos: history_slot_pos(265, 170, 0, 20), size: [history_px(160), 20], text:"", font:FONT_NORMAL_BLACK_ON_DARK })
        scenario_minimap       : dummy({ pos: history_pos(270, 200), size: history_size(180, 142), ondraw_event: "draw_minimap" })

        scenario_map_list      : scrollable_list({
            pos: history_pos(210, 360)
            size: history_size(16, 15)
            dir:"Maps/"
            file_ext:"map"
            use_file_finder:true
            view_items: Math.floor(14 * history_scale())
            scrollbar_margin_x:10
            draw_scrollbar_always:false
            onclick_event: "click_item"
        })

        btn_scores             : large_button({ pos: history_slot_pos(550, 542, 0, 30), size: [history_button_w(240), 30], text[44, 221], body:2, font:FONT_NORMAL_BLACK_ON_DARK, onclick_event: "show_scores" })
        btn_start              : image_button({ pos: history_slot_pos(780, 582, 27, 27), size[27, 27], pack:PACK_GENERAL, id:193, offset:4 })

        side_hdr_period        : text_center({ pos: history_slot_pos(545, 165, 0, 20), size: [history_px(265), 20], align:"center", text:"", font:FONT_NORMAL_BLACK_ON_LIGHT })
        side_mission_title     : text_center({ pos: history_slot_pos(545, 192, 0, 36), size: [history_px(265), 36], align:"center", text:"", font:FONT_LARGE_BLACK_ON_DARK, clip_area:true })
        side_subtitle          : text_center({ pos: history_slot_pos(545, 220, 0, 20), size: [history_px(265), 20], align:"center", text:"", font:FONT_NORMAL_WHITE_ON_DARK })
        side_year              : text_center({ pos: history_slot_pos(545, 245, 0, 17), size: [history_px(265), 17], align:"center", text:"", font:FONT_NORMAL_BLACK_ON_DARK })

        side_scores_intro      : text({ pos: history_pos(545, 280), size: history_size(265, 100), wrap: history_px(256), text:"", font:FONT_NORMAL_BLACK_ON_DARK, multiline:true, clip_area:true })
        side_scores_body       : text({ pos: history_pos(545, 280), size: history_size(265, 130), wrap: history_px(256), text:"", font:FONT_NORMAL_BLACK_ON_DARK, multiline:true, clip_area:true })

        info_hdr_mission       : text_center({ pos: history_slot_pos(545, 272, 0, 17), size: [history_px(265), 17], align:"center", text[44, 10], font:FONT_NORMAL_WHITE_ON_DARK })
        info_line_climate      : text({ pos: history_slot_pos(545, 292, 0, 17), size: [history_px(265), 17], font:FONT_NORMAL_BLACK_ON_DARK })
        info_line_mapsize      : text({ pos: history_slot_pos(545, 312, 0, 17), size: [history_px(265), 17], font:FONT_NORMAL_BLACK_ON_DARK })
        info_line_invasion     : text({ pos: history_slot_pos(545, 332, 0, 17), size: [history_px(265), 17], font:FONT_NORMAL_BLACK_ON_DARK })
        info_line_start_region : text({ pos: history_slot_pos(545, 352, 0, 17), size: [history_px(265), 17], text[2, 6], font:FONT_NORMAL_BLACK_ON_DARK })

        info_hdr_goals         : text_center({ pos: history_slot_pos(545, 377, 0, 17), size: [history_px(265), 17], align:"center", text[44, 127], font:FONT_NORMAL_WHITE_ON_DARK })
        info_goals_body        : text({ pos: history_pos(545, 404), size: history_size(265, 130), wrap: history_px(256), font:FONT_NORMAL_BLACK_ON_DARK, multiline:true, clip_area:true })
        info_time_limit        : text({ pos: history_slot_pos(545, 484, 0, 17), size: [history_px(265), 17], font:FONT_NORMAL_YELLOW })

        info_hdr_monuments     : text_center({ pos: history_slot_pos(545, 477, 0, 17), size: [history_px(265), 17], align:"center", text[41, 48], font:FONT_NORMAL_WHITE_ON_DARK })
        info_monuments_body    : text({ pos: history_pos(545, 494), size: history_size(265, 51), wrap: history_px(256), font:FONT_NORMAL_BLACK_ON_DARK, multiline:true, clip_area:true })
    }
}
