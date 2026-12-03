#pragma once

#include "core/system_time.h"

#include <cstdint>

class animation_timers_t {
public:
    bool enabled = false;
    // A second city draw in the same frame (figure snapshot) shows the scene but must not step
    // animations or count sound views again.
    bool redraw_read_only = false;

    void init();
    void update();
    void fire_all();
    bool should_advance(uint32_t speed) const;

private:
    struct slot {
        time_millis last_update = 0;
        bool should_update = false;
    };

    enum { MAX_TIMERS = 51 };

    slot timers[MAX_TIMERS];
};

animation_timers_t& animation_timers();
