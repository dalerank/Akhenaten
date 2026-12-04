#pragma once

struct game_pace_t {
    bool paused = false;
    bool pause_allow = false;
    bool time_runs = false;
    int tick_timer_ms = 37;
};

game_pace_t& game_pace();
