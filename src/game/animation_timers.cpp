#include "game/animation_timers.h"

#include "game/simulation.h"

void animation_timers_t::init() {
    for (auto& timer : timers) {
        timer.last_update = 0;
        timer.should_update = false;
    }
}

void animation_timers_t::update() {
    time_millis now_millis = time_get_millis();
    for (auto& timer : timers) {
        timer.should_update = false;
    }

    unsigned int delay_millis = 0;
    for (auto& timer : timers) {
        if (now_millis - timer.last_update >= delay_millis) {
            timer.should_update = true;
            timer.last_update = now_millis;
        }
        delay_millis += 20;
    }
}

void animation_timers_t::fire_all() {
    for (auto& timer : timers) {
        timer.should_update = true;
    }
}

bool animation_timers_t::should_advance(uint32_t speed) const {
    if (!enabled || g_simulation.paused || redraw_read_only) {
        return false;
    }

    if (speed >= MAX_TIMERS) {
        return false;
    }

    return timers[speed].should_update;
}

animation_timers_t& animation_timers() {
    static animation_timers_t instance;
    return instance;
}
