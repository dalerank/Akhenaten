#include "js/test/js_test_common.h"
#include "sound/sound_music.h"
#include "city/buildings.h"
#include "city/city_figures.h"
#include "city/city_finance.h"
#include "city/ratings.h"
#include "city/city_sentiment.h"
#include "core/main_thread.h"

#include "building/building.h"
#include "building/monument_pyramid.h"
#include "building/monuments.h"
#include "city/city.h"
#include "city/city_population.h"
#include "city/sound.h"
#include "city/city_chunks.h"
#include "city/object_info.h"
#include "content/mods.h"
#include "app/app.h"
#include "platform/screen.h"
#include "core/bstring.h"
#include "core/buffer.h"
#include "core/crc32.h"
#include "core/system_time.h"
#include "core/log.h"
#include "core/xstring.h"
#include "editor/editor.h"
#include "empire/empire.h"
#include "empire/trader_handler.h"
#include "figure/figure.h"
#include "figure/figure_impl.h"
#include "figuretype/figure_plagued_citizen.h"
#include "game/autosave_module.h"
#include "app/game.h"
#include "game/game_pace.h"
#include "game/simulation_time.h"
#include "core/frame_hooks.h"
#include "game/animation_timers.h"
#include "game/session.h"
#include "game/game_events.h"
#include "graphics/image.h"
#include "grid/tile_pixels.h"
#include "core/image_groups.h"
#include "graphics/view/view.h"
#include "graphics/view/zoom.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"
#include "input/hotkey.h"
#include "io/chunk_serializer.h"
#include "io/gamestate/boilerplate.h"
#include "io/gamestate/file_schemas.h"
#include "platform/integral_tests.h"
#include "platform/arguments.h"
#include "platform/renderer.h"
#include "scenario/scenario.h"
#include "sound/sound.h"
#include "sound/sound_city.h"
#include "widget/debug_console.h"
#include "widget/widget_minimap.h"
#include "window/autoconfig_window.h"
#include "window/window_info.h"

#include <SDL.h>
#include <algorithm>
#include <cstdlib>
#include "window/popup_dialog.h"

#include <climits>
#include <cstring>
#include <fstream>
#include <map>
#include <string>
#include <vector>

// SDL_main.h does `#define main SDL_main`; undo it here so building::main() etc.
// are not macro-mangled (this TU is not the program entry point).
#ifdef main
#undef main
#endif

static std::streamoff g_test_log_start = 0;

static std::streamoff log_file_size(pcstr path) {
    std::ifstream in(path, std::ios::binary | std::ios::ate);
    return in ? (std::streamoff)in.tellg() : 0;
}

void test_log_mark_test_start() {
    logs::flush();
    g_test_log_start = log_file_size(logs::output_path());
}

static bool file_contains_marker(pcstr path, pcstr marker, const size_t marker_len, std::streamoff start) {
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        return false;
    }

    // A log shorter than the mark was restarted during this test: all of it is ours.
    if (start > log_file_size(path)) {
        start = 0;
    }
    in.seekg(start);

    std::string chunk;
    chunk.reserve(8192 + marker_len);
    std::string tail;
    char buf[8192];
    bool strip_bom = (start == 0);

    while (in) {
        in.read(buf, sizeof(buf));
        const std::streamsize got = in.gcount();
        if (got <= 0) {
            break;
        }

        chunk = tail;
        chunk.append(buf, static_cast<size_t>(got));

        if (strip_bom && chunk.size() >= 3 && (unsigned char)chunk[0] == 0xEF && (unsigned char)chunk[1] == 0xBB
            && (unsigned char)chunk[2] == 0xBF) {
            chunk.erase(0, 3);
        }
        strip_bom = false;

        if (chunk.find(marker) != std::string::npos) {
            return true;
        }

        if (marker_len <= 1) {
            tail.clear();
        } else if (chunk.size() >= marker_len - 1) {
            tail = chunk.substr(chunk.size() - (marker_len - 1));
        } else {
            tail = chunk;
        }
    }

    return tail.find(marker) != std::string::npos;
}

bool test_log_contains(pcstr marker) {
    if (!marker || !*marker) {
        return false;
    }

    logs::flush();

    const size_t marker_len = std::strlen(marker);
    return file_contains_marker(logs::output_path(), marker, marker_len, g_test_log_start);
}

std::vector<std::string> test_log_lines_with(std::initializer_list<const char*> needles, int max_lines) {
    logs::flush();
    std::vector<std::string> lines;
    pcstr path = logs::output_path();
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        return lines;
    }
    std::streamoff start = g_test_log_start;
    if (start > log_file_size(path)) {
        start = 0;
    }
    in.seekg(start);
    std::string line;
    while ((int)lines.size() < max_lines && std::getline(in, line)) {
        if (!line.empty() && line.back() == '\r') {
            line.pop_back();
        }
        for (const char* needle : needles) {
            if (line.find(needle) != std::string::npos) {
                lines.push_back(line);
                break;
            }
        }
    }
    return lines;
}

static bool __test_find_inlog(pcstr marker) {
    return test_log_contains(marker);
}
ANK_FUNCTION_1(__test_find_inlog);

static int __test_count_inlog(pcstr marker) {
    return marker && *marker ? (int)test_log_lines_with({marker}, INT_MAX).size() : 0;
}
ANK_FUNCTION_1(__test_count_inlog);

static void test_pump(int n) {
    for (int i = 0; i < n && !g_app.quit; ++i) {
        game_pace().tick_timer_ms = 0;
        g_app.pump_one_frame();
    }
}

void __test_pump_frames(int n) {
    n = std::clamp(n, 0, 240); // safety bound: ~4s at 60fps
    test_pump(n);
}
ANK_FUNCTION_1(__test_pump_frames);

// Wall-clock pause while still drawing (for visual layer-step tests).
static void __test_sleep_ms(int ms) {
    ms = std::clamp(ms, 0, 60000);
    const Uint32 deadline = SDL_GetTicks() + (Uint32)ms;
    while (!g_app.quit && !SDL_TICKS_PASSED(SDL_GetTicks(), deadline)) {
        g_app.pump_one_frame();
        SDL_Delay(16);
    }
}
ANK_FUNCTION_1(__test_sleep_ms);

static void push_mouse_motion(int x, int y) {
    SDL_Event e{};
    e.type = SDL_MOUSEMOTION;
    e.motion.which = 0; // not SDL_TOUCH_MOUSEID
    e.motion.x = x;
    e.motion.y = y;
    e.motion.xrel = 0;
    e.motion.yrel = 0;
    SDL_PushEvent(&e);
}

// One wheel notch at (x, y): dy > 0 scrolls up (zoom in), dy < 0 down (zoom out).
static void __test_mouse_wheel(int x, int y, int dy) {
    push_mouse_motion(x, y);
    test_pump(2);
    SDL_Event e{};
    e.type = SDL_MOUSEWHEEL;
    e.wheel.which = 0;
    e.wheel.y = dy;
    SDL_PushEvent(&e);
    test_pump(2);
}
ANK_FUNCTION_3(__test_mouse_wheel);

static void push_mouse_button(Uint32 type, Uint8 button, int x, int y) {
    SDL_Event e{};
    e.type = type;
    e.button.which = 0;
    e.button.button = button;
    e.button.state = (type == SDL_MOUSEBUTTONDOWN) ? SDL_PRESSED : SDL_RELEASED;
    e.button.clicks = 1;
    e.button.x = x;
    e.button.y = y;
    SDL_PushEvent(&e);
}

static void do_synthetic_click(Uint8 sdl_button, int logical_x, int logical_y) {
    // No window id, so SDL does not remap these. Real events arrive already logical.
    push_mouse_motion(logical_x, logical_y);
    test_pump(2);
    push_mouse_button(SDL_MOUSEBUTTONDOWN, sdl_button, logical_x, logical_y);
    test_pump(2);
    push_mouse_button(SDL_MOUSEBUTTONUP, sdl_button, logical_x, logical_y);
    test_pump(8);
}

void __test_mouse_click(int x, int y) {
    do_synthetic_click(SDL_BUTTON_LEFT, x, y);
}
ANK_FUNCTION_2(__test_mouse_click);

void __test_mouse_right_click(int x, int y) {
    do_synthetic_click(SDL_BUTTON_RIGHT, x, y);
}
ANK_FUNCTION_2(__test_mouse_right_click);

void __test_mouse_move(int x, int y) {
    push_mouse_motion(x, y);
    test_pump(2);
}
ANK_FUNCTION_2(__test_mouse_move);

void __test_mouse_down(int x, int y, bool right) {
    push_mouse_motion(x, y);
    test_pump(2);
    push_mouse_button(SDL_MOUSEBUTTONDOWN, right ? SDL_BUTTON_RIGHT : SDL_BUTTON_LEFT, x, y);
    test_pump(2);
}
ANK_FUNCTION_3(__test_mouse_down);

void __test_mouse_up(int x, int y, bool right) {
    push_mouse_button(SDL_MOUSEBUTTONUP, right ? SDL_BUTTON_RIGHT : SDL_BUTTON_LEFT, x, y);
    test_pump(8);
}
ANK_FUNCTION_3(__test_mouse_up);

static vec2i __test_minimap_offset() {
    return g_minimap_window.screen_offset;
}
ANK_FUNCTION(__test_minimap_offset);

static vec2i __test_minimap_size() {
    return g_minimap_window.size;
}
ANK_FUNCTION(__test_minimap_size);

void __test_signal_ready() {
    g_test_signal_ready = true;
}
ANK_FUNCTION(__test_signal_ready);

void __test_run_console_command(pcstr command) {
    run_debug_command(command);
}
ANK_FUNCTION_1(__test_run_console_command);

bool __test_start_city_session(pcstr map_path) {
    if (game_session().active) {
        return true;
    }

    // load_map only clears scenario events when a *.meta.js sidecar exists.
    scenario().events.clear_for_editor();

    if (!GamestateIO::load_map(map_path, false, true)) {
        logs::error("test_start_city_session: load_map(%s) failed", map_path);
        return false;
    }

    auto cities = empire().get_cities();
    cities[0].type = EMPIRE_CITY_OURS;
    cities[0].in_use = true;

    return game_session().active;
}
ANK_FUNCTION_1(__test_start_city_session);

void test_drop_memory_saves();

void test_reset_session_between_tests() {
    main_thread::reset_reports();
    test_drop_memory_saves();
    if (editor_is_active()) {
        editor_set_active(0);
    }
    game_session().active = false;
    scenario().events.clear_for_editor();
    events::emit(event_show_main_menu{false});
    events::process();
}

void __test_end_city_session() {
    test_reset_session_between_tests();
}
ANK_FUNCTION(__test_end_city_session);

pcstr __test_music_current_track() {
    return sound_music().current_track_name().c_str();
}
ANK_FUNCTION(__test_music_current_track);

void __test_music_update(bool force) {
    sound_music().update(force);
}
ANK_FUNCTION_1(__test_music_update);

void __test_music_next_track() {
    sound_music().next_track();
}
ANK_FUNCTION(__test_music_next_track);

int __test_music_load_playlist(pcstr text) {
    return sound_music().load_playlist_text(text ? text : "");
}
ANK_FUNCTION_1(__test_music_load_playlist);

int __test_sound_play_effect(int effect) {
    return sound_manager().play_effect(effect);
}
ANK_FUNCTION_1(__test_sound_play_effect);

void __test_sound_emit_effect(int effect) {
    events::emit(event_sound_effect{effect});
    events::process();
}
ANK_FUNCTION_1(__test_sound_emit_effect);

void __test_sound_emit_track(pcstr track) {
    events::emit(event_sound_track{track ? track : ""});
    events::process();
}
ANK_FUNCTION_1(__test_sound_emit_track);

pcstr __test_sound_ambient_summary() {
    return sound_city().ambient_summary();
}
ANK_FUNCTION(__test_sound_ambient_summary);

void __test_music_frame() {
    sound_music().frame();
}
ANK_FUNCTION(__test_music_frame);

void __test_set_campaign_scenario_id(int id) {
    scenario().campaign_scenario_id = id;
    scenario().scmode = e_scenario_normal;
}
ANK_FUNCTION_1(__test_set_campaign_scenario_id);

// Resizes the window behind the game's back, as a drag on its frame does: only the SIZE_CHANGED event follows.
static void __test_window_os_resize(int w, int h) {
    SDL_SetWindowSize((SDL_Window*)platform_screen().sdl_window(), w, h);
}
ANK_FUNCTION_2(__test_window_os_resize);

void __test_process_events() {
    events::process();
}
ANK_FUNCTION(__test_process_events);

void __test_process_scenario_events() {
    scenario().events.process_events();
}
ANK_FUNCTION(__test_process_scenario_events);

color __test_color_roundtrip(color c) {
    return c;
}
ANK_FUNCTION_1(__test_color_roundtrip);

void __test_show_tile_info(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return;
    }

    events::emit(event_show_tile_info{b->tile, true, "test"});
}
ANK_FUNCTION_1(__test_show_tile_info);

pcstr __test_info_ui_text(pcstr element_id) {
    static bstring512 buf;
    buf = "";
    if (!element_id || !*element_id) {
        return buf.c_str();
    }
    object_info& context = common_info_window::get_object_info();
    if (!context.ui || !context.ui->contains(element_id)) {
        return buf.c_str();
    }
    buf = (*context.ui)[element_id].text().c_str();
    return buf.c_str();
}
ANK_FUNCTION_1(__test_info_ui_text);

void __test_info_ui_event(pcstr event) {
    object_info& context = common_info_window::get_object_info();
    if (context.ui && event) {
        context.ui->section_event(context.ui->get_section(), event, {});
    }
}
ANK_FUNCTION_1(__test_info_ui_event);

pcstr __test_window_ui_text(pcstr window_id, pcstr element_id) {
    static bstring512 buf;
    buf = "";
    autoconfig_window* w = autoconfig_window::find(window_id);
    if (w && w->contains(element_id)) {
        buf = (*w)[element_id].text().c_str();
    }
    return buf.c_str();
}
ANK_FUNCTION_2(__test_window_ui_text);

bool __test_window_event(pcstr window_id, pcstr event, int user_data) {
    autoconfig_window* w = autoconfig_window::find(window_id);
    if (w) {
        w->enqueue_event(event, bvariant_map{{"user_data", user_data}, {"param1", user_data}});
    }
    return w != nullptr;
}
ANK_FUNCTION_3(__test_window_event);

bool __test_window_text_event(pcstr window_id, pcstr event, pcstr text) {
    autoconfig_window* w = autoconfig_window::find(window_id);
    if (w) {
        w->enqueue_event(event, bvariant_map{{"text", xstring(text)}});
    }
    return w != nullptr;
}
ANK_FUNCTION_3(__test_window_text_event);

int __test_window_list_size(pcstr window_id, pcstr element_id) {
    autoconfig_window* w = autoconfig_window::find(window_id);
    ui::escrollable_list* list = w && w->contains(element_id) ? (*w)[element_id].dcast_scrollable_list() : nullptr;
    return list ? list->items_count() : 0;
}
ANK_FUNCTION_2(__test_window_list_size);

pcstr __test_window_list_draw_text(pcstr window_id, pcstr element_id, int index) {
    static bstring256 buf;
    buf = "";
    autoconfig_window* w = autoconfig_window::find(window_id);
    if (!w || !w->contains(element_id)) {
        return buf.c_str();
    }
    ui::escrollable_list* list = (*w)[element_id].dcast_scrollable_list();
    if (list && list->get_panel()) {
        buf = list->get_panel()->get_entry_draw_text(index);
    }
    return buf.c_str();
}
ANK_FUNCTION_3(__test_window_list_draw_text);

int __test_info_ui_image(pcstr element_id) {
    auto& context = common_info_window::get_object_info();
    if (!context.ui) {
        return -1;
    }
    return (*context.ui)[element_id].image().tid();
}
ANK_FUNCTION_1(__test_info_ui_image);

int __test_info_ui_enabled(pcstr element_id) {
    if (!element_id || !*element_id) {
        return -1;
    }
    object_info& context = common_info_window::get_object_info();
    if (!context.ui || !context.ui->contains(element_id)) {
        return -1;
    }
    return (*context.ui)[element_id].enabled ? 1 : 0;
}
ANK_FUNCTION_1(__test_info_ui_enabled);

static void __test_camera_center_building(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return;
    }
    building* head = b->main();
    tile2i c = head->tile.shifted(head->size / 2, head->size / 2);
    int height_layers = 0;
    if (auto* pyr = head->dcast_pyramid()) {
        const vec2i foot = pyr->pyramid_params().init_tiles;
        c = head->tile.shifted(foot.x / 2, foot.y / 2);
        // Aim by *built* height, not max monument size — otherwise a 2-tier shot
        // is framed as a 5-tier stack and looks like a tight close-up.
        const int max_layers = std::max(1, foot.x / 4);
        const int phase = pyr->phase();
        int built = 1;
        if (phase >= 6) {
            built = 1 + (phase - 6) / 6;
        }
        height_layers = std::clamp(built, 1, max_layers);
    } else if (auto* m = head->dcast_monument()) {
        c = m->center_point();
    }
    if (!c.valid()) {
        return;
    }

    // Instant collapse — animated widget_sidebar_expanded_collapse() leaves the
    // expanded chrome on screen until the slide finishes (and screenshots skip that).
    camera().toggle_sidebar(1);

    // Zoom OUT = higher percentage (zoom_min=25 is close-up, zoom_max=250 is far).
    // 180 fits a 20×20 two-tier stepped pyramid in a ~1200×770 collapsed viewport.
    camera_zoom().set_scale(180.f);
    camera().set_extra_scroll_margin(120);

    // Tall brick courses draw upward from the footprint. Aim slightly NW of the
    // geometric centre so the on-screen mass (not the SE tip) lands mid-viewport.
    // Do not use lookup_tile_to_pixel: that cache is only filled during a city draw.
    if (height_layers > 1) {
        const int aim = height_layers - 1;
        c = c.shifted(-aim, -aim);
    }
    camera().go_to_mappoint(c);

    logs::info("[test-camera] tile=%d,%d cam=%d,%d zoom=%.0f layers=%d collapsed=%d vp=%d,%d", c.x(), c.y(),
      camera().camera_position.x, camera().camera_position.y, camera_zoom().get_percentage(), height_layers,
      (int)camera().sidebar_collapsed, camera().size_pixels.x, camera().size_pixels.y);
}
ANK_FUNCTION_1(__test_camera_center_building);

static void __camera_scroll(int dx, int dy) {
    // Unclamped nudge for screenshot framing.
    camera().camera_position.x += dx;
    camera().camera_position.y += dy;
    camera().tile_internal.x = camera().camera_position.x / TILE_WIDTH_PIXELS;
    camera().tile_internal.y = camera().camera_position.y / HALF_TILE_HEIGHT_PIXELS;
    camera().tile_internal.y &= ~1;
    camera().update_derived_camera_state();
}
ANK_FUNCTION_2(__camera_scroll);

static void __camera_sidebar_collapsed(int collapsed) {
    camera().toggle_sidebar(collapsed ? 1 : 0);
}
ANK_FUNCTION_1(__camera_sidebar_collapsed);

// Hot-reload stack regression: each js_vm_sync used to leave ~1 stack slot per
// [console_command=…] handler (~30). JS_STACKSIZE is 256, so ~10 reloads then
// crashed in config::refresh / UI archive load (stackoverflow ? fatal exit).
static bool __test_js_hotreload_handlers_stack_ok(int iterations) {
    js_State* J = js_vm_state();
    if (!J || iterations < 1) {
        return false;
    }

    const int baseline = J->gettop();
    for (int i = 0; i < iterations; ++i) {
        js_register_game_handlers({});
    }
    const int after = J->gettop();
    logs::info("[test-marker] hotreload_handlers_stack baseline=%d after=%d iterations=%d", baseline, after,
      iterations);
    if (after != baseline) {
        logs::info("[hotreload] handlers stack leak delta=%d", after - baseline);
        return false;
    }
    return true;
}
ANK_FUNCTION_1(__test_js_hotreload_handlers_stack_ok);

static bool __test_js_hotreload_file_stack_ok(pcstr path, int iterations) {
    js_State* J = js_vm_state();
    if (!J || !path || !*path || iterations < 1) {
        return false;
    }

    const int baseline = J->gettop();
    for (int i = 0; i < iterations; ++i) {
        js_vm_reload_file(path);
        js_vm_sync({});
    }
    const int after = J->gettop();
    logs::info("[test-marker] hotreload_file_stack path=%s baseline=%d after=%d iterations=%d", path, baseline, after,
      iterations);
    if (after != baseline) {
        logs::info("[hotreload] file reload stack leak delta=%d", after - baseline);
        return false;
    }
    return true;
}
ANK_FUNCTION_2(__test_js_hotreload_file_stack_ok);

static pcstr __test_autosave_format(int slots, int slot) {
    static bstring256 buf;
    buf = autosave_module_t::format_monthly_filename(slots, slot, "svx");
    return buf.c_str();
}
ANK_FUNCTION_2(__test_autosave_format);

static int __test_autosave_pick(int slots, int exists_mask, int m0, int m1, int m2) {
    bool exists[10] = {};
    uint64_t mtime[10] = {};
    if (slots < 1) {
        slots = 1;
    }
    if (slots > 10) {
        slots = 10;
    }
    const int mtimes_in[] = {m0, m1, m2};
    for (int i = 0; i < slots; ++i) {
        exists[i] = (exists_mask & (1 << i)) != 0;
        mtime[i] = exists[i] ? (uint64_t)(i < 3 ? mtimes_in[i] : (100 + i)) : UINT64_MAX;
    }
    return autosave_module_t::pick_slot(slots, exists, mtime);
}
ANK_FUNCTION_5(__test_autosave_pick);

static bool __test_ironwill_exempt(pcstr filename_short) {
    return autosave_module_t::is_ironwill_exempt_save(filename_short);
}
ANK_FUNCTION_1(__test_ironwill_exempt);

// Headless: no frame pump, no rendering, no per-frame anti_scum roll — only what game_t::update does per tick.
static int __test_run_ticks(int n) {
    if (!game_session().active || editor_is_active()) {
        logs::error("[test] __test_run_ticks: no active city session");
        return 0;
    }
    n = std::clamp(n, 0, 100000);
    if (g_args.integraltest_realtime()) {
        const int target = simtime().absolute_tick(true) + n;
        while (!g_app.quit && simtime().absolute_tick(true) < target) {
            g_app.pump_one_frame();
        }
        return n;
    }
    for (int i = 0; i < n; ++i) {
        game.run_tick();
    }
    return n;
}
ANK_FUNCTION_1(__test_run_ticks);

// The draw half of a frame without game.update(): no tick and no per-frame anti_scum roll, so
// whatever changes in the saved state between two hashes was written by the drawing. Every
// animation timer fires, so each frame is one animation step regardless of wall-clock time, and
// the clock moves far enough for a running figure follow to take its snapshot every frame.
static void __test_draw_frames(int n) {
    n = std::clamp(n, 0, 240);
    static time_millis clock = 0;
    for (int i = 0; i < n && !g_app.quit; ++i) {
        clock = std::max<time_millis>(SDL_GetTicks(), clock + 1000);
        time_set_millis(clock);
        animation_timers().fire_all();
        game.frame_begin();
        frame_events().on_pre_present.run();
        platform_renderer_render();
        game.frame_end();
    }
}
ANK_FUNCTION_1(__test_draw_frames);

// Water animation advances from the renderer (widget_city), so the frame a tile shows depends on
// what was drawn, not on the simulation. Collapse each animation cycle onto its first frame.
static void state_hash_normalise_water(std::vector<uint8_t>& raw) {
    const int water_first = image_id_from_group(GROUP_TERRAIN_WATER);
    const int deepwater_first = image_id_from_group(GROUP_TERRAIN_DEEPWATER);
    // Without art the groups resolve to 0, which would collide with the map-edge markers 1..5.
    const bool has_water = water_first > 0;
    const bool has_deepwater = deepwater_first > 0;
    if (!has_water && !has_deepwater) {
        return;
    }

    const uint32_t water_last = water_first + 5;
    const uint32_t deepwater_last = deepwater_first + 89;
    for (size_t off = 0; off + sizeof(uint32_t) <= raw.size(); off += sizeof(uint32_t)) {
        uint32_t id;
        memcpy(&id, &raw[off], sizeof(id));
        if (has_water && id >= (uint32_t)water_first && id <= water_last) {
            id = water_first;
        } else if (has_deepwater && id >= (uint32_t)deepwater_first && id <= deepwater_last) {
            // deepwater steps +15 per frame over 90 ids: a cycle is a residue class mod 15
            id = deepwater_first + (id - deepwater_first) % 15;
        }
        memcpy(&raw[off], &id, sizeof(id));
    }
}

// Record 0 is the null building/figure that OG and we both use as scratch.
static void state_hash_zero_record0(std::vector<uint8_t>& raw, size_t record_size) {
    std::fill(raw.begin(), raw.begin() + std::min(record_size, raw.size()), 0);
}

static void state_hash_normalise(chunk_snapshot& chunk) {
    if (chunk.name == "image_grid") {
        state_hash_normalise_water(chunk.raw);
    } else if (chunk.name == "clouds") {
        // Cosmetic (Enhanced): the clouds move every drawn frame by design and nothing simulates on them.
        std::fill(chunk.raw.begin(), chunk.raw.end(), 0);
    } else if (chunk.name == "buildings") {
        state_hash_zero_record0(chunk.raw, 264);
    } else if (chunk.name == "figures") {
        state_hash_zero_record0(chunk.raw, 388);
    }
}

static pcstr __test_state_hash() {
    static std::string result;
    result.clear();

    chunk_snapshots chunks;
    if (!g_chunk_io.write_to_memory(FILE_FORMAT_SAVE_FILE_EXT, save_data_version(), file_schema, chunks)) {
        logs::error("[state-hash] write_to_memory failed");
        return result.c_str();
    }

    std::vector<uint32_t> crcs;
    std::string entries;
    crcs.reserve(chunks.size());
    for (chunk_snapshot& chunk : chunks) {
        state_hash_normalise(chunk);

        const uint32_t crc = crc32(chunk.raw.data(), (uint32_t)chunk.raw.size());
        crcs.push_back(crc);
        logs::info("[state-hash] %s %08x", chunk.name.c_str(), crc);

        char hex[16];
        snprintf(hex, sizeof(hex), "%08x", crc);
        entries += ";" + chunk.name + "=" + hex;
    }

    const uint32_t total = crc32(crcs.data(), (uint32_t)(crcs.size() * sizeof(uint32_t)));
    logs::info("[state-hash] total %08x chunks=%d", total, (int)chunks.size());

    char hex[16];
    snprintf(hex, sizeof(hex), "%08x", total);
    result = std::string("total=") + hex + entries;
    return result.c_str();
}

ANK_FUNCTION(__test_state_hash);

// Frame (1..N) of the building's first ticking sprite animation, 0 without one, -1 for an invalid building.
static int __test_building_sprite_frame(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return -1;
    }
    for (const auto& a : b->sprite_anims) {
        if (a.valid()) {
            return a.offset + a.current_frame();
        }
    }
    return 0;
}
ANK_FUNCTION_1(__test_building_sprite_frame);

static int __test_building_sprite_frame_of(int bid, int sprite_id) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return -1;
    }
    const animation_context* a = b->sprite_anim(sprite_id);
    return a ? a->offset + a->current_frame() : 0;
}
ANK_FUNCTION_2(__test_building_sprite_frame_of);

// Compares two chunk lists written through the same schema; logs every differing chunk and
// returns their names joined by ',' (empty when identical).
static std::string chunk_snapshots_diff(const chunk_snapshots& expected, const chunk_snapshots& actual, pcstr tag) {
    std::string diffs;
    auto add = [&diffs](const std::string& name) { diffs += diffs.empty() ? name : "," + name; };

    if (expected.size() != actual.size()) {
        logs::info("[roundtrip] %s chunk count %d != %d", tag, (int)expected.size(), (int)actual.size());
        add("chunk_count");
    }

    const size_t n = std::min(expected.size(), actual.size());
    for (size_t i = 0; i < n; ++i) {
        const chunk_snapshot& a = expected[i];
        const chunk_snapshot& b = actual[i];
        if (a.name != b.name) {
            logs::info("[roundtrip] %s chunk %d name %s != %s", tag, (int)i, a.name.c_str(), b.name.c_str());
            add(a.name);
            continue;
        }

        if (a.raw.size() != b.raw.size()) {
            logs::info("[roundtrip] %s diff %s size %d != %d", tag, a.name.c_str(), (int)a.raw.size(),
              (int)b.raw.size());
            add(a.name);
            continue;
        }

        // Record-array chunks: report "record.offset" instead of a flat offset.
        int record_size = 0;
        if (a.name == "buildings") {
            record_size = 264;
        } else if (a.name == "figures") {
            record_size = 388;
        }

        int count = 0;
        std::string samples;
        for (size_t off = 0; off < a.raw.size(); ++off) {
            if (a.raw[off] != b.raw[off]) {
                if (count < 12) {
                    char buf[48];
                    if (record_size > 0) {
                        const int rec = (int)(off / record_size);
                        const int type
                          = a.name == "buildings" ? (int)building_get(rec)->type : (int)figure_get(rec)->type;
                        snprintf(buf, sizeof(buf), " %d(t%d).%d:%02x->%02x", rec, type, (int)(off % record_size),
                          a.raw[off], b.raw[off]);
                    } else {
                        snprintf(buf, sizeof(buf), " %d:%02x->%02x", (int)off, a.raw[off], b.raw[off]);
                    }
                    samples += buf;
                }
                ++count;
            }
        }

        if (count > 0) {
            logs::info("[roundtrip] %s diff %s size=%d bytes=%d%s", tag, a.name.c_str(), (int)a.raw.size(), count,
              samples.c_str());
            add(a.name);
        }
    }

    return diffs;
}

// Our save -> load -> our save again; returns the chunks that changed, "" when none, "error:..." on failure.
static std::string save_roundtrip(pcstr filename, bool via_file) {
    chunk_snapshots before;
    if (!g_chunk_io.write_to_memory(FILE_FORMAT_SAVE_FILE_EXT, save_data_version(), file_schema, before)) {
        return "error:write_before";
    }

    if (via_file) {
        if (!GamestateIO::write_savegame(filename)) {
            return "error:write_file";
        }
        const bool loaded = GamestateIO::load_savegame(filename);
        GamestateIO::delete_savegame(filename);
        if (!loaded) {
            return "error:load_file";
        }
    } else {
        std::vector<uint8_t> bytes;
        if (!GamestateIO::write_savegame_memory(bytes)) {
            return "error:write_memory";
        }
        if (!GamestateIO::load_savegame_memory(bytes, filename)) {
            return "error:load_memory";
        }
    }

    chunk_snapshots after;
    if (!g_chunk_io.write_to_memory(FILE_FORMAT_SAVE_FILE_EXT, save_data_version(), file_schema, after)) {
        return "error:write_after";
    }

    // Route counters (junk8 bytes 12..27): loading routes the kingdom-access check, and OG counts
    // that route too (game_file.c:755), so a load always bumps them.
    for (chunk_snapshots* snap : {&before, &after}) {
        for (chunk_snapshot& chunk : *snap) {
            if (chunk.name == "junk8" && chunk.raw.size() >= 28) {
                std::fill(chunk.raw.begin() + 12, chunk.raw.begin() + 28, 0);
            }
        }
    }

    return chunk_snapshots_diff(before, after, filename);
}

// The "Yes" of the save-mods popup, which tests never show.
static bool __test_mods_apply_saved() {
    return mods_manager().apply_saved_mods();
}
ANK_FUNCTION(__test_mods_apply_saved);

static pcstr __test_save_roundtrip(pcstr filename) {
    static std::string result;
    result = save_roundtrip(filename, false);
    return result.c_str();
}
ANK_FUNCTION_1(__test_save_roundtrip);

static pcstr __test_save_roundtrip_file(pcstr filename) {
    static std::string result;
    result = save_roundtrip(filename, true);
    return result.c_str();
}
ANK_FUNCTION_1(__test_save_roundtrip_file);

static std::map<std::string, std::vector<uint8_t>> g_memory_saves;

void test_drop_memory_saves() {
    g_memory_saves.clear();
}

static bool __test_save_memory(pcstr name) {
    std::vector<uint8_t> bytes;
    if (!GamestateIO::write_savegame_memory(bytes)) {
        return false;
    }
    g_memory_saves[name ? name : ""] = std::move(bytes);
    return true;
}
ANK_FUNCTION_1(__test_save_memory);

static bool __test_load_memory(pcstr name) {
    const auto it = g_memory_saves.find(name ? name : "");
    if (it == g_memory_saves.end()) {
        logs::error("[test] no memory save %s", name ? name : "");
        return false;
    }
    return GamestateIO::load_savegame_memory(it->second, name);
}
ANK_FUNCTION_1(__test_load_memory);

static bool __test_drop_memory_save(pcstr name) {
    return g_memory_saves.erase(name ? name : "") > 0;
}
ANK_FUNCTION_1(__test_drop_memory_save);

// Cosmetic code (random_int: music, clouds) still draws from libc rand(); a test that compares two
// runs must start both from the same libc state.
static void __test_libc_srand(int seed) {
    srand((unsigned)seed);
}
ANK_FUNCTION_1(__test_libc_srand);

// Keeps the serialized state, normalised as __test_state_hash does; __test_state_diff logs
// every byte that changed since (by chunk and, for buildings/figures, by record) and returns the
// differing chunk names joined by ','.
static chunk_snapshots g_state_mark;

static bool state_snapshot_drawn(chunk_snapshots& out) {
    if (!g_chunk_io.write_to_memory(FILE_FORMAT_SAVE_FILE_EXT, save_data_version(), file_schema, out)) {
        return false;
    }
    for (chunk_snapshot& chunk : out) {
        state_hash_normalise(chunk);
    }
    return true;
}

static pcstr __test_state_digest() {
    static bstring32 result;
    result.clear();

    chunk_snapshots chunks;
    if (!state_snapshot_drawn(chunks)) {
        logs::error("[state-digest] write_to_memory failed");
        return result.c_str();
    }

    std::vector<uint32_t> crcs;
    crcs.reserve(chunks.size());
    for (const chunk_snapshot& chunk : chunks) {
        crcs.push_back(crc32(chunk.raw.data(), (uint32_t)chunk.raw.size()));
    }
    result.printf("%08x", crc32(crcs.data(), (uint32_t)(crcs.size() * sizeof(uint32_t))));
    return result.c_str();
}
ANK_FUNCTION(__test_state_digest);

static bool __test_state_mark() {
    return state_snapshot_drawn(g_state_mark);
}
ANK_FUNCTION(__test_state_mark);

static pcstr __test_state_diff(pcstr tag) {
    static std::string result;
    chunk_snapshots now;
    if (!state_snapshot_drawn(now)) {
        result = "write_failed";
        return result.c_str();
    }
    result = chunk_snapshots_diff(g_state_mark, now, tag);
    return result.c_str();
}
ANK_FUNCTION_1(__test_state_diff);

static bool __test_popup_dialog_is_open() {
    return popup_dialog::is_open();
}
ANK_FUNCTION(__test_popup_dialog_is_open);

static xstring __test_js_global_string(pcstr name) {
    js_State* J = js_vm_state();
    js_getglobal(J, name);
    const xstring value = J->isstring(-1) ? js_toxstring(J, -1) : xstring();
    js_pop(J, 1);
    return value;
}
ANK_FUNCTION_1(__test_js_global_string);

static pcstr __test_buffer_roundtrip_i64(pcstr decimal) {
    static bstring64 out;
    const int64_t value = std::strtoll(decimal ? decimal : "0", nullptr, 10);
    buffer buf(sizeof(int64_t) * 2);
    buf.write_i64(value);
    buf.write_u64((uint64_t)value);
    buf.reset_offset();
    const int64_t signed_back = buf.read_i64();
    const uint64_t unsigned_back = buf.read_u64();
    out.printf("%lld/%llu", (long long)signed_back, (unsigned long long)unsigned_back);
    return out.c_str();
}
ANK_FUNCTION_1(__test_buffer_roundtrip_i64);
