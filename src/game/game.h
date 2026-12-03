#pragma once

#include "graphics/painter.h"
#include "overlays/city_overlay_fwd.h"
#include "core/xstring.h"
#include "core/threading.h"
#include "game/simulation.h"
#include "game/game_events.h"
#include "core/system_time.h"
#include "core/xfunction.h"
#include "core/frame_hooks.h"

enum game_option {
    game_opt_none = 0 << 0,
    game_opt_sound = 1 << 1,
};

using game_opts = uint32_t;

bool game_init(game_opts opts);

bool game_init_editor();

void game_reload_language();

void game_exit_editor();

struct fps_data_t {
    int frame_count;
    int last_fps;
    uint32_t last_update_time;
};

struct game_t {
    using serial_event_t = xfunction<void()>;
    using frame_phase_ms_handler_t = xfunction<void(double game_update_ms, double draw_ms)>;

    uint32_t frame = 0;

    fps_data_t fps = {0, 0, 0};

    void reload_objects();

    void update();
    void update_tick(int simtick);

    void shutdown();
    bool check_valid();

    void exit();

    void frame_begin();
    void frame_end();

    void init_state();
    void start_session();

    void city_sounds_frame_begin();
    void before_start_simulation();
    void handle_input_frame();

    void reload_language();

    threading::thread_pool mtrpc;
    threading::thread_pool mt;

    frame_hooks<serial_event_t, 16> on_frame_end;
    frame_hooks<serial_event_t, 8> on_pre_present;
    frame_hooks<serial_event_t, 8> on_serial_part;
    frame_hooks<frame_phase_ms_handler_t, 8> on_frame_phase_ms;
    frame_hooks<serial_event_t, 8> on_debug_ui_draw;

    ::painter painter();

private:
    int elapsed_ticks();

    time_millis last_update = 0;
};

extern game_t game;
