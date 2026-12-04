#pragma once

#include "core/xstring.h"

enum e_session_type { e_session_none = -1, e_session_mission = 0, e_session_save = 1, e_session_custom_map = 2 };

struct game_session_t {
    xstring last_loaded_mission;
    e_session_type last_loaded = e_session_none;
    bool active = false;

    void start();
    void init_state();
    void before_start_simulation();
    void reload_objects();
};

game_session_t& game_session();
