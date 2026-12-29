#include "daScript/daScript.h"

#include "das/das_script.h"
#include "das/das_test.h"
#include "das/das_vm.h"

#include "core/log.h"

#include <cstring>
#include <sstream>

namespace {

    struct test_line_finder : das::StackWalker {
        explicit test_line_finder(const das::LineInfo& at) { visit(at); }

        bool canWalkArguments() override { return false; }
        bool canWalkVariables() override { return false; }
        void onCallAt(das::Prologue*, das::FuncInfo*, das::LineInfo* at) override { visit(*at); }

        void visit(const das::LineInfo& at) {
            if (found.empty() && at.fileInfo && !strstr(at.fileInfo->name.c_str(), "/das/")) {
                found = std::string(at.fileInfo->name.c_str()) + ":" + std::to_string(at.line);
            }
        }

        std::string found;
    };

} // namespace

das_tests_t& das_tests() {
    static das_tests_t inst;
    return inst;
}

bool das_tests_t::is_test(pcstr file) {
    const char* dot = strrchr(file, '.');
    return dot && !strcmp(dot, ".das");
}

bool das_tests_t::is_test_module(pcstr module) {
    return !strcmp(module, natives_module) || !strcmp(module, game_calls_module);
}

std::string das_tests_t::run(pcstr file, int time_limit_sec) {
    name = file;
    first_failure.clear();
    passed = 0;
    failed = 0;
    time_limit = time_limit_sec;

    das_script script;
    if (!das_vm().load_test(file, script)) {
        std::istringstream error(script.load_error());
        std::string what;
        std::string where;
        std::getline(error, what);
        std::getline(error, where);
        logs::error("[test:%s] FAIL: does not compile", file);
        return "das compile error: " + what + " at " + where;
    }

    das::Context& ctx = script.context();
    das::SimFunction* run_test = ctx.findFunction("run_test");
    const das::FuncInfo* info = run_test ? run_test->debugInfo : nullptr;
    if (!info || info->count != 0) {
        logs::error("[test:%s] FAIL: missing [export] function run_test()", file);
        return "missing [export] function run_test()";
    }

    game_errors = das_script::runtime_errors;
    deadline = das_clock::now() + std::chrono::seconds(time_limit);
    ctx.evalWithCatch(run_test, nullptr);
    if (const char* exception = ctx.getException()) {
        std::string reason = exception;
        reason.erase(reason.find_last_not_of('\n') + 1);
        reason += std::string(" at ") + ctx.exceptionAt.describe().c_str();
        logs::error("[test:%s] FAIL: %s", file, reason.c_str());
        ctx.clearException();
        return reason;
    }
    game_errors = das_script::runtime_errors - game_errors;
    return {};
}

std::string das_tests_t::verdict() const {
    if (failed > 0) {
        return first_failure + (failed > 1 ? " (and " + std::to_string(failed - 1) + " more)" : "");
    }
    if (passed == 0) {
        logs::error("[test:%s] FAIL: no check was executed", name.c_str());
        return "no check was executed";
    }
    if (game_errors > 0) {
        logs::error("[test:%s] FAIL: %d das error(s) in the game's scripts, see [das]", name.c_str(), game_errors);
        return "das error in the game's scripts";
    }
    return {};
}

bool das_tests_t::pass_check() {
    passed++;
    return true;
}

bool das_tests_t::fail_check(pcstr what, das::Context& ctx, const das::LineInfo& at) {
    test_line_finder finder(at);
    das::dapiStackWalk(&finder, ctx, at);
    const std::string text = finder.found + ": " + (what ? what : "");
    logs::error("[test:%s] FAIL: %s", name.c_str(), text.c_str());
    if (failed++ == 0) {
        first_failure = text;
    }
    return false;
}

void das_tests_t::check_time(das::Context& ctx, const das::LineInfo& at) const {
    if (das_clock::now() > deadline) {
        ctx.throw_error_at(at, "timeout after %d s", time_limit);
    }
}
