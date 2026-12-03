#pragma once

#include "graphics/painter.h"
#include "graphics/animation.h"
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

enum e_session_type {
    e_session_none = -1,
    e_session_mission = 0,
    e_session_save = 1,
    e_session_custom_map = 2
};

struct game_t {
    using serial_event_t = xfunction<void()>;
    using frame_phase_ms_handler_t = xfunction<void(double game_update_ms, double draw_ms)>;

    enum {
        MAX_ANIM_TIMERS = 51
    };

    bool animation = false;
    // A second city draw in the same frame (figure snapshot) shows the scene but must not step
    // animations or count sound views again.
    bool redraw_read_only = false;
    uint32_t frame = 0;

    struct {
        xstring last_loaded_mission;
        e_session_type last_loaded = e_session_none;
        bool active = false;
    } session;

    fps_data_t fps = {0, 0, 0};
    animation_timer animation_timers[MAX_ANIM_TIMERS];

    void animation_timers_init();
    void animation_timers_update();
    bool animation_should_advance(uint32_t speed);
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
