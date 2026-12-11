#pragma once

#include "core/hvector.h"
#include "core/xfunction.h"

#include <cstdint>
#include <mutex>

template <typename Fn, size_t N>
class frame_hooks {
public:
    void add(Fn fn) {
        std::lock_guard<std::mutex> lock(_mutex);
        _handlers.push_back(std::move(fn));
    }

    template <typename... Args>
    void run(const Args&... args) {
        std::lock_guard<std::mutex> lock(_mutex);
        for (auto& handler : _handlers) {
            handler(args...);
        }
    }

    void run_queued() {
        // A callback may queue the next frame. This mutex is not recursive, and clearing
        // after the loop would drop that event.
        hvector<Fn, N> batch;
        {
            std::lock_guard<std::mutex> lock(_mutex);
            for (auto& handler : _handlers) {
                batch.push_back(std::move(handler));
            }
            _handlers.clear();
        }
        for (auto& handler : batch) {
            handler();
        }
    }

private:
    std::mutex _mutex;
    hvector<Fn, N> _handlers;
};

struct frame_events_t {
    using serial_event_t = xfunction<void()>;
    using frame_phase_ms_handler_t = xfunction<void(double game_update_ms, double draw_ms)>;

    frame_hooks<serial_event_t, 16> on_frame_end;
    frame_hooks<serial_event_t, 8> on_frame_begin;
    frame_hooks<serial_event_t, 8> on_input;
    frame_hooks<serial_event_t, 8> on_ui_frame_begin;
    frame_hooks<serial_event_t, 8> on_pre_present;
    frame_hooks<serial_event_t, 8> on_serial_part;
    frame_hooks<frame_phase_ms_handler_t, 8> on_frame_phase_ms;
    frame_hooks<serial_event_t, 8> on_debug_ui_draw;
    frame_hooks<serial_event_t, 8> on_sim_tick;

    uint32_t frame = 0;
};

frame_events_t& frame_events();
