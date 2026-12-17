#include "daScript/daScript.h"
#include "daScript/simulate/fs_file_info.h"

#include "das/das_vm.h"

#include "cmrc/cmrc.hpp"
#include "core/log.h"
#include "figure/figure.h"

#include <array>
#include <chrono>
#include <string>

CMRC_DECLARE(akhenaten_das);
CMRC_DECLARE(akhenaten_das_scripts);

DECLARE_MODULE(Module_Akhenaten);

namespace {

    constexpr const char* embedded_das_root = "das_embedded";
    constexpr const char* game_scripts_root = "das_scripts/";
    constexpr const char* game_main_file = "das_scripts/main.das";

    using das_clock = std::chrono::steady_clock;

    class das_embedded_fs : public das::AnyFileSystem {
    public:
        das_embedded_fs(std::string path_prefix, cmrc::embedded_filesystem files)
          : prefix(std::move(path_prefix)), embedded(files) {}

        das::FileInfo* tryOpenFile(const das::string& file_name) override {
            if (file_name.compare(0, prefix.size(), prefix.c_str()) != 0) {
                return nullptr;
            }
            const std::string path(file_name.c_str() + prefix.size());
            if (!embedded.is_file(path)) {
                return nullptr;
            }
            const cmrc::file file = embedded.open(path);
            return new das::TextFileInfo(file.begin(), (uint32_t)file.size(), false);
        }

    private:
        std::string prefix;
        cmrc::embedded_filesystem embedded;
    };

    class das_folder_fs : public das::FsFileSystem {
    public:
        explicit das_folder_fs(std::string scripts_folder) : folder(std::move(scripts_folder)) {}

        das::FileInfo* tryOpenFile(const das::string& file_name) override {
            const std::string prefix = game_scripts_root;
            if (file_name.compare(0, prefix.size(), prefix.c_str()) != 0) {
                return nullptr;
            }
            const std::string path = folder + "/das/" + (file_name.c_str() + prefix.size());
            return das::FsFileSystem::tryOpenFile(path.c_str());
        }

    private:
        std::string folder;
    };

    class das_file_access : public das::FsFileAccess {
    public:
        explicit das_file_access(pcstr scripts_folder) {
            addFileSystem(new das_embedded_fs(game_scripts_root, cmrc::akhenaten_das_scripts::get_filesystem()), true,
              false);
            if (scripts_folder && *scripts_folder) {
                addFileSystem(new das_folder_fs(scripts_folder), true, false);
            }
            addFileSystem(new das_embedded_fs(daslib_prefix(), cmrc::akhenaten_das::get_filesystem()), true, false);
        }

        bool isOptionAllowed(const das::string& option, const das::string& from) const override {
            const std::string prefix = daslib_prefix();
            if (from.compare(0, prefix.size(), prefix.c_str()) == 0) {
                return true;
            }
            return option != "persistent_heap" && option != "no_global_heap" && option != "no_global_variables"
                   && option != "no_global_variables_at_all";
        }

    private:
        static std::string daslib_prefix() { return std::string(das::getDasRoot().c_str()) + "/"; }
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

    class das_script {
    public:
        bool load(pcstr path, pcstr scripts_folder) {
            das::TextWriter tout;
            das::CodeOfPolicies policies;
            policies.no_global_variables = true;
            policies.no_global_heap = true;

            auto t0 = das_clock::now();
            files = das::make_smart<das_file_access>(scripts_folder);
            program = das::compileDaScript(path, files, tout, group, policies);
            const double compile_ms = ms_since(t0);
            if (program->failed()) {
                logs::error("[das] compile failed: %s", path);
                log_compile_output(tout);
                return false;
            }

            t0 = das_clock::now();
            ctx = std::make_unique<das_log_context>(program->getContextStackSize());
            if (!program->simulate(*ctx, tout)) {
                logs::error("[das] simulate failed: %s", path);
                log_compile_output(tout);
                return false;
            }
            logs::info("[das] compiled %s in %.1f ms, simulated in %.1f ms", path, compile_ms, ms_since(t0));
            return true;
        }

        das::Context& context() { return *ctx; }

        static double ms_since(das_clock::time_point t0) {
            return std::chrono::duration<double, std::milli>(das_clock::now() - t0).count();
        }

    private:
        void log_compile_output(das::TextWriter& tout) {
            for (auto& err : program->errors) {
                tout << das::reportError(err.at, err.what, err.extra, err.fixme, err.cerr);
            }
            das_log_context::log_lines(true, tout.str().c_str());
        }

        das::ModuleGroup group;
        das::smart_ptr<das_file_access> files;
        das::ProgramPtr program;
        std::unique_ptr<das_log_context> ctx;
    };

} // namespace

struct das_game_t {
    struct hook_t {
        das::SimFunction* function = nullptr;
        bool failed = false;
    };
    using type_hooks_t = std::array<hook_t, DAS_FIGURE_HOOKS>;

    das_script script;
    std::array<type_hooks_t, FIGURE_MAX> figure_hooks;
    int depth = 0;
    bool loaded = false;

    void load(pcstr scripts_folder) {
        loaded = script.load(game_main_file, scripts_folder);
        if (loaded) {
            bind_figure_hooks();
        }
    }

    struct hook_spec {
        pcstr name;
        int int_args;
    };

    void bind_figure_hooks() {
        static constexpr std::array<hook_spec, DAS_FIGURE_HOOKS> specs = {{
          {"create", 0},
          {"post_load", 0},
          {"action", 0},
          {"animation", 0},
          {"image", 0},
          {"acquire_attack", 0},
          {"herd_moved", 0},
          {"herd_rest", 0},
          {"move_to", 0},
          {"herd_scare", 0},
          {"damaged", 1},
        }};

        int count = 0;
        for (int type = FIGURE_NONE + 1; type < FIGURE_MAX; type++) {
            for (int hook = 0; hook < DAS_FIGURE_HOOKS; hook++) {
                bstring128 name;
                name.printf("%s_%s", e_figure_type_tokens.name((e_figure_type)type), specs[hook].name);
                name.tolower();
                das::SimFunction* function = script.context().findFunction(name.c_str());
                if (!function) {
                    continue;
                }
                if (!is_figure_hook(*function, specs[hook].int_args)) {
                    logs::error("[das] %s must be function %s(var f : Figure%s) : void", name.c_str(), name.c_str(),
                      specs[hook].int_args ? "; value : int" : "");
                    continue;
                }
                figure_hooks[type][hook].function = function;
                count++;
            }
        }
        logs::info("[das] %d figure hooks bound", count);
    }

    static bool is_figure_hook(const das::SimFunction& function, int int_args) {
        const das::FuncInfo* info = function.debugInfo;
        if (!info || info->count != 1 + int_args || (info->result && info->result->type != das::Type::tVoid)) {
            return false;
        }
        const das::VarInfo* arg = info->fields[0];
        if (arg->type != das::Type::tHandle || (arg->flags & das::TypeInfo::flag_isConst)) {
            return false;
        }
        for (int i = 1; i <= int_args; i++) {
            if (info->fields[i]->type != das::Type::tInt) {
                return false;
            }
        }
        const das::TypeAnnotation* annotation = arg->getAnnotation();
        return annotation && annotation->name == "Figure";
    }

    void call(hook_t& hook, figure& f, int32_t value) {
        das::Context& ctx = script.context();
        vec4f args[2] = {das::cast<figure*>::from(&f), das::cast<int32_t>::from(value)};

        depth++;
        ctx.evalWithCatch(hook.function, args);
        depth--;

        if (const char* exception = ctx.getException()) {
            if (!hook.failed) {
                logs::error("[das] %s at %s, figure %d: %s", hook.function->name, ctx.exceptionAt.describe().c_str(),
                  (int)f.id, exception);
                hook.failed = true;
            }
            ctx.clearException();
        }
        if (depth == 0 && (ctx.heap->bytesAllocated() > 0 || ctx.stringHeap->bytesAllocated() > 0)) {
            ctx.restartHeaps();
        }
    }
};

das_vm_t& das_vm() {
    static das_vm_t inst;
    return inst;
}

void das_vm_t::init(pcstr scripts_folder) {
    const auto t0 = das_clock::now();
    NEED_ALL_DEFAULT_MODULES;
    NEED_MODULE(Module_JobQue);
    NEED_MODULE(Module_Akhenaten);
    das::Module::Initialize();
    das::setDasRoot(embedded_das_root);
    logs::info("[das] daScript runtime initialized in %.1f ms", das_script::ms_since(t0));

    game = new das_game_t();
    game->load(scripts_folder);
}

void das_vm_t::shutdown() {
    if (!game) {
        return;
    }
    delete game;
    game = nullptr;
    das::Module::Shutdown();
}

bool das_vm_t::has_figure(e_figure_type type) const {
    return game && type < FIGURE_MAX && game->figure_hooks[type][DAS_FIGURE_ACTION].function;
}

bool das_vm_t::figure_call(e_das_figure_hook hook, figure& f, int32_t arg) {
    if (!game || f.type >= FIGURE_MAX) {
        return false;
    }
    das_game_t::hook_t& target = game->figure_hooks[f.type][hook];
    if (!target.function) {
        return false;
    }
    game->call(target, f, arg);
    return true;
}

int das_vm_t::run_file(pcstr path) {
    das_script script;
    if (!script.load(path, nullptr)) {
        return 1;
    }

    das::Context& ctx = script.context();
    das::SimFunction* fn_main = ctx.findFunction("main");
    const das::FuncInfo* info = fn_main ? fn_main->debugInfo : nullptr;
    if (!info || info->count != 0 || !info->result || info->result->type != das::Type::tInt) {
        logs::error("[das] %s must export function main() : int", path);
        return 1;
    }

    const auto t0 = das_clock::now();
    const vec4f result = ctx.evalWithCatch(fn_main, nullptr);
    if (const char* exception = ctx.getException()) {
        logs::error("[das] main: %s", exception);
        return 1;
    }
    const int rc = das::cast<int32_t>::to(result);
    logs::info("[das] %s: main returned %d in %.2f ms", path, rc, das_script::ms_since(t0));
    return rc;
}
