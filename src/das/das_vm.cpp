#include "daScript/daScript.h"
#include "daScript/simulate/fs_file_info.h"

#include "das/das_vm.h"

#include "cmrc/cmrc.hpp"
#include "core/log.h"

#include <chrono>
#include <string>

CMRC_DECLARE(akhenaten_das);

DECLARE_MODULE(Module_Akhenaten);

namespace {

    constexpr const char* embedded_das_root = "das_embedded";

    class das_embedded_fs : public das::AnyFileSystem {
    public:
        das::FileInfo* tryOpenFile(const das::string& file_name) override {
            const std::string prefix = std::string(das::getDasRoot().c_str()) + "/";
            if (file_name.compare(0, prefix.size(), prefix) != 0) {
                return nullptr;
            }
            const std::string path(file_name.c_str() + prefix.size());
            auto fs = cmrc::akhenaten_das::get_filesystem();
            if (!fs.is_file(path)) {
                return nullptr;
            }
            const cmrc::file file = fs.open(path);
            return new das::TextFileInfo(file.begin(), (uint32_t)file.size(), false);
        }
    };

    class das_file_access : public das::FsFileAccess {
    public:
        das_file_access() { addFileSystem(new das_embedded_fs(), true, false); }
    };

    class das_log_context : public das::Context {
    public:
        explicit das_log_context(uint32_t stack_size) : das::Context(stack_size) {}

        void to_out(const das::LineInfo*, int level, const char* message) override {
            log_lines(level >= das::LogLevel::error, message);
        }

        void to_err(const das::LineInfo*, const char* message) override { log_lines(true, message); }

        static void log_lines(bool error, const char* text) {
            std::string all = text ? text : "";
            size_t start = 0;
            while (start < all.size()) {
                size_t end = all.find('\n', start);
                if (end == std::string::npos) {
                    end = all.size();
                }
                const std::string line = all.substr(start, end - start);
                if (!line.empty()) {
                    if (error) {
                        logs::error("[das] %s", line.c_str());
                    } else {
                        logs::info("[das] %s", line.c_str());
                    }
                }
                start = end + 1;
            }
        }
    };

    struct das_session {
        using clock = std::chrono::steady_clock;

        static double ms_since(clock::time_point t0) {
            return std::chrono::duration<double, std::milli>(clock::now() - t0).count();
        }

        static void log_compile_output(das::TextWriter& tout, das::ProgramPtr& program) {
            for (auto& err : program->errors) {
                tout << das::reportError(err.at, err.what, err.extra, err.fixme, err.cerr);
            }
            das_log_context::log_lines(true, tout.str().c_str());
        }

        static bool returns_int(const das::SimFunction* fn) {
            return fn->debugInfo && fn->debugInfo->count == 0 && fn->debugInfo->result
                   && fn->debugInfo->result->type == das::Type::tInt;
        }

        static int run(pcstr path) {
            das::TextWriter tout;
            das::ModuleGroup group;
            auto file_access = das::make_smart<das_file_access>();
            das::CodeOfPolicies policies;
            policies.version_2_syntax = true;

            auto t0 = clock::now();
            das::ProgramPtr program = das::compileDaScript(path, file_access, tout, group, policies);
            const double compile_ms = ms_since(t0);
            if (program->failed()) {
                logs::error("[das] compile failed: %s", path);
                log_compile_output(tout, program);
                return 1;
            }

            das_log_context ctx(program->getContextStackSize());
            t0 = clock::now();
            if (!program->simulate(ctx, tout)) {
                logs::error("[das] simulate failed: %s", path);
                log_compile_output(tout, program);
                return 1;
            }
            logs::info("[das] compiled %s in %.1f ms, simulated in %.1f ms", path, compile_ms, ms_since(t0));

            das::SimFunction* fn_main = ctx.findFunction("main");
            if (!fn_main || !returns_int(fn_main)) {
                logs::error("[das] %s must export def main() : int", path);
                return 1;
            }

            t0 = clock::now();
            const vec4f result = ctx.evalWithCatch(fn_main, nullptr);
            if (const char* ex = ctx.getException()) {
                logs::error("[das] main: %s", ex);
                return 1;
            }
            const int rc = das::cast<int32_t>::to(result);
            logs::info("[das] main returned %d in %.2f ms", rc, ms_since(t0));
            return rc;
        }
    };

} // namespace

das_vm_t& das_vm() {
    static das_vm_t inst;
    return inst;
}

int das_vm_t::run_file(pcstr path) {
    NEED_ALL_DEFAULT_MODULES;
    NEED_MODULE(Module_JobQue);
    NEED_MODULE(Module_Akhenaten);
    das::Module::Initialize();
    das::setDasRoot(embedded_das_root);
    logs::info("[das] daScript runtime initialized, root %s", das::getDasRoot().c_str());

    const int rc = das_session::run(path);

    das::Module::Shutdown();
    logs::info("[das] %s finished, rc=%d", path, rc);
    return rc;
}
