#include "boilerplate_detail.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_fog_of_war.h"
#include "city/city_kingdome_relations.h"
#include "city/city_religion.h"
#include "city/city_migration.h"

#include "building/building.h"
#include "building/building_barracks.h"
#include "building/construction/build_planner.h"
#include "building/building_storage.h"
#include "building/monuments.h"
#include "city/campaign_carry.h"
#include "city/city.h"
#include "city/city_victory.h"
#include "city/city_message.h"
#include "city/city_recorded_paths.h"
#include "city/city_resource.h"
#include "city/coverage.h"
#include "city/map.h"
#include "core/vfs/vfs.h"
#include "core/buffer.h"
#include "core/profiler.h"
#include "empire/empire.h"
#include "empire/empire_traders.h"
#include "empire/trade_prices.h"
#include "empire/type.h"
#include "figure/enemy_army.h"
#include "figure/figure_names.h"
#include "figure/formation.h"
#include "figure/route.h"
#include "grid/routing/routing.h"
#include "file_schemas.h"
#include "game/session.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "game/undo.h"
#include "grid/bridge_grid.h"
#include "grid/building.h"
#include "grid/canals.h"
#include "city/map_desirability.h"
#include "grid/elevation.h"
#include "grid/figure.h"
#include "grid/floodplain.h"
#include "grid/gardens.h"
#include "grid/grid.h"
#include "grid/image.h"
#include "grid/image_context.h"
#include "grid/property.h"
#include "grid/random.h"
#include "grid/road_network.h"
#include "city/map_soldier_strength.h"
#include "grid/sprite.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/wall_material.h"
#include "io/chunk_serializer.h"
#include "io/io.h"
#include "js/js_register.h"
#include "scenario/distant_battle.h"
#include "scenario/editor_map_meta.h"
#include "scenario/invasion_auto_resolve.h"
#include "scenario/scenario.h"
#include "game/mission.h"

#include <algorithm>
#include <cassert>

static buffer* version_probe_buf = new buffer(4);
const int GamestateLoadDetail::read_file_version(const char* filename, int offset) {
    version_probe_buf->clear();
    if (!io_read_file_part_into_buffer(filename, NOT_LOCALIZED, version_probe_buf, 4, offset + 4))
        return -1;
    return version_probe_buf->read_i32();
}

void GamestateLoadDetail::pre_load() {
    OZZY_PROFILER_FUNCTION();
    game_session().start();
    map_image_context_init();
    map_random_init();
    editor_invasions_clear();
    editor_price_changes_clear();
    editor_demand_changes_clear();

    events::emit(event_game_mission_pre_load{});
    events::process();
}

bool GamestateLoadDetail::reset_and_apply_read_file() {
    pre_load();
    return g_chunk_io.apply_file();
}

void GamestateLoadDetail::post_load() {
    city_set_player_name(game_features::gameopt_player_name.to_string());
    mission_id_t missionid(scenario().campaign_scenario_id);

    bool is_new_mission = (game_session().last_loaded == e_session_mission);
    if (is_new_mission) {
        scenario().vars.clear();
    }

    scenario().load_metadata(missionid, is_new_mission);
    if (game_session().last_loaded == e_session_custom_map) {
        scenario().events.load_custom_map_events(missionid);
    }
    js_register_mission_vars(scenario().vars);

    empire().load_mission_metadata(missionid, /*preserve_runtime=*/!is_new_mission);
    js_register_game_handlers(missionid.value());

    // camera
    //    camera().refresh_camera_position();
    //    city_view_refresh_viewport();

    // problems / overlays
    message_manager().init_problem_areas();
    game_undo_disable();

    distant_battles().determine_distant_battle_city();

    int karmy = empire().init_distant_battle_travel_months(EMPIRE_OBJECT_KINGDOME_ARMY);
    scenario().distant_battle_set_kingdome_travel_months(karmy);

    int kenemy = empire().init_distant_battle_travel_months(EMPIRE_OBJECT_ENEMY_ARMY);
    scenario().distant_battle_set_enemy_travel_months(kenemy);

    //map
    map_image_fix_icorrect_tiles();
    map_bridge_migrate_from_sprite();
    map_wall_material_migrate_from_terrain();
    city_fog_of_war().on_post_load();

    // Enhanced auto-resolve: honor feature after load, drop ghost pending, reopen UI.
    invasion_auto_resolve().on_after_load();

    // building counts / storage
    city_resource().determine_available();
    city_resource().update_allowed_foods();
    city_building_stats().update_counters();
    city_on_post_load();
    city_resource().calculate_stocks();
    city_resource().calculate_storageyard_stocks();
    building_storage_reset_building_ids();
    city_avg_coverage().update();
    empire_traders().purge_dead();

    city_gods().ra_no_traders_months_left = std::clamp<int>(city_gods().ra_no_traders_months_left, 0, 12);
    city_gods().ra_harshly_reduced_trading_months_left
      = std::clamp<int>(city_gods().ra_harshly_reduced_trading_months_left, 0, 12);

    // Save/map chunks already hold prices; reset only for a fresh mission start.
    if (is_new_mission) {
        trade_prices().reset();
    }

    // city data special cases
    switch (game_session().last_loaded) {
    default:
        assert(false);
        break;

    case e_session_mission:
        game_features::gameopt_game_speed.set( 80 );
        city_init_funds();
        empire().init_mission_resources(scenario().init_resources);
        // Pass JS player_rank from load_metadata � not campaign_scenario_id.
        city_kingdome().load_scenario(city_kingdome().player_rank, game_session().last_loaded);
        events::emit(event_building_menu_update{ "stage_normal" });
        break;

    case e_session_save:
        events::emit(event_building_menu_update{ "stage_normal" });
        break;

    case e_session_custom_map:
        city_init_funds();
        empire().init_mission_resources(scenario().init_resources);
        city_kingdome().load_scenario(city_kingdome().player_rank, game_session().last_loaded);
        events::emit(event_building_menu_update{ "stage_normal" });
        break;
    }

    // city messages
    message_manager().clear_scroll();

    map_tiles_gardens_update_all();

    events::emit(event_level_post_load{static_cast<int>(game_session().last_loaded), scenario().campaign_scenario_id});
}

void GamestateLoadDetail::upgrade_older_save() {
    if (city_buildings().map_start_missing) {
        scenario().add_missing_map_buildings();
    }
}


bool GamestateLoadDetail::load_mission_map_raw(int scenario_id, const char *map_path) {
    if (!map_path || !map_path[0]) {
        return false;
    }

    // Map files do not store carry savings / troops / campaign rank; preserve across pre_load().
    const int32_t saved_carry = city_kingdome().campaign_carry_personal_savings;
    const int32_t saved_rank = scenario().campaign_mission_rank;
    const campaign_carry_t saved_troops = campaign_carry();

    vfs::path full = vfs::path(map_path).resolve();
    auto mapfile = vfs::file_open(full);
    if (!g_chunk_io.read_file(mapfile, 0, FILE_FORMAT_MAP_FILE, read_file_version, file_schema)) {
        return false;
    }
    if (!reset_and_apply_read_file()) {
        return false;
    }

    city_kingdome().campaign_carry_personal_savings = saved_carry;
    scenario().campaign_mission_rank = saved_rank;
    campaign_carry() = saved_troops;

    // Campaign session so post_load() applies JS metadata as a new mission (not custom-map hacks).
    game_session().last_loaded = e_session_mission;
    game_session().last_loaded_mission = map_path;
    scenario().campaign_scenario_id = scenario_id;
    scenario().scmode = e_scenario_normal;
    return true;
}

