#pragma once

#include "core/hvector.h"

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
