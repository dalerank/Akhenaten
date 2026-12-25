#include "daScript/daScript.h"
#include "daScript/simulate/fs_file_info.h"

#include "das/das_vm.h"
#include "das/das_types.h"

#include "building/building.h"
#include "cmrc/cmrc.hpp"
#include "core/log.h"
#include "core/console_io.h"
#include "figure/figure.h"
#include "widget/debug_console.h"

#include <array>
#include <chrono>
#include <cstring>
#include <map>
#include <set>
#include <string>

CMRC_DECLARE(akhenaten_das);
CMRC_DECLARE(akhenaten_das_scripts);

DECLARE_MODULE(Module_Akhenaten);

namespace {

    constexpr const char* embedded_das_root = "das_embedded";
    constexpr const char* game_scripts_folder = "das_scripts";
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
            addFsRoot("game", game_scripts_folder);
            addAutoRequiredModule("akhenaten");
            addAutoRequiredModule("math");
            addAutoRequiredModule("strings");
        }

        bool autoRequireIn(const das::string& file_name, bool is_dep) const override {
            return !is_dep || file_name.compare(0, strlen(game_scripts_root), game_scripts_root) == 0;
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

        const std::string& load_error() const { return error; }

        das::Context& context() { return *ctx; }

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

        static double ms_since(das_clock::time_point t0) {
            return std::chrono::duration<double, std::milli>(das_clock::now() - t0).count();
        }

    private:
        void log_compile_output(das::TextWriter& tout) {
            for (auto& err : program->errors) {
                tout << das::reportError(err.at, err.what, err.extra, err.fixme, err.cerr);
            }
            error = tout.str().c_str();
            error.erase(error.find_last_not_of(" \r\n") + 1);
            das_log_context::log_lines(true, error.c_str());
        }

        das::ModuleGroup group;
        das::smart_ptr<das_file_access> files;
        das::ProgramPtr program;
        std::unique_ptr<das_log_context> ctx;
        std::string error;
    };

} // namespace

struct das_game_t {
    struct hook_t {
        das::SimFunction* function = nullptr;
        bool failed = false;
    };
    std::unique_ptr<das_script> script;
    std::array<std::array<hook_t, DAS_FIGURE_HOOKS>, FIGURE_MAX> figure_hooks;
    std::array<std::array<hook_t, DAS_BUILDING_HOOKS>, BUILDING_MAX> building_hooks;
    std::array<std::array<hook_t, DAS_OVERLAY_HOOKS>, OVERLAY_SIZE> overlay_hooks;
    std::array<bool, BUILDING_MAX> building_bound{};
    std::array<das::string, BUILDING_MAX> building_bases;
    std::array<das::string, FIGURE_MAX> figure_bases;
    struct console_command_t {
        std::string name;
        hook_t hook;
    };
    std::vector<console_command_t> console_commands;
    std::map<std::string, hook_t> config_tables;
    int depth = 0;

    bool load(pcstr scripts_folder) {
        script = std::make_unique<das_script>();
        if (!script->load(game_main_file, scripts_folder)) {
            return false;
        }
        bind_hooks();
        return true;
    }

    void bind_hooks() {
        int figures = 0;
        int buildings = 0;
        int overlays = 0;
        script->foreach_function([&](const das::Function& fn) {
            for (const das::AnnotationDeclarationPtr& decl : fn.annotations) {
                if (decl->annotation && decl->annotation->name == "console_command") {
                    bind_console_command(fn);
                    continue;
                }
                if (decl->annotation && decl->annotation->name == "config_table") {
                    bind_config_table(fn);
                    continue;
                }
                if (!decl->annotation || decl->annotation->name != "es") {
                    continue;
                }
                das_es_target target;
                das::string err;
                if (!target.parse(decl->arguments, err)) {
                    continue;
                }
                das::SimFunction* function = script->context().fnByMangledName(fn.getMangledNameHash());
                if (!function) {
                    logs::error("[das] %s is not in the context", fn.name.c_str());
                    continue;
                }
                for (int type : target.types) {
                    if (target.kind == &das_building_es) {
                        building_hooks[type][target.hook].function = function;
                        building_bound[type] = true;
                        if (!target.base.empty()) {
                            building_bases[type] = target.base;
                        }
                        buildings++;
                    } else if (target.kind == &das_overlay_es) {
                        overlay_hooks[type][target.hook].function = function;
                        overlays++;
                    } else {
                        figure_hooks[type][target.hook].function = function;
                        if (!target.base.empty()) {
                            figure_bases[type] = target.base;
                        }
                        figures++;
                    }
                }
            }
        });
        logs::info("[das] %d figure hooks, %d building hooks, %d overlay hooks, %d console commands bound", figures,
          buildings, overlays, (int)console_commands.size());
    }

    void bind_config_table(const das::Function& fn) {
        das::SimFunction* function = script->context().fnByMangledName(fn.getMangledNameHash());
        if (!function) {
            logs::error("[das] %s is not in the context", fn.name.c_str());
            return;
        }
        if (!config_tables.emplace(fn.name.c_str(), hook_t{function}).second) {
            logs::error("[das] config table %s is defined twice", fn.name.c_str());
        }
    }

    void bind_console_command(const das::Function& fn) {
        das::SimFunction* function = script->context().fnByMangledName(fn.getMangledNameHash());
        if (!function) {
            logs::error("[das] %s is not in the context", fn.name.c_str());
            return;
        }
        const std::string name = fn.name.c_str();
        console_commands.push_back({name, {function}});
        bind_debug_command(name.c_str(),
          [name](console_args& args, console_output& out) { das_vm().console_call(name.c_str(), args, out); });
    }

    console_command_t* find_console_command(pcstr name) {
        for (console_command_t& command : console_commands) {
            if (command.name == name) {
                return &command;
            }
        }
        return nullptr;
    }

    int32_t call(hook_t& hook, void* record, pcstr what, int id, int32_t value, int32_t value2 = 0) {
        das::Context& ctx = script->context();
        vec4f args[3]
          = {das::cast<void*>::from(record), das::cast<int32_t>::from(value), das::cast<int32_t>::from(value2)};

        depth++;
        const vec4f result = ctx.evalWithCatch(hook.function, args);
        depth--;

        if (const char* exception = ctx.getException()) {
            if (!hook.failed) {
                logs::error("[das] %s at %s, %s %d: %s", hook.function->name, ctx.exceptionAt.describe().c_str(), what,
                  id, exception);
                hook.failed = true;
            }
            ctx.clearException();
        }
        if (depth == 0 && (ctx.heap->bytesAllocated() > 0 || ctx.stringHeap->bytesAllocated() > 0)) {
            ctx.restartHeaps();
        }
        return das::cast<int32_t>::to(result);
    }
};

das_vm_t& das_vm() {
    static das_vm_t inst;
    return inst;
}

e_das_load das_vm_t::init(pcstr scripts_folder) {
    const auto t0 = das_clock::now();
    NEED_ALL_DEFAULT_MODULES;
    NEED_MODULE(Module_JobQue);
    NEED_MODULE(Module_Akhenaten);
    das::Module::Initialize();
    das::setDasRoot(embedded_das_root);
    logs::info("[das] daScript runtime initialized in %.1f ms", das_script::ms_since(t0));

    game = new das_game_t();
    if (game->load(scripts_folder)) {
        return DAS_LOAD_OK;
    }
    error = game->script->load_error();
    if (!scripts_folder || !*scripts_folder) {
        return DAS_LOAD_FAILED;
    }

    logs::error("[das] scripts in %s are not used because of the error above, loading the built-in ones",
      scripts_folder);
    if (!game->load(nullptr)) {
        error = game->script->load_error();
        return DAS_LOAD_FAILED;
    }
    return DAS_LOAD_BUILTIN;
}

void das_vm_t::shutdown() {
    if (!game) {
        return;
    }
    delete game;
    game = nullptr;
    das::Module::Shutdown();
}

bool das_vm_t::figure_call(e_das_figure_hook hook, figure& f, int32_t arg) {
    if (!game || f.type >= FIGURE_MAX) {
        return false;
    }
    das_game_t::hook_t& target = game->figure_hooks[f.type][hook];
    if (!target.function) {
        return false;
    }
    game->call(target, &f, "figure", f.id, arg);
    return true;
}

bool das_vm_t::herd_call(e_das_figure_hook hook, formation& herd) {
    if (!game || herd.figure_type >= FIGURE_MAX) {
        return false;
    }
    das_game_t::hook_t& target = game->figure_hooks[herd.figure_type][hook];
    if (!target.function) {
        return false;
    }
    game->call(target, &herd, "herd", herd.id, 0);
    return true;
}

bool das_vm_t::figure_call_int(e_das_figure_hook hook, figure& f, int32_t& result) {
    if (!game || f.type >= FIGURE_MAX) {
        return false;
    }
    das_game_t::hook_t& target = game->figure_hooks[f.type][hook];
    if (!target.function) {
        return false;
    }
    result = game->call(target, &f, "figure", f.id, 0);
    return true;
}

static bool names_struct(const das::string& chain, pcstr das_struct) {
    return chain.find(das::string(",") + das_struct + ",") != das::string::npos;
}

bool das_vm_t::figure_derives(e_figure_type type, pcstr das_struct) const {
    return game && type < FIGURE_MAX && names_struct(game->figure_bases[type], das_struct);
}

bool das_vm_t::building_call(e_das_building_hook hook, building& b, int32_t arg, int32_t arg2) {
    if (!game || b.type >= BUILDING_MAX || !game->building_bound[b.type]) {
        return false;
    }
    das_game_t::hook_t& target = game->building_hooks[b.type][hook];
    if (!target.function) {
        return false;
    }
    game->call(target, &b, "building", b.id, arg, arg2);
    return true;
}

bool das_vm_t::building_config(e_building_type type, building_static_params& params) {
    if (!game || type >= BUILDING_MAX) {
        return false;
    }
    das_game_t::hook_t& target = game->building_hooks[type][DAS_BUILDING_CONFIG];
    if (!target.function) {
        return false;
    }
    game->call(target, &params, "building config", (int)type, 0);
    return true;
}

void das_vm_t::building_planner_needs(e_building_type type, building_planner_need_rule& needs) {
    if (!game || type >= BUILDING_MAX) {
        return;
    }
    das_game_t::hook_t& target = game->building_hooks[type][DAS_BUILDING_PLANNER_NEEDS];
    if (target.function) {
        game->call(target, &needs, "building planner needs", (int)type, 0);
    }
}

bool das_vm_t::has_figure_config(e_figure_type type) const {
    return game && type < FIGURE_MAX && game->figure_hooks[type][DAS_FIGURE_CONFIG].function;
}

bool das_vm_t::figure_config(e_figure_type type, figure_static_params& params) {
    if (!has_figure_config(type)) {
        return false;
    }
    void* own_params = (void*)figure_static_params::config_model(type).own_data(params);
    game->call(game->figure_hooks[type][DAS_FIGURE_CONFIG], own_params, "figure config", (int)type, 0);
    return true;
}

bool das_vm_t::has_overlay_config(e_overlay type) const {
    return game && type < OVERLAY_SIZE && game->overlay_hooks[type][DAS_OVERLAY_CONFIG].function;
}

bool das_vm_t::overlay_config(e_overlay type, city_overlay_params& params) {
    if (!has_overlay_config(type)) {
        return false;
    }
    game->call(game->overlay_hooks[type][DAS_OVERLAY_CONFIG], &params, "overlay config", (int)type, 0);
    return true;
}

std::optional<int32_t> das_vm_t::overlay_call(e_das_overlay_hook hook, e_overlay type, city_overlay_view& view) {
    if (!game || type >= OVERLAY_SIZE) {
        return {};
    }
    das_game_t::hook_t& target = game->overlay_hooks[type][hook];
    if (!target.function) {
        return {};
    }
    return game->call(target, &view, "overlay", (int)type, 0);
}

const das_config_table* das_config_table::find(pcstr name) {
    for (const das_config_table* table = tail; table; table = table->next) {
        if (!strcmp(table->name, name)) {
            return table;
        }
    }
    return nullptr;
}

bool das_vm_t::config_table(pcstr name, void* table) {
    if (!game) {
        return false;
    }
    const auto it = game->config_tables.find(name);
    if (it == game->config_tables.end()) {
        logs::error("[das] no config table %s", name);
        return false;
    }
    game->call(it->second, table, name, 0, 0);
    return true;
}

bool das_vm_t::building_preview(e_das_building_hook hook, e_building_type type, das_planner_preview& preview) {
    if (!game || type >= BUILDING_MAX) {
        return false;
    }
    das_game_t::hook_t& target = game->building_hooks[type][hook];
    if (!target.function) {
        return false;
    }
    game->call(target, &preview, "building preview", (int)type, 0);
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

void das_vm_t::console_call(pcstr name, console_args& args, console_output& out) {
    das_game_t::console_command_t* command = game ? game->find_console_command(name) : nullptr;
    if (!command) {
        out.println("Error: das console command is not available");
        return;
    }
    command->hook.failed = false;
    game->call(command->hook, &args, "console command", 0, 0);
    if (command->hook.failed) {
        out.println("Error executing console command");
    }
}

bool das_vm_t::has_building_config(e_building_type type) const {
    return game && type < BUILDING_MAX && game->building_hooks[type][DAS_BUILDING_CONFIG].function;
}

bool das_vm_t::building_call_int(e_das_building_hook hook, building& b, int32_t arg, int32_t& result) {
    if (!game || b.type >= BUILDING_MAX || !game->building_bound[b.type]) {
        return false;
    }
    das_game_t::hook_t& target = game->building_hooks[b.type][hook];
    if (!target.function) {
        return false;
    }
    result = game->call(target, &b, "building", b.id, arg);
    return true;
}

bool das_vm_t::building_derives(e_building_type type, pcstr das_struct) const {
    return game && type < BUILDING_MAX && names_struct(game->building_bases[type], das_struct);
}
