#pragma once

#include "core/core.h"

#include <chrono>
#include <string>

namespace das {
    class Context;
    struct LineInfo;
} // namespace das
class das_script;

struct das_tests_t {
    static constexpr const char* natives_module = "engine_test_natives";
    static constexpr const char* game_calls_module = "game_calls";

    static bool is_test(pcstr file);
    static bool is_test_module(pcstr module);

    void bind_game_calls(das_script& game);

    std::string run(pcstr file, int time_limit_sec);
    std::string verdict() const;
    int checks() const { return passed + failed; }

    bool pass_check();
    bool fail_check(pcstr what, das::Context& ctx, const das::LineInfo& at);
    void check_time(das::Context& ctx, const das::LineInfo& at) const;

private:
    std::string name;
    std::string first_failure;
    int passed = 0;
    int failed = 0;
    int game_errors = 0;
    int time_limit = 0;
    std::chrono::steady_clock::time_point deadline;
};

das_tests_t& das_tests();
