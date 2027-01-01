#include "das/das_profiler.h"

#include "app/capture_file.h"
#include "core/app_module.h"
#include "core/frame_hooks.h"
#include "core/log.h"
#include "core/script_native.h"
#include "core/vfs/vfs.h"

#include <algorithm>

namespace {
    constexpr size_t log_rows = 10;

    class das_profiler_agent : public das::DebugAgent {
    public:
        void onInstrumentFunction(das::Context*, das::SimFunction*, bool entering, uint64_t data) override {
            auto& function = *reinterpret_cast<das_profiler_t::function_t*>(data);
            if (entering) {
                das_profiler().enter(function);
            } else {
                das_profiler().leave(function);
            }
        }
        bool isCppOnlyAgent() const override { return true; }
    };

    das::DebugAgentInstance*& thread_agent() {
        return *das::daScriptEnvironment::g_threadLocalDebugAgent;
    }

    double milliseconds(std::chrono::nanoseconds time) {
        return std::chrono::duration<double, std::milli>(time).count();
    }
} // namespace

das_profiler_t& das_profiler() {
    static das_profiler_t* instance = new das_profiler_t;
    return *instance;
}

void das_profiler_t::attach(das::Context& ctx) {
    contexts.push_back(&ctx);
    if (on) {
        instrument(ctx);
    }
}

void das_profiler_t::detach(das::Context& ctx) {
    contexts.erase(std::remove(contexts.begin(), contexts.end(), &ctx), contexts.end());
}

void das_profiler_t::instrument(das::Context& ctx) {
    for (int i = 0; i < ctx.getTotalFunctions(); i++) {
        das::SimFunction* function = ctx.getFunction(i);
        if (!function->code) {
            continue;
        }
        function_t& record = functions[function->mangledNameHash];
        if (record.name.empty()) {
            const das::LineInfo& at = function->code->debugInfo;
            record.name = function->name;
            record.place = at.fileInfo ? at.fileInfo->name.c_str() + (":" + std::to_string(at.line)) : "";
        }
        ctx.instrumentFunction(function, true, reinterpret_cast<uint64_t>(&record), true);
    }
}

void das_profiler_t::install_agent() {
    if (!thread_agent() && !contexts.empty()) {
        das::installThreadLocalDebugAgent(agent, nullptr, contexts.front());
    }
}

void das_profiler_t::enter(function_t& function) {
    function.calls++;
    function.active++;
    calls.push_back({&function, steady_clock::now(), {}});
}

void das_profiler_t::leave(function_t& function) {
    const auto now = steady_clock::now();
    while (!calls.empty()) {
        const call_t call = calls.back();
        calls.pop_back();
        const std::chrono::nanoseconds time = now - call.begin;
        call.function->self += time - call.children;
        if (--call.function->active == 0) {
            call.function->total += time;
        }
        if (!calls.empty()) {
            calls.back().children += time;
        }
        if (call.function == &function) {
            return;
        }
    }
}

void das_profiler_t::start() {
    on = true;
    frames = 0;
    functions.clear();
    calls.clear();
    agent = das::make_smart<das_profiler_agent>();
    install_agent();
    for (das::Context* ctx : contexts) {
        instrument(*ctx);
    }
    begin = steady_clock::now();
    logs::info("[das] the profiler is on, its report is written when it is switched off");
    capture_file().notify("#das_profiler_started");
}

void das_profiler_t::stop() {
    const double seconds = std::chrono::duration<double>(steady_clock::now() - begin).count();
    on = false;
    for (das::Context* ctx : contexts) {
        ctx->instrumentFunction(nullptr, false, 0, true);
    }
    if (thread_agent() && thread_agent()->debugAgent == agent) {
        das::shutdownThreadLocalDebugAgent();
    }
    agent.reset();

    const capture_file report = capture_file::create("das-profile-%Y-%m-%d-%H-%M-%S.txt");
    if (!report.file) {
        report.notify("#das_profiler_failed");
        return;
    }
    write_report(report.file, seconds);
    vfs::file_close_os(report.file);
    logs::info("[das] the profiler is off, its report: %s", report.path.c_str());
    report.notify("#das_profiler_saved");
}

void das_profiler_t::write_report(FILE* file, double seconds) const {
    std::vector<const function_t*> rows;
    std::chrono::nanoseconds all{};
    for (const auto& [hash, function] : functions) {
        if (function.calls > 0) {
            rows.push_back(&function);
            all += function.self;
        }
    }
    std::sort(rows.begin(), rows.end(), [](const function_t* a, const function_t* b) { return a->self > b->self; });

    const double per_frame = 1.0 / double(std::max<int64_t>(frames, 1));
    char line[512];
    auto write = [&](bool log) {
        fprintf(file, "%s\n", line);
        if (log) {
            logs::info("[das] %s", line);
        }
    };
    snprintf(line, sizeof(line), "%.1f s, %lld frames, %.3f ms of das a frame (with the cost of the measuring)",
      seconds, (long long)frames, milliseconds(all) * per_frame);
    write(true);
    snprintf(line, sizeof(line), "%10s %7s %10s %10s %10s  %s", "self ms", "self %", "total ms", "calls", "us a call",
      "function (milliseconds and calls a frame)");
    write(true);
    for (size_t i = 0; i < rows.size(); i++) {
        const function_t& row = *rows[i];
        snprintf(line, sizeof(line), "%10.4f %7.2f %10.4f %10.1f %10.2f  %s  %s", milliseconds(row.self) * per_frame,
          100.0 * double(row.self.count()) / double(std::max<int64_t>(all.count(), 1)),
          milliseconds(row.total) * per_frame, double(row.calls) * per_frame,
          milliseconds(row.total) * 1000.0 / double(row.calls), row.name.c_str(), row.place.c_str());
        write(i < log_rows);
    }
}

void das_profiler_t::frame_end() {
    if (wanted != on) {
        if (wanted) {
            start();
        } else {
            stop();
        }
        return;
    }
    if (on) {
        frames++;
        for (const call_t& call : calls) {
            call.function->active = 0;
        }
        calls.clear();
        install_agent();
    }
}

void das_profiler_t::shutdown() {
    request(false);
    frame_end();
}

static bool __game_das_profiler() {
    return das_profiler().is_on();
}
ANK_FUNCTION(__game_das_profiler)

static void __game_set_das_profiler(bool v) {
    das_profiler().request(v);
}
ANK_FUNCTION(__game_set_das_profiler)

void ANK_REGISTER_APPLICATION_MODULE(register_das_profiler_module) {
    frame_events().on_serial_part.add([] { das_profiler().frame_end(); });
}
