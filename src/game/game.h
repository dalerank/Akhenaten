#pragma once

#include "graphics/painter.h"
#include "overlays/city_overlay_fwd.h"
#include "core/xstring.h"
#include "game/simulation.h"
#include "game/game_events.h"
#include "core/system_time.h"

enum game_option {
    game_opt_none = 0 << 0,
    game_opt_sound = 1 << 1,
};

using game_opts = uint32_t;

bool game_init(game_opts opts);

bool game_init_editor();

void game_reload_language();

void game_exit_editor();

struct game_t {
    uint32_t frame = 0;

    void update();
    void update_tick(int simtick);

    void shutdown();
    bool check_valid();

    void exit();

    void frame_begin();
    void frame_end();

    void city_sounds_frame_begin();
    void handle_input_frame();

    void reload_language();

    ::painter painter();

private:
    int elapsed_ticks();

    time_millis last_update = 0;
};

extern game_t game;
