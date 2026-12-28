log_info("akhenaten: game started")

game = extend({}, {

    simtime: __game_simtime

    @absolute_day { get: __game_absolute_day }
    simtime_year : __game_simtime.year

    @is_integral_tests { get: __game_is_integral_tests }
    @version { get: __game_version }
    @difficulty { get: __game_difficulty }
    @paused { get: __game_paused, set: __game_set_paused }
    @pause_allow { get: __game_pause_allow, set: __game_set_pause_allow }
    @tick_timer_ms { get: __game_tick_timer_ms, set: __game_set_tick_timer_ms }
    @debug_properties { get: __game_debug_properties, set: __game_set_debug_properties }
    @debug_terrain_paint { get: __game_debug_terrain_paint, set: __game_set_debug_terrain_paint }
    @debug_render_mode { get: __game_debug_render_mode, set: __game_set_debug_render_mode }
    @debug_render_mode_name { get: __game_debug_render_mode_name, set: __game_set_debug_render_mode_name }
    @last_autosave { get: __game_get_last_autosave }
    @session_active { get: __game_session_active }
    @session_last_loaded_kind { get: __game_session_last_loaded_kind }
    @session_last_loaded_mission { get: __game_session_last_loaded_mission }
    @dynasty_name {
        get: function() { return game_features.gameopt_player_name },
        set: function(name) { game_features.gameopt_player_name = name }
    }
    @gods_enabled { get: __game_gods_enabled }
    @locale_year_before_ad { get: __game_locale_year_before_ad }

    save_screenshot: __game_save_screenshot
    set_screenshot_dir: __game_set_screenshot_dir

    languages {
        @count : { get: __game_languages_count }
        @current { get: __game_language_current, set: __game_language_set_current }

        get_caption : __game_language_caption
        get_id : __game_language_id
    }

    file_exists: __game_file_exists
    load_savegame: __game_load_savegame
    write_savegame: __game_write_savegame
    delete_savegame: __game_delete_savegame
    delete_map: __game_delete_map
    get_last_loaded_file: __game_get_last_loaded_file
    editor_load_scenario: __game_editor_load_scenario
    editor_write_scenario: __game_editor_write_scenario
    init_editor: __game_init_editor
    editor_is_active: __editor_is_active
    @last_advisor { get: __game_last_advisor }
})

screen = extend(__screen, {
    @is_fullscreen_only { get: __game_is_fullscreen_only }
})

video_capture = {
    @active { get: __video_capture_active }
    toggle: function() { emit event_video_capture_toggle{ reserved: 0 } }
}

game_features {
    __property_getter: function(property) { return __game_feature_get(property) }
    __property_setter: function(property, value) { __game_feature_set(property, value) }

    @gameui_hide_new_game_top_menu {}
    @gameui_empire_city_old_names {}
    @gameopt_monthly_autosave {}
    @gameopt_ironwill {}
    @gameopt_autosave_slots {}
    @gameopt_tooltips_mode {}
    @gameopt_warnings {}
    @gameopt_popup_messages {}
    @gameopt_gods_enabled {}
    @gameopt_victory_video {}
    @gameopt_pyramid_speedup {}
    @gameopt_fullscreen {}
    @gameopt_last_save_filename {  }
    @gameopt_last_player {  }
    @gameopt_player_name {  }
    @gameopt_sound_effects_enabled {}
    @gameopt_sound_effects_volume {}
    @gameopt_sound_music_enabled {}
    @gameopt_sound_music_volume {}
    @gameopt_sound_speech_enabled {}
    @gameopt_sound_speech_volume {}
    @gameopt_sound_city_enabled {}
    @gameopt_sound_city_volume {}
    @gameopt_game_speed {}
    @gameui_sidebar_info {}
    @gameui_building_mothball_button {}
    @gameui_enhanced_shrine_info {}
    @gameplay_change_shrine_house_access {}
    @gameui_prompt_save_on_exit {}
    @gameui_road_preview_in_map_order {}
    @gameui_enhanced_nilometer {}
    @gameopt_cursor_scale {}
    @gameopt_scroll_speed {}
    @gameopt_middle_mouse_camera_pan {}
    @gameopt_middle_mouse_pan_speed {}
    @gameopt_clouds_speed {}
    @gameplay_change_random_mine_or_pit_collapses_take_money {}
    @gameplay_change_goldmine_reduced_production {}
    @gameplay_change_industry_remake_rates {}
    @gameplay_change_disaster_events_use_amount {}
    @gameplay_change_trader_capacity_1600 {}
    @gameplay_change_trader_per_good_1600 {}
    @gameplay_change_dock_smart_routing {}
    @gameplay_change_follower_runaway {}
    @gameplay_change_sled_pullers_flee {}
    @gameplay_change_sled_return_empty {}
    @gameplay_change_robber_remake {}
    @gameplay_change_tomb_robber_remake {}
    @gameplay_change_police_weapons {}
    @gameplay_change_walker_phrases_remake {}
    @gameplay_change_protestor_hunt_nobles {}
    @gameplay_change_fishing_boat_remake {}
    @gameplay_change_ferry_remake {}
    @gameplay_change_plagued_citizen_remake {}
    @gameplay_change_remake_disease {}
    @gameplay_change_wood_cutter_single_gatherer {}
    @gameplay_change_irrigation_range_5x5 {}
    @gameplay_fishing_wharf_spawn_boats {}
    @gameplay_change_fishing_points_monthly_respawn {}
    @gameplay_change_fishing_points_drift {}
    @gameplay_change_migration_unemployment {}
    @gameplay_change_house_evolve_delay {}
    @gameplay_change_abu_simbel_draw_scaffolds {}
    @gameplay_change_food_consumption_remake {}
    @gameplay_change_market_distribute_remake {}
    @gameplay_change_library_service_cap {}
    @gameplay_change_dentist_service_cap {}
    @gameplay_change_dentist_toothache {}
    @gameplay_change_physician_service_cap {}
    @gameplay_change_apothecary_remake {}
    @gameplay_change_mortuary_service_cap {}
    @gameplay_change_mortuary_linen_upkeep {}
    @gameplay_change_mortuary_mothballed_linen {}
    @gameplay_change_fort_rotation {}
    @gameplay_change_fort_refund_carry_troops {}
    @gameplay_change_statue_variants {}
    @gameplay_change_guild_statue_service {}
    @gameplay_change_mastaba_clay_delivery {}
    @gameplay_change_recruit_nearest_fort {}
    @gameplay_bast_lion_raid {}
    @gameplay_seth_asp_raid {}
    @gameplay_ptah_scorpion_raid {}
    @gameplay_enhanced_auto_resolve_invasions {}
    @gameplay_enhanced_invasion_bribe {}
    @gameplay_enhanced_flood_basins {}
    @gameplay_enhanced_historical_economy {}
    @gameplay_enhanced_food_mill {}
    @gameplay_enhanced_industry_office {}
    @gameplay_enhanced_labor_category_split {}
    @gameplay_enhanced_walker_spawn_boost {}
    @gameplay_enhanced_walker_move_boost {}
    @gameplay_enhanced_festival_calendar {}
    @gameplay_enhanced_city_ambient {}
    @gameplay_enhanced_local_cults {}
    @gameplay_enhanced_fog_of_war {}
    @gameplay_juggler_school_one_walker {}
    @gameplay_chariots_workshop_needs_weapons {}
    @gameplay_sphinx_artisans {}
    @gameplay_city_flotsam_enabled {}
    @gameplay_change_fixed_workers {}
    @gameplay_fixed_worker_percent {}
    @gameplay_change_industry_nearby_houses {}
    @gameplay_change_jeweler_nearby_discount {}
    @gameopt_display_size {}
    @gameopt_fullscreen_resolution {}
    @gameplay_change_multiple_temple_complexes {}
    @gameplay_change_work_camp_one_worker_per_month {}
    @gameplay_change_work_camp_destination_at_spawn {}
    @gameplay_change_work_camp_distance_scaled_farm_workers {}
    @gameplay_change_empire_map_runs_simulation {}
    @gameplay_pause_sim_while_building {}
    @gameplay_fix_editor_events {}
    @gameopt_disable_victory {}
    @gameui_show_water_structure_range {}
    @gameui_show_building_road_access {}
    @gameui_show_delivery_paths {}
    @gameui_flat_buildings {}
    @gameui_highlight_top_menu_hover {}
    @gameopt_unlock_all_campaigns {}
    @gameplay_brewery_requires_water {}
    @gameplay_change_new_tax_collection_system {}
    @gameplay_change_well_radius_depends_moisture {}
    @gameplay_copper_mine_can_build_near_mountains {}
    @gameui_complete_ratings_columns {}
    @gameui_overlay_show_gray_buildings {}
    @gameui_rotate_manually {}
    @gameui_auto_cycle_variants {}
    @gameui_auto_cycle_temples {}
    @count { get: __game_features_count }
}

game_features.tooltip = __game_feature_tooltip
game_features.get = __game_feature_get
game_features.set = __game_feature_set
game_features.default = __game_feature_default
game_features.group_count = __game_feature_groups_count
game_features.group_id = __game_feature_group_id
game_features.group_title = __game_feature_group_title
game_features.group_size = __game_feature_group_size
game_features.group_feature = __game_feature_group_feature

// Ironwill (IW*): player saves only via ironwill.svx checkpoint (Exit / Escape / Alt+F4).
// Choice is made on mission briefing (like difficulty); locked after Start until next briefing.
var IRONWILL_CHECKPOINT_FILENAME = "ironwill.svx"

function game_allows_player_save() {
    return !game_features.gameopt_ironwill
}

function game_allows_midgame_load() {
    return !game_features.gameopt_ironwill
}
