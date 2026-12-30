#include "core/script_native.h"
#include "sound/sound_speech.h"

#include "core/vfs/vfs.h"
#include "core/log.h"
#include "core/settings_vars.h"

#include "sound/sound_walker.h"
#include "sound/sound.h"

#include "overlays/city_overlay.h"
#include "graphics/image.h"
#include "core/image_desc.h"
#include "figure/figure.h"
#include "io/gamefiles/lang.h"
#include "platform/arguments.h"
#include "platform/version.hpp"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "app/app.h"
#include "game/file_editor.h"
#include "core/frame_hooks.h"
#include "app/game.h"
#include "game/session.h"
#include "game/game_config.h"
#include "editor/editor.h"
#include "game/mission.h"
#include "game/game_events.h"
#include "scenario/scenario.h"
#include "scenario/editor.h"
#include "core/encoding.h"
#include "core/locale.h"
#include "game/game_environment.h"
#include "city/city.h"
#include "city/city_finance.h"
#include "city/city_warnings.h"
#include "io/gamestate/boilerplate.h"
#include "io/chunk_serializer.h"
#include "window/autoconfig_window.h"
#include "window/intro_video.h"
#include "window/plain_message_dialog.h"
#include "core/profiler.h"
#include "core/system_time.h"
#include "graphics/window.h"
#include "graphics/video.h"
#include "graphics/elements/ui.h"
#include "input/cursor_look.h"
#include "io/file_types.h"
#include <vector>
#include <sstream>
#include <string>
#include <iostream>

pcstr __game_get_last_loaded_file(int type) {
    return file_types().of((file_type)type).last_loaded_file;
}
ANK_FUNCTION(__game_get_last_loaded_file)

void __set_last_loaded_utf8(int type, pcstr basename) {
    if (!basename) {
        return;
    }
    file_types().of((file_type)type).last_loaded_file = basename;
}
ANK_FUNCTION(__set_last_loaded_utf8)

int __game_screen_width() {
    return screen_width();
}
ANK_FUNCTION(__game_screen_width);
int __game_screen_height() {
    return screen_height();
}
ANK_FUNCTION(__game_screen_height)
int __game_frame() {
    return frame_events().frame;
}
ANK_FUNCTION(__game_frame)
int __game_time_millis() {
    return (int)time_get_millis();
}
ANK_FUNCTION(__game_time_millis)
bool __game_session_active() {
    return game_session().active;
}
ANK_FUNCTION(__game_session_active)
int __game_session_last_loaded_kind() {
    return (int)game_session().last_loaded;
}
ANK_FUNCTION(__game_session_last_loaded_kind)
xstring __game_session_last_loaded_mission() {
    return game_session().last_loaded_mission.empty() ? "" : game_session().last_loaded_mission;
}
ANK_FUNCTION(__game_session_last_loaded_mission)
xstring __game_version() {
    return get_version();
}
ANK_FUNCTION(__game_version)
xstring __game_recent_log_errors(int max_lines) {
    return logs::recent_errors(max_lines);
}
ANK_FUNCTION(__game_recent_log_errors)
xstring __game_recent_log_tail(int max_lines) {
    return logs::recent_log_tail(max_lines);
}
ANK_FUNCTION(__game_recent_log_tail)
int __game_io_file_schema_version() {
    return g_chunk_io.get_file_version();
}
ANK_FUNCTION(__game_io_file_schema_version)
bool __game_load_savegame(pcstr filename) {
    cursor_looks().show(CURSOR_LOOK_WAIT);
    return GamestateIO::load_savegame(filename);
}
ANK_FUNCTION(__game_load_savegame)
bool __game_write_savegame(pcstr filename_short) {
    cursor_looks().show(CURSOR_LOOK_WAIT);
    return GamestateIO::write_savegame(filename_short);
}
ANK_FUNCTION(__game_write_savegame)
bool __game_delete_savegame(pcstr filename_short) {
    return GamestateIO::delete_savegame(filename_short);
}
ANK_FUNCTION(__game_delete_savegame)
bool __game_delete_map(pcstr filename_short) {
    return GamestateIO::delete_map(filename_short);
}
ANK_FUNCTION(__game_delete_map)
bool __game_editor_load_scenario(pcstr path) {
    return game_file_editor_load_scenario(path) != 0;
}
ANK_FUNCTION(__game_editor_load_scenario)
bool __game_editor_write_scenario(pcstr path) {
    return game_file_editor_write_scenario(path) != 0;
}
ANK_FUNCTION(__game_editor_write_scenario)
void __game_editor_create_scenario(int size) {
    game_file_editor_create_scenario(size);
}
ANK_FUNCTION(__game_editor_create_scenario)
bool __game_init_editor() {
    return game_init_editor();
}
ANK_FUNCTION(__game_init_editor)
void __game_exit_editor() {
    game_exit_editor();
}
ANK_FUNCTION(__game_exit_editor)
bool __scenario_is_saved() {
    return scenario().is_saved;
}
ANK_FUNCTION(__scenario_is_saved)
void __scenario_editor_clear_predator_herd_points() {
    scenario_editor().clear_predator_herd_points();
}
ANK_FUNCTION(__scenario_editor_clear_predator_herd_points)
void __scenario_editor_clear_fishing_points() {
    scenario_editor().clear_fishing_points();
}
ANK_FUNCTION(__scenario_editor_clear_fishing_points)
void __scenario_editor_clear_invasion_points() {
    scenario_editor().clear_invasion_points();
}
ANK_FUNCTION(__scenario_editor_clear_invasion_points)
void __video_stop() {
    video_stop();
}
ANK_FUNCTION(__video_stop)
void __game_load_mission(int scenario_id, int start_immediately) {
    cursor_looks().show(CURSOR_LOOK_WAIT);
    GamestateIO::load_mission(scenario_id, !!start_immediately);
}
ANK_FUNCTION(__game_load_mission)
bool __game_load_map(pcstr filename_short, int start_immediately) {
    cursor_looks().show(CURSOR_LOOK_WAIT);
    return GamestateIO::load_map(filename_short, true, !!start_immediately);
}
ANK_FUNCTION(__game_load_map)
void __game_start_loaded_file() {
    GamestateIO::start_loaded_file();
}
ANK_FUNCTION(__game_start_loaded_file)
bool __game_mission_is_valid(int scenario_id) {
    const mission_step_t* s = missions().scenario_step(scenario_id);
    return s && s->campaign_id >= 0;
}
ANK_FUNCTION(__game_mission_is_valid)
int __game_campaign_id_for_scenario(int scenario_id) {
    return missions().scenario_campaign_id(scenario_id);
}
ANK_FUNCTION(__game_campaign_id_for_scenario)
void __game_speech_stop() {
    sound_speech().stop();
}
ANK_FUNCTION(__game_speech_stop)
bool __game_file_exists(pcstr path) {
    return path && *path && vfs::file_exists(path);
}
ANK_FUNCTION(__game_file_exists)
bool __game_gods_enabled() {
    return game_features::gameopt_gods_enabled.to_bool();
}
ANK_FUNCTION(__game_gods_enabled)
bool __game_is_integral_tests() {
    return g_args.is_integral_tests();
}
ANK_FUNCTION(__game_is_integral_tests)

void __log_marker(pcstr message) {
    if (g_args.is_integral_tests()) {
        logs::info("[test-marker] %s", message);
    }

    logs::info("%s", message);
}
ANK_FUNCTION(__log_marker);
void __scenario_init() {
    scenario().init();
}
ANK_FUNCTION(__scenario_init)
void __debug_crash() {
    events::emit(event_city_warning{"Trying to crash the game"});
    const int* p = nullptr;
    std::cout << *p;
}
ANK_FUNCTION(__debug_crash)

void __lang_text_draw_multiline(int group, int number, int x, int y, int box_width, int font) {
    pcstr str = localization().get_string(group, number);
    if (str) {
        ui::draw::text_multiline(str, vec2i{x, y}, box_width, (e_font)font, 0);
    }
}
ANK_FUNCTION(__lang_text_draw_multiline)

int __game_locale_year_before_ad() {
    return locale_year_before_ad() ? 1 : 0;
}
ANK_FUNCTION(__game_locale_year_before_ad)

xstring __game_window_get_id() {
    return window_get_id();
}
ANK_FUNCTION(__game_window_get_id)

void window_show_by_id(pcstr section) {
    autoconfig_window::show(section);
}
ANK_FUNCTION(window_show_by_id)

void __window_plain_message_dialog_show(pcstr title, pcstr message) {
    window_plain_message_dialog_show(title, message, "");
}
ANK_FUNCTION(__window_plain_message_dialog_show)
