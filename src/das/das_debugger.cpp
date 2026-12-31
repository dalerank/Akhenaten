#include "das/das_debugger.h"

#include "cmrc/cmrc.hpp"
#include "core/log.h"
#include "daScript/simulate/aot_builtin.h"
#include "platform/arguments.h"

#include <iterator>

CMRC_DECLARE(akhenaten_das);

namespace das {
    void shutdownDebuggers();
}

namespace {
    constexpr const char* module_name = "debug";
    constexpr const char* module_file = "daslib/debug.das";
} // namespace

das_debugger_t& das_debugger() {
    static das_debugger_t instance;
    return instance;
}

bool das_debugger_t::available() {
    return cmrc::akhenaten_das::get_filesystem().is_file(module_file);
}

void das_debugger_t::set_arguments() {
    static char program[] = "akhenaten";
    static char port_argument[] = "--das-debug-port";
    port = std::to_string(g_args.get_das_debug_port());
    arguments[0] = program;
    arguments[1] = port_argument;
    arguments[2] = port.data();
    das::setCommandLineArguments((int)std::size(arguments), arguments);
}

void das_debugger_t::apply() {
    if (wanted == on || !available()) {
        return;
    }
    if (wanted && das::Module::require(module_name)) {
        logs::error("[das] the debugger can start after the scripts are reloaded without errors");
        wanted = false;
        return;
    }
    on = wanted;
    if (on) {
        set_arguments();
        logs::info("[das] the debugger is on, port %s", port.c_str());
    } else {
        das::shutdownDebuggers();
        das::shutdownDebugAgent();
        logs::info("[das] the debugger is off");
    }
}

void das_debugger_t::attach_to(das::CodeOfPolicies& policies, das::FileAccess& files) const {
    if (on) {
        policies.debugger = true;
        policies.no_global_variables = false;
        policies.no_global_heap = false;
        files.addExtraModule(module_name, das::getDasRoot() + "/" + module_file);
    }
}

void das_debugger_t::release() {
    if (!on) {
        delete das::Module::require(module_name);
    }
}
