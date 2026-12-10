#include "app/game.h"
#include "game/game_events.h"
#include "game/session.h"
#include "core/frame_hooks.h"
#include "core/thread_pools.h"
#include "game/animation_timers.h"
#include "game/game_pace.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "core/locale.h"
#include "dev/debug.h"
#include "sound/sound_music.h"
#include "core/draw_phase.h"

#include "app/video_capture_module.h"
#include "building/construction/build_planner.h"
#include "city/building_index.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "core/random.h"
#include "core/profiler.h"
#include "core/log.h"
#include "editor/editor.h"
#include "game/file_editor.h"
#include "graphics/image.h"
#include "graphics/imagepak_holder.h"
#include "graphics/video.h"
#include "graphics/window.h"
#include "input/scroll.h"
#include "input/mouse.h"
#include "input/touch.h"
#include "game/game_config.h"
#include "input/hotkey_bindings.h"
#include "io/gamefiles/lang.h"
#include "core/vfs/vfs.h"
#include "platform/arguments.h"
#include "platform/platform.h"
#include "game/mission.h"
#include "scenario/scenario.h"
#include "sound/sound_city.h"
#include "sound/sound.h"
#include "window/intro_video.h"
#include "window/window_city.h"
#include "window/editor/window_editor.h"
#include "window/autoconfig_window.h"
#include "input/hotkey.h"
#include "graphics/view/view.h"
#include "graphics/render_device.h"
#include "content/mods.h"

game_t game;

declare_console_ref_int16(gameyear, simtime().year);
declare_console_ref_uint8(gamemonth, simtime().month);

declare_console_command_p(nextyear) {
    simtime().advance_year();
    g_simulation.advance_year();
}

void game_t::reload_language() {
    locale_determine_language();
}

void game_t::frame_end() {
    animation_timers().enabled = true;

    frame_events().on_frame_end.run_queued();
}

int game_t::elapsed_ticks() {
    if (game_pace().paused || !city_has_loaded) {
        return 0;
    }

    int game_speed_index = 0;
    int ticks_per_frame = 1;
    if (game_pace().time_runs || game_pace().pause_allow) {
        game_speed_index = (100 - game_features::gameopt_game_speed.to_int()) / 10;
        if (game_speed_index >= 10) {
            return 0;
        } else if (game_speed_index < 0) {
            ticks_per_frame = game_features::gameopt_game_speed.to_int() / 100;
            game_speed_index = 0;
        }
    } else {
        return 0;
    }

    if (city_planner().in_progress && game_features::gameplay_pause_sim_while_building.to_bool()) {
        return 0;
    }

    if (scroll_state().blocks_sim_ticks()) {
        return 0;
    }

    time_millis now = time_get_millis();
    time_millis diff = now - last_update;
    if (diff < game_pace().tick_timer_ms) {
        return 0;
    }

    last_update = now;
    return ticks_per_frame;
}

bool game_t::check_valid() {
    vfs::content_cache_paths();

    vfs::path log_directory = vfs::platform_file_manager_get_base_path();
    if (g_args.is_integral_tests()) {
        log_directory = platform.user_directory();
    }
    logs::switch_output(log_directory.c_str());
    locale_determine_language();
    anti_scum_set_clock_reseed(!g_args.is_integral_tests());

    game_features::load(g_args.features_profile(), g_args.get_game_config_cli_overrides());

    const auto game_speed = (int)calc_bound(game_features::gameopt_game_speed.to_int(), 10, 1000);
    game_features::gameopt_game_speed.set(game_speed);
    hotkey_bindings().load(); // hotkeys.conf
    scenario().init();
    random_init();

    game_pace().paused = false;
    game_pace().pause_allow = false;
    unsigned int n = g_args.get_thread_count();
    if (n == 0) {
        n = std::thread::hardware_concurrency();
    }
    threading::task_pool().reset(n);
    threading::rpc_pool().reset(n);

    return true;
}

bool game_init(game_opts opts) {
    // In the data dir, where saves and maps are read from, not in the working directory.
    auto data_folder = [](pcstr folder) {
        pcstr base = vfs::platform_file_manager_get_base_path();
        return (base && *base) ? vfs::path(base, "/", folder) : vfs::path(folder);
    };
    vfs::create_folders(vfs::content_path(vfs::save_folder().c_str()));
    const vfs::path user_maps = vfs::user_maps_folder();
    vfs::create_folders(user_maps.empty() ? data_folder(vfs::MAPS_FOLDER) : user_maps);

    images().load_all();

    mods_manager().init({g_args.get_mods_directory().c_str(), g_args.is_integral_tests()});
    mods_manager().load();
    mods_manager().remount();

    if (!!(opts & game_opt_sound)) {
        sound_manager().init();
    }

    game_session().init_state();
    camera().reset_orientation();

    if (g_args.is_editor()) {
        return game_init_editor();
    }

    if (g_args.no_logo()) {
        events::emit(event_show_main_menu{true});
    } else {
        if (!!game_features::gameui_show_intro_video && !g_args.no_intro()) {
            window_intro_video_show();
        } else {
            sound_music().play_intro();
            autoconfig_window::show("window_logo");
        }
    }

    return true;
}

bool game_init_editor() {
    locale_determine_language();

    game_file_editor_clear_data();
    game_file_editor_create_scenario(2);

    if (camera().sidebar_collapsed) {
        camera().toggle_sidebar();
    }

    editor_set_active(1);
    window_editor_map_show();
    return true;
}

void game_exit_editor() {
    locale_determine_language();

    editor_set_active(0);
    events::emit(event_show_main_menu{true});
}

void game_t::update_tick(int simtick) {
    OZZY_PROFILER_FUNCTION();
    if (editor_is_active()) {
        random_generate_next();  // update random to randomize native huts
        city_figures().update(); // just update the flag figures
        return;
    }

    static const bool guard_stub_records = g_args.is_integral_tests();
    if (guard_stub_records) {
        city_buildings().stub_records_guard_check("between ticks");
    }

    g_simulation.update_tick(simtick);

    if (guard_stub_records) {
        city_buildings().stub_records_guard_check("during tick");
        building_index().verify("during tick");
    }
}

void game_t::update() {
    OZZY_PROFILER_FUNCTION();
    animation_timers().update();

    int num_ticks = elapsed_ticks();
    for (int i = 0; i < num_ticks; i++) {
        update_tick(simtime().tick);
        // Above 100% speed one frame runs several ticks; handlers must see the tick that emitted the event.
        events::process();
    }

    if (g_window_manager.window_is("window_city")) {
        anti_scum_random_15bit();
    }

    events::emit(event_update_game_tick_timer{});
    events::process();
}

void game_t::frame_begin() {
    OZZY_PROFILER_FUNCTION();
    frame_events().frame++;
    camera().frame_begin();
    mouse::ref().begin_frame(touch_input());
    draw_phase::scope draw_scope;
    window_draw();
}

void game_t::city_sounds_frame_begin() {
    OZZY_PROFILER_FUNCTION();
    if (g_window_manager.current_window && g_window_manager.current_window->city_sounds) {
        sound_city().play(scroll_state().in_progress());
    }
}

void game_t::handle_input_frame() {
    OZZY_PROFILER_FUNCTION();
    frame_events().on_input.run();
    const mouse& m = mouse::get();
    const hotkeys* h = &hotkey_state();

    g_window_manager.handle_input(&m, h);

    mouse::ref().end_frame();
    touch_input().reset(false);
    g_window_manager.update_input_after();
}

void game_t::exit() {
    events::emit(event_game_exit_requested{});
    events::process();
    video_shutdown();
    game_features::save();
    sound_manager().shutdown();
}

void game_t::shutdown() {
    events::emit(event_video_capture_stop{});
    events::process();
}
