module debug_panels

require game/script_events
require game/debug/view_panels
require game/debug/city_panels
require game/debug/government_panels
require game/debug/empire_panels
require game/debug/event_panel
require game/debug/record_panels
require game/debug/mission_panels
require game/debug/feature_panel

[on_event]
function draw_debug_panels(ev : event_draw_debug_properties) {
    game_ui_panel()
    figure_panel()
    events_panel()
    empire_traders_panel()
    empire_cities_panel()
    selected_city_panel()
    religion_panel()
    kingdom_panel()
    building_panel()
    clouds_panel()
    mission_info_panel()
    victory_status_panel()
    victory_reasons_panel()
    migration_caps_panel()
    mission_variables_panel()
    game_time_panel()
    camera_panel()
    build_planner_panel()
    sound_panel()
    features_panel()
    buildings_panel()
    allowed_buildings_panel()
    migration_panel()
    sentiment_panel()
    enemy_armies_panel()
}
