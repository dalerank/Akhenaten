#pragma once

#include "daScript/daScript.h"

#include "core/xstring.h"
#include "das/das_program_cache.h"

#include <chrono>
#include <memory>
#include <set>
#include <string>
#include <vector>

using das_clock = std::chrono::steady_clock;

class das_script {
public:
    das_script();
    ~das_script();

    enum e_load_flags : uint32_t {
        LOAD_PERSISTENT_HEAP = 1 << 0,
        LOAD_CACHED = 1 << 1,
        LOAD_TEST = 1 << 2,
    };

    static inline int runtime_errors = 0;

    bool load(pcstr path, pcstr scripts_folder, uint32_t load_flags = 0);
    const std::string& load_error() const { return error; }
    das::Context& context() { return *ctx; }
    das::SimFunction* sim_function(const das::Function& fn);

    template <typename T>
    void foreach_function(T&& visit) {
        std::set<das::Module*> seen;
        auto visit_module = [&](das::Module* module) {
            if (module && seen.insert(module).second) {
                for (const das::FunctionPtr& fn : module->functions.each()) {
                    visit(*fn);
                }
            }
            return true;
        };
        group.foreach (visit_module, "*");
        visit_module(program->thisModule.get());
    }

    static std::vector<std::string> files_in(const std::string& folder, pcstr scripts_folder);

    static double ms_since(das_clock::time_point t0) {
        return std::chrono::duration<double, std::milli>(das_clock::now() - t0).count();
    }

private:
    void log_compile_output(das::TextWriter& tout);

    das::ModuleGroup group;
    das::smart_ptr<das::FileAccess> files;
    das_program_cache cache;
    das::ProgramPtr program;
    std::unique_ptr<das::Context> ctx;
    std::string error;
};
