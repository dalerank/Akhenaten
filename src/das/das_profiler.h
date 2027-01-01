#pragma once

#include "daScript/daScript.h"

#include <chrono>
#include <cstdint>
#include <cstdio>
#include <string>
#include <unordered_map>
#include <vector>

class das_profiler_t {
public:
    struct function_t {
        std::string name;
        std::string place;
        int64_t calls = 0;
        int active = 0;
        std::chrono::nanoseconds self{};
        std::chrono::nanoseconds total{};
    };

    bool is_on() const { return wanted; }
    void request(bool enabled) { wanted = enabled; }
    void frame_end();
    void shutdown();

    void attach(das::Context& ctx);
    void detach(das::Context& ctx);

    void enter(function_t& function);
    void leave(function_t& function);

private:
    using steady_clock = std::chrono::steady_clock;

    struct call_t {
        function_t* function;
        steady_clock::time_point begin;
        std::chrono::nanoseconds children;
    };

    void start();
    void stop();
    void install_agent();
    void instrument(das::Context& ctx);
    void write_report(FILE* file, double seconds) const;

    bool on = false;
    bool wanted = false;
    int64_t frames = 0;
    steady_clock::time_point begin;
    das::DebugAgentPtr agent;
    std::vector<das::Context*> contexts;
    std::unordered_map<uint64_t, function_t> functions;
    std::vector<call_t> calls;
};

das_profiler_t& das_profiler();
