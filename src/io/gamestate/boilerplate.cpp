#include "boilerplate.h"
#include "game/localization.h"
#include "city/city_maintenance.h"
#include "boilerplate_detail.h"
#include "io/og_save/og_save.h"
#include "io/og_save/og_load.h"

#include "building/construction/build_planner.h"
#include "building/building_ferry.h"
#include "building/building_granary.h"
#include "building/building_storage.h"
#include "building/building_wall.h"
#include "building/monuments.h"
#include "game/game_config.h"
#include "game/autosave_module.h"
#include "city/city.h"
#include "city/city_fishing_points.h"
#include "city/city_animals.h"
#include "city/map.h"
#include "city/city_message.h"
#include "city/campaign_carry.h"
#include "city/military.h"
#include "city/city_resource.h"
#include "core/bstring.h"
#include "core/vfs/vfs.h"
#include "empire/empire.h"
#include "empire/empire_map.h"
#include "empire/type.h"
#include "empire/trade_prices.h"
#include "figure/enemy_army.h"
#include "figure/figure_names.h"
#include "figure/route.h"
#include "empire/trader_handler.h"
#include "game/mission.h"
#include "game/undo.h"
#include "core/xvalue.h"
#include "grid/canals.h"
#include "grid/trees.h"
#include "grid/building.h"
#include "city/map_desirability.h"
#include "grid/elevation.h"
#include "grid/figure.h"
#include "grid/image.h"
#include "grid/gardens.h"
#include "grid/image_context.h"
#include "grid/orientation.h"
#include "grid/property.h"
#include "grid/random.h"
#include "grid/road_network.h"
#include "grid/routing/routing.h"
#include "city/map_soldier_strength.h"
#include "grid/sprite.h"
#include "grid/bridge_grid.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/wall_material.h"
#include "grid/moisture.h"
#include "grid/floodplain.h"
#include "city/city_flood_basins.h"
#include "grid/water.h"
#include "grid/sandstone.h"
#include "grid/stone.h"
#include "grid/limestone.h"
#include "grid/granite.h"
#include "grid/golden.h"
#include "grid/copper.h"
#include "grid/clay.h"
#include "grid/gems.h"
#include "game/session.h"
#include "game/game_pace.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "editor/editor.h"
#include "scenario/criteria.h"
#include "scenario/demand_change.h"
#include "scenario/distant_battle.h"
#include "scenario/earthquake.h"
#include "scenario/editor_map_meta.h"
#include "scenario/scenario_revolt.h"
#include "scenario/scenario_invasion.h"
#include "scenario/invasion_auto_resolve.h"
#include "scenario/price_change.h"
#include "scenario/request.h"
#include "scenario/scenario.h"
#include "scenario/mission_script.h"
#include "js/js_register.h"
#include "window/window_city.h"
#include "io/file_types.h"
#include "game/game_events.h"
#include "empire/empire.h"
#include "city/city_warnings.h"
#include "city/city_recorded_paths.h"
#include "empire/empire_traders.h"

#include "file_schemas.h"
#include "city/coverage.h"
#include "city/city_floods.h"
#include "core/log.h"
#include "core/profiler.h"
#include "io/io.h"
#include "io/chunk_serializer.h"
#include "js/js_register.h"
#include "core/console_command.h"
#include "window/popup_dialog.h"


#include <algorithm>
#include <cassert>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <vector>
#include <cstdio>

#ifdef _MSC_VER
// not #if defined(_WIN32) || defined(_WIN64) because we have strncasecmp in mingw
#define strncasecmp _strnicmp
#define strcasecmp _stricmp
#include <direct.h>
#else
#include <sys/stat.h>
#endif

uint32_t save_data_version() {
    return latest_save_version;
}

uint32_t svx_container_version() {
    return svx::CONTAINER_REV;
}

vfs::path fullpath_player_folder(pcstr player_name) {
    return vfs::path(vfs::save_folder().c_str(), "/", player_name ? player_name : "");
}

vfs::path fullpath_saves(vfs::path filename) {
    if (strncasecmp(filename, "Save/", 5) == 0 || strncasecmp(filename, "Save\\", 5) == 0) {
        return vfs::path(vfs::save_folder().c_str(), filename.c_str() + strlen(vfs::SAVE_FOLDER));
    }

    const vfs::path folder = fullpath_player_folder(game_features::gameopt_player_name.to_string().c_str());
    return vfs::path(folder.c_str(), "/", filename);
}

vfs::path fullpath_maps(vfs::path filename) {
    if (strncasecmp(filename, "Maps/", 5) == 0 || strncasecmp(filename, "Maps\\", 5) == 0) {
        return filename;
    }
    return vfs::path(vfs::MAPS_FOLDER, "/", filename.c_str());
}

struct gamestate_io_options_t {
    bool replay_autosave = true;
};

static gamestate_io_options_t& gamestate_io_options() {
    return xvalue<gamestate_io_options_t>::ref();
}

void GamestateIO::set_replay_autosave(bool enabled) {
    gamestate_io_options().replay_autosave = enabled;
}

bool GamestateIO::write_family_marker(pcstr filename_short) {
    vfs::path full = fullpath_saves(filename_short);
    vfs::path folders = vfs::content_path(fullpath_saves("").c_str());

    logs::info("Save player data: writing %s (dir %s)", full.c_str(), folders.c_str());
    vfs::create_folders(folders);

    // FILE_FORMAT_SAVE_FILE (.sav) stub — not a city save, so no Ironwill / last_save update.
    const bool save_ok = g_chunk_io.serialize(full, 0, FILE_FORMAT_SAVE_FILE, save_data_version(),
                                              file_schema_family_marker);
    if (save_ok) {
        logs::info("Save player data: OK %s", full.c_str());
    } else {
        logs::error("Save player data: FAILED %s", full.c_str());
    }
    return save_ok;
}

bool GamestateIO::write_savegame(pcstr filename_short) {
    // Gate by flag + whitelist only (session.active is not cleared on main menu — E4/R6).
    if (game_features::gameopt_ironwill.to_bool()
        && !autosave_module_t::is_ironwill_exempt_save(filename_short)) {
        logs::info("Save game: blocked by Ironwill (%s)", filename_short ? filename_short : "");
        return false;
    }

    vfs::path full = fullpath_saves(filename_short);
    vfs::path folders = vfs::content_path(fullpath_saves("").c_str());
    vfs::create_folders(folders);

    logs::info("Save game: writing %s", full.c_str());

    e_file_format format = get_format_from_file(filename_short);
    assert(format == FILE_FORMAT_SAVE_FILE_EXT);
    bool save_ok = g_chunk_io.serialize(full, 0, format, save_data_version(), file_schema);
    if (save_ok) {
        if (!autosave_module_t::is_monthly_filename(filename_short)) {
            game_features::gameopt_last_save_filename = full.c_str();
            game_features::gameopt_last_player = game_features::gameopt_player_name.to_string();
            game_features::save();
        }
        logs::info("Save game: OK %s", full.c_str());
    } else {
        logs::error("Save game: FAILED %s", full.c_str());
    }

    return save_ok;
}

bool GamestateIO::write_map(pcstr path, bool relative) {
    if (!path || !path[0]) {
        return false;
    }
    if (relative) {
        return g_chunk_io.serialize(fullpath_maps(path), 0, FILE_FORMAT_MAP_FILE, 160, file_schema);
    }
    return g_chunk_io.serialize(path, 0, FILE_FORMAT_MAP_FILE, 160, file_schema);
}

static void show_map_file_missing(pcstr map_file) {
    bstring512 body;
    body.printf("Map file not found:\n%s", map_file);
    popup_dialog::show_ok(localization().text_from_key("#popup_dialog_map_file_missing"), body.c_str());
}

bool GamestateIO::load_mission(const int scenario_id, bool start_immediately) {
    const mission_script_t::ptr script = mission_script_t::find(scenario_id);
    const xstring map_file = script ? script->config.map_file : xstring();
    if (map_file.empty()) {
        logs::error("Mission %d: no map_file in mission script", scenario_id);
        return false;
    }

    const vfs::path map_full = vfs::path(map_file.c_str()).resolve();
    if (!vfs::file_exists(map_full)) {
        logs::error("Mission %d: map file missing: %s", scenario_id, map_file.c_str());
        show_map_file_missing(map_file.c_str());
        return false;
    }

    if (!GamestateLoadDetail::load_mission_map_raw(scenario_id, map_file.c_str())) {
        logs::error("Mission %d: map_file '%s' failed to load", scenario_id, map_file.c_str());
        return false;
    }

    // Scenario selection loads with start_immediately=false, so start_loaded_file()
    // (which also calls init_cities) never runs. post_load() needs EMPIRE_CITY_OURS via
    // update_allowed_foods() — rebuild cities from empire objects first.
    empire().init_cities();

    GamestateLoadDetail::post_load();

    empire().fix_trade_routes();

    // finish loading and start
    if (start_immediately) {
        start_loaded_file();

        // replay mission autosave file
        if (gamestate_io_options().replay_autosave) {
            bstring256 filename("autosave_replay.", file_types().saved_game_expanded.extension);
            GamestateIO::write_savegame(filename);
        }
    }

    return true;
}

static bool load_custom_mission(pcstr map_file) {
    if (!vfs::file_exists(fullpath_maps(map_file).resolve())) {
        logs::error("Custom map file missing: %s", map_file);
        show_map_file_missing(map_file);
        return false;
    }
    if (!GamestateIO::load_map(map_file, true, false)) {
        return false;
    }
    scenario().scmode = e_scenario_custom_map;
    return true;
}

bool GamestateIO::load_og_savegame(pcstr full_path, bool start_immediately) {
    og::savegame original;
    std::string error;
    if (!og::read_savegame_file(full_path, original, error)) {
        logs::error("[og-save] %s: %s", full_path, error.c_str());
        return false;
    }

    if (original.missing_chunks) {
        logs::info("[og-save] %s: %d extended chunks are empty in the file, read as zeros", full_path,
          original.missing_chunks);
    }

    // Scenario rules, events and the empire come from our mission script; the save adds the city on top.
    const std::string custom_map = og::custom_map_file(original);
    const int mission = custom_map.empty() ? og::mission_id(original) : missions().find_custom_map(custom_map.c_str());
    if (mission < 0) {
        logs::error("[og-save] %s: custom map %s has no mission script", full_path, custom_map.c_str());
        return false;
    }
    if (!(custom_map.empty() ? load_mission(mission, false) : load_custom_mission(custom_map.c_str()))) {
        logs::error("[og-save] %s: mission %d failed to load", full_path, mission);
        return false;
    }

    og::load_report report;
    og::load_grids(original);
    og::load_world(original);
    og::load_city_state(original);
    og::load_buildings(original, report);
    og::load_formations(original, report);
    og::load_events(original, report);
    logs::info("[og-save] %s: mission %d, %d buildings (%d dropped, %d without per-type data), %d figures dropped, "
               "%d legions (%d formations dropped), %d events synced (%d unmatched)",
      full_path, mission, report.buildings, report.buildings_dropped, report.buildings_runtime_unmapped,
      report.figures_dropped, report.legions, report.formations_dropped, report.events_synced, report.events_unmatched);

    game_session().last_loaded = e_session_save;
    game_session().last_loaded_mission = full_path;
    GamestateLoadDetail::post_load();
    og::load_after_post_load(original);

    if (start_immediately) {
        start_loaded_file();
    }
    return true;
}

static bool load_savegame_reader(vfs::reader savegame, e_file_format file_format, pcstr name, bool start_immediately) {
    g_chunk_io.min_file_version = (file_format == FILE_FORMAT_SAVE_FILE_EXT) ? (int)min_save_version : 0;
    const bool read
      = g_chunk_io.read_file(savegame, 0, file_format, GamestateLoadDetail::read_file_version, file_schema);
    g_chunk_io.min_file_version = 0;
    if (!read) {
        if (g_chunk_io.was_rejected_old_version()) {
            popup_dialog::show_ok(localization().text_from_key("#popup_dialog_save_too_old"), name ? name : "");
        }
        return false;
    }
    if (!GamestateLoadDetail::reset_and_apply_read_file()) {
        return false;
    }

    game_session().last_loaded = e_session_save;
    game_session().last_loaded_mission = name;
    GamestateLoadDetail::post_load();
    GamestateLoadDetail::upgrade_older_save();

    if (start_immediately) {
        GamestateIO::start_loaded_file();
    }

    return true;
}

bool GamestateIO::load_savegame(pcstr filename_short, bool start_immediately) {
    bstring256 full = fullpath_saves(filename_short).resolve();

    if (!vfs::file_exists(full)) {
        logs::error("Load game: file not found %s", full.c_str());
        return false;
    }

    if (get_format_from_file(filename_short) == FILE_FORMAT_SAVE_FILE) {
        return load_og_savegame(full.c_str(), start_immediately);
    }

    return load_savegame_reader(vfs::file_open(full), get_format_from_file(filename_short), filename_short,
      start_immediately);
}

bool GamestateIO::write_savegame_memory(std::vector<uint8_t>& out) {
    return g_chunk_io.serialize_to_bytes(save_data_version(), file_schema, out);
}

bool GamestateIO::load_savegame_memory(const std::vector<uint8_t>& bytes, pcstr name, bool start_immediately) {
    if (bytes.empty()) {
        logs::error("Load game: empty memory save %s", name);
        return false;
    }
    void* copy = malloc(bytes.size());
    memcpy(copy, bytes.data(), bytes.size());
    auto reader = std::make_shared<vfs::data_reader>("memory save", copy, (int)bytes.size());
    return load_savegame_reader(reader, FILE_FORMAT_SAVE_FILE_EXT, name, start_immediately);
}

bool GamestateIO::load_map(pcstr filename, bool relative, bool start_immediately) {
    OZZY_PROFILER_FUNCTION();
    vfs::path fullpath;
    if (relative) {
        fullpath = fullpath_maps(filename).resolve();
    } else {
        fullpath = vfs::path(filename).resolve();
    }

    auto mapfile = vfs::file_open(fullpath);
    if (!g_chunk_io.read_file(mapfile, 0, FILE_FORMAT_MAP_FILE, GamestateLoadDetail::read_file_version, file_schema)) {
        return false;
    }
    if (!GamestateLoadDetail::reset_and_apply_read_file()) {
        return false;
    }

    game_session().last_loaded = e_session_custom_map;
    game_session().last_loaded_mission = filename;
    scenario().set_name(filename);
    scenario().campaign_scenario_id = missions().custom_map_scenario(filename);
    empire().init_cities();
    auto cities = empire().get_cities();
    const bool has_ourcity = std::any_of(cities.begin(), cities.end(),
      [](const empire_city& city) { return city.in_use && city.type == EMPIRE_CITY_OURS; });
    if (!has_ourcity) {
        cities[0].type = EMPIRE_CITY_OURS;
        cities[0].in_use = true;
    }

    // ED5: custom-map play loads *.meta.js (requests/invasions/price/demand)
    // before start_loaded_file inits. Editor load applies meta itself after strip.
    if (!editor_is_active()) {
        if (vfs::file_exists(editor_map_meta_path(fullpath.c_str()))) {
            scenario().events.clear_for_editor();
            editor_map_meta_load(fullpath.c_str());
        }
    }

    GamestateLoadDetail::post_load();

    if (start_immediately) {
        start_loaded_file();
        if (gamestate_io_options().replay_autosave) {
            bstring256 filename("autosave_replay.", file_types().saved_game_expanded.extension);
            GamestateIO::write_savegame(filename);
        }
    }

    return true;
}

void GamestateIO::start_loaded_file() {
    // build the map grids when loading MAP files
    if (game_session().last_loaded != e_session_save) {
        // initialize grids
        map_tiles_river_refresh_entire();
        map_tiles_update_all_earthquake();
        map_tiles_update_all_rocks();
        map_sandstone_init();
        map_stone_init();
        map_limestone_init();
        map_granite_init();
        map_golden_init();
        map_copper_init();
        map_gems_init();
        map_clay_init();
        map_tiles_add_entry_exit_flags();
        map_tiles_update_all_cleared_land();
        map_tiles_update_all_empty_land();
        map_tiles_update_all_meadow();
        map_tiles_update_all_roads();
        map_tiles_update_all_plazas();
        map_canal_update_all_tiles(0);

        //        map_natives_init();
        city_fishing_points().create();
        city_animals().create_herds();

        city_map().entry_point = scenario().map.entry_point;
        city_map().exit_point = scenario().map.exit_point;

        simtime().init(scenario().start_year);

        // traders / empire
        empire_map().init_scenario();
        empire_traders().reset();

        // set up events
        scenario_revolt_init();
        scenario_criteria().init_max_year();
        invasions().init();
        distant_battles().determine_distant_battle_city();
        scenario_demand_change_init();
        scenario_price_change_init();
    }

    map_moisture_recompute_profile();

    camera().init();
    if (game_session().last_loaded == e_session_mission) {
        scenario().place_map_buildings();
    }
    map_orientation_update_buildings();
    // Corners first: the off-map ring mirrors them, and mirroring corners a later load has already cleared
    // would give that load a different ring.
    map_normalize_outside_diamond_all();
    map_terrain_init_outside_map();

    // river / garden tiles refresh
    build_terrain_caches();
    flood_basins().rebuild();
    canals_reset_hold_phase();

    // routing
    routing().update_all();
    figure_route_clean();
    city_map().update_road_network();
    building_ferry::update_routes();
    city_maintenance().check_kingdome_access();

    // tiles
    g_simulation.run_load(LOAD_PHASE_MAP_TILES);
    map_water_rebuild_shores();
    map_tiles_update_floodplain_images();
    map_tiles_river_refresh_entire();
    map_tiles_gardens_determine();
    map_tiles_upadte_all_marshland_tiles();
    map_tree_update_all_tiles();
    map_building_update_all_tiles();

    autoconfig_window::before_mission_start();
    events::emit(event_mission_start{scenario().campaign_scenario_id});

    if (game_session().last_loaded == e_session_mission) {
        campaign_carry().activate_for_mission(scenario().carry_troops_mask);
        campaign_carry().post_notice_if_needed();
        // Monument store survives missions without carry_monuments (e.g. Maritis 50).
        if (scenario().carry_monuments) {
            campaign_carry().apply_monuments();
        }
    }

    city_before_start_simulation();
    game_session().before_start_simulation();
    game_session().active = true;

    const bool show_briefing = (game_session().last_loaded == e_session_mission);
    if (show_briefing) {
        events::emit(event_mission_briefing_show_after_load{scenario().campaign_scenario_id});
    } else {
        game_pace().paused = false;
        window_city_show();
        events::emit(event_music_update{true});
    }

    events::process();
    game_session().last_loaded = e_session_none;
}

bool GamestateIO::delete_savegame(vfs::path filename_short) {
    vfs::path full = fullpath_saves(filename_short).resolve();
    return vfs::file_remove(full);
}

bool GamestateIO::delete_map(const char* filename_short) {
    vfs::path full = fullpath_maps(filename_short).resolve();
    // ED4b sidecar next to map (Maps/foo.map ? Maps/foo.meta.js).
    vfs::path meta = full;
    char *dot = std::strrchr(meta.data(), '.');
    if (dot) {
        std::snprintf(dot, (size_t)(vfs::path::capacity - (dot - meta.data())), ".meta.js");
        if (vfs::file_exists(meta)) {
            vfs::file_remove(meta);
        }
    }
    return vfs::file_remove(full);
}

declare_console_command_p(save_map) {
    bstring256 filename;
    if (!args.next(filename)) {
        out.print("Error: Please provide a filename.\n");
        out.print("Usage: save_map <filename>\n");
        out.print("Example: save_map my_custom_map\n");
        return;
    }

    if (!game_session().active) {
        out.print("Error: No active game session. Please load a map or start a mission first.\n");
        return;
    }

    bool success = GamestateIO::write_map(filename.c_str());

    out.print(success
              ? "Map saved successfully!\n"
              : "Error: Failed to save map.\n");
}