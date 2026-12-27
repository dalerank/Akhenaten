#pragma once

#include "daScript/daScript.h"

#include "core/xstring.h"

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

    bool load(pcstr path, pcstr scripts_folder, bool persistent_heap = false);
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
    das::ProgramPtr program;
    std::unique_ptr<das::Context> ctx;
    std::string error;
};
