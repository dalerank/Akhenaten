#include "daScript/daScript.h"

#include "das/das_debugger.h"
#include "das/das_mcp.h"
#include "das/das_missions.h"
#include "das/das_profiler.h"
#include "das/das_script.h"
#include "das/das_test.h"
#include "das/das_types.h"
#include "das/das_value.h"
#include "das/das_vm.h"
#include "das/das_windows.h"

#include "building/building.h"
#include "content/mods.h"
#include "core/log.h"
#include "core/console_io.h"
#include "dev/debug.h"
#include "figure/figure.h"
#include "platform/arguments.h"
#include "scenario/mission_script.h"
#include "widget/debug_console.h"

#include <array>
#include <cstring>
#include <map>
#include <string>
#include <unordered_map>

DECLARE_MODULE(Module_Akhenaten);
DECLARE_MODULE(Module_AkhenatenNative);
DECLARE_MODULE(Module_AkhenatenPrivate);
DECLARE_MODULE(Module_AkhenatenMcp);
DECLARE_MODULE(Module_AkhenatenTest);
DECLARE_MODULE(Module_AkhenatenGameCalls);

static constexpr const char* embedded_das_root = "das_embedded";
static constexpr const char* game_scripts_root = das_mod_files::scripts_root;
static constexpr const char* game_main_file = "das_scripts/main.das";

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
    struct event_hook_t {
        struct field_t {
            xstring name;
            uint32_t offset;
            uint32_t size;
            das_value_type type;
        };
        hook_t hook;
        uint32_t size = 0;
        std::vector<field_t> fields;
    };
    std::unordered_map<xstring, std::vector<event_hook_t>> event_hooks;
    struct script_call_t {
        hook_t hook;
        std::vector<das_value_type> args;
        das_value_type result;
    };
    std::unordered_map<xstring, script_call_t> script_calls;
    std::vector<hook_t> table_loaders;
    std::unordered_map<xstring, hook_t> tile_overlays;
    std::unordered_map<xstring, hook_t> screen_overlays;
    hook_t figure_overlay;
    std::string folder;
    std::string error;
    int depth = 0;

    bool load(pcstr scripts_folder) {
        folder = scripts_folder ? scripts_folder : "";
        script = std::make_unique<das_script>();
        if (!script->load(game_main_file, scripts_folder, das_script::LOAD_CACHED)) {
            error = script->load_error();
            return false;
        }
        if (!das_windows().load(scripts_folder)) {
            error = das_windows().load_error();
            return false;
        }
        das_missions().load(scripts_folder);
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
                if (decl->annotation && decl->annotation->name == "on_event") {
                    bind_event_hook(fn);
                    continue;
                }
                if (decl->annotation && decl->annotation->name == "script_call") {
                    bind_script_call(fn);
                    continue;
                }
                if (decl->annotation && decl->annotation->name == "debug_overlay") {
                    bind_debug_overlay(fn);
                    continue;
                }
                if (decl->annotation && decl->annotation->name == "on_load") {
                    if (das::SimFunction* function = script->sim_function(fn)) {
                        table_loaders.push_back({function});
                    }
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
        logs::info("[das] %d figure hooks, %d building hooks, %d overlay hooks, %d console commands, %d events, "
                   "%d script calls bound",
          figures, buildings, overlays, (int)console_commands.size(), (int)event_hooks.size(),
          (int)script_calls.size());
    }

    void bind_config_table(const das::Function& fn) {
        das::SimFunction* function = script->context().fnByMangledName(fn.getMangledNameHash());
        if (!function) {
            logs::error("[das] %s is not in the context", fn.name.c_str());
            return;
        }
        hook_t& table = config_tables[fn.name.c_str()];
        if (table.function && !das_script::from_mod(fn)) {
            logs::error("[das] config table %s is defined twice", fn.name.c_str());
            return;
        }
        table.function = function;
    }

    void bind_event_hook(const das::Function& fn) {
        das::SimFunction* function = script->sim_function(fn);
        if (!function) {
            return;
        }
        const das::Structure* event = fn.arguments[0]->type->structType;
        event_hook_t target;
        target.hook.function = function;
        target.size = (uint32_t)event->getSizeOf();
        for (const das::Structure::FieldDeclaration& field : event->fields) {
            target.fields.push_back({das_field_name::from_das(field.name.c_str()), (uint32_t)field.offset,
              (uint32_t)field.type->getSizeOf(), das_value_type::of(field.type)});
        }
        event_hooks[event->name.c_str()].push_back(std::move(target));
    }

    void bind_script_call(const das::Function& fn) {
        das::SimFunction* function = script->sim_function(fn);
        if (!function) {
            return;
        }
        script_call_t target;
        target.hook.function = function;
        target.result = das_value_type::of(fn.result);
        for (const das::VariablePtr& arg : fn.arguments) {
            target.args.push_back(das_value_type::of(arg->type));
        }
        script_calls.emplace(fn.name.c_str(), std::move(target));
    }

    void bind_debug_overlay(const das::Function& fn) {
        das::SimFunction* function = script->sim_function(fn);
        if (!function) {
            return;
        }
        const xstring name = fn.name.c_str();
        if (fn.arguments.empty()) {
            screen_overlays[name] = {function};
            game_debug().add_render_handler(name, [name](painter&) { das_vm().draw_screen_overlay(name); });
        } else if (fn.arguments.size() == 1) {
            figure_overlay = {function};
            game_debug().set_figure_render_handler([](figure& f, painter&) { das_vm().draw_figure_overlay(f); });
        } else {
            tile_overlays[name] = {function};
            game_debug().add_tile_render_handler(name,
              [name](vec2i pixel, tile2i tile, painter&) { das_vm().draw_tile_overlay(name, tile, pixel); });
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
        vec4f args[3]
          = {das::cast<void*>::from(record), das::cast<int32_t>::from(value), das::cast<int32_t>::from(value2)};
        const int32_t result = das::cast<int32_t>::to(eval(hook, args, what, id));
        collect();
        return result;
    }

    vec4f eval(hook_t& hook, vec4f* args, pcstr what, int id) {
        das::Context& ctx = script->context();
        depth++;
        const vec4f result = ctx.evalWithCatch(hook.function, args);
        depth--;

        if (const char* exception = ctx.getException()) {
            if (!hook.failed) {
                logs::error("[das] %s at %s, %s %d: %s", hook.function->name, ctx.exceptionAt.describe().c_str(), what,
                  id, exception);
                hook.failed = true;
            }
            das_script::runtime_error(ctx);
            ctx.clearException();
        }
        return result;
    }

    void collect() {
        das::Context& ctx = script->context();
        if (depth == 0 && (ctx.heap->bytesAllocated() > 0 || ctx.stringHeap->bytesAllocated() > 0)) {
            ctx.restartHeaps();
        }
    }

    void game_event(event_hook_t& target, const xstring& name, const bvariant_map& payload) {
        std::vector<char> data(target.size);
        for (const event_hook_t::field_t& field : target.fields) {
            const auto value = payload.find(field.name);
            if (value != payload.end()) {
                const vec4f written = field.type.write(script->context(), value->second);
                memcpy(data.data() + field.offset, &written, field.size);
            }
        }
        vec4f args[1] = {das::cast<void*>::from(data.data())};
        eval(target.hook, args, name.c_str(), 0);
        collect();
    }

    bvariant script_call(script_call_t& target, pcstr name, const bvariant* values, size_t count) {
        vec4f args[16];
        for (size_t i = 0; i < target.args.size(); i++) {
            args[i] = target.args[i].write(script->context(), i < count ? values[i] : bvariant());
        }
        const bvariant result = target.result.read(eval(target.hook, args, name, 0));
        collect();
        return result;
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
    NEED_MODULE(Module_UriParser);
    NEED_MODULE(Module_Akhenaten);
    NEED_MODULE(Module_AkhenatenNative);
    NEED_MODULE(Module_AkhenatenPrivate);
    NEED_MODULE(Module_AkhenatenMcp);
    if (g_args.is_integral_tests()) {
        NEED_MODULE(Module_AkhenatenTest);
    }
    das::Module::Initialize();
    das::setDasRoot(embedded_das_root);
    logs::info("[das] daScript runtime initialized in %.1f ms", das_script::ms_since(t0));

    das_mcp().request(g_args.is_mcp());
    das_debugger().request(g_args.is_das_debug());
    das_debugger().apply();
    game = load_game(scripts_folder).release();
    if (!game) {
        return DAS_LOAD_FAILED;
    }
    if (g_args.is_integral_tests()) {
        NEED_MODULE(Module_AkhenatenGameCalls);
        das_tests().bind_game_calls(*game->script);
    }
    const bool built_in = game->folder.empty() && scripts_folder && *scripts_folder;
    return built_in ? DAS_LOAD_BUILTIN : DAS_LOAD_OK;
}

std::unique_ptr<das_game_t> das_vm_t::load_game(pcstr scripts_folder) {
    while (true) {
        const size_t mod_scripts = mods_manager().scripts_in(das_mod_files::folder).size();
        auto loaded = std::make_unique<das_game_t>();
        if (loaded->load(scripts_folder)) {
            return loaded;
        }
        error = loaded->error;
        if (mods_manager().scripts_in(das_mod_files::folder).size() != mod_scripts) {
            continue;
        }
        if (!scripts_folder || !*scripts_folder) {
            return nullptr;
        }
        logs::error("[das] scripts in %s are not used because of the error above, loading the built-in ones",
          scripts_folder);
        scripts_folder = nullptr;
    }
}

void das_vm_t::request_debugger(bool enabled) {
    das_debugger().request(enabled);
    request_reload();
    request_refresh();
}

bool das_vm_t::reload() {
    if (!reload_pending || !game || game->depth > 0 || das_windows().is_running()) {
        return false;
    }
    const auto t0 = das_clock::now();
    das_debugger().apply();
    std::unique_ptr<das_game_t> loaded = load_game(game->folder.c_str());
    reload_pending = false;
    if (!loaded) {
        logs::error("[das] the scripts are not reloaded because of the error above");
        return false;
    }
    das_missions().reload();
    delete game;
    game = loaded.release();
    das_debugger().release();
    logs::info("[das] scripts reloaded in %.1f ms", das_script::ms_since(t0));
    return true;
}

void das_vm_t::shutdown() {
    if (!game) {
        return;
    }
    das_profiler().shutdown();
    das_mcp().shutdown();
    das_missions().shutdown();
    das_windows().shutdown();
    delete game;
    game = nullptr;
    das::Module::Shutdown();
    das_program_cache::release_files();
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

void das_vm_t::load_tables() {
    for (const das_table_reset* table = das_table_reset::tail; table; table = table->next) {
        table->func();
    }
    if (!game) {
        return;
    }
    for (das_game_t::hook_t& loader : game->table_loaders) {
        game->eval(loader, nullptr, "table", 0);
        game->collect();
    }
}

std::unique_ptr<das_script> das_vm_t::open_file(pcstr file, bool persistent_heap) {
    if (!game) {
        return nullptr;
    }
    const uint32_t load_flags = persistent_heap ? das_script::LOAD_PERSISTENT_HEAP : 0;
    const std::string path = std::string(game_scripts_root) + file + ".das";
    auto script = std::make_unique<das_script>();
    if (script->load(path.c_str(), game->folder.c_str(), load_flags)) {
        return script;
    }
    if (reload_pending) {
        return nullptr;
    }
    if (game->folder.empty()) {
        return nullptr;
    }
    logs::error("[das] %s in %s is not used because of the error above, loading the built-in one", path.c_str(),
      game->folder.c_str());
    script = std::make_unique<das_script>();
    if (!script->load(path.c_str(), nullptr, load_flags)) {
        return nullptr;
    }
    return script;
}

bool das_vm_t::config_file(pcstr file, pcstr name, void* table) {
    const std::unique_ptr<das_script> script = open_file(file);
    if (!script) {
        return false;
    }

    das::Context& ctx = script->context();
    das::SimFunction* function = ctx.findFunction(name);
    if (!function) {
        logs::error("[das] no config table %s in %s", name, file);
        return false;
    }
    vec4f args[1] = {das::cast<void*>::from(table)};
    ctx.evalWithCatch(function, args);
    if (const char* exception = ctx.getException()) {
        logs::error("[das] %s in %s: %s", name, file, exception);
        return false;
    }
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

void das_vm_t::draw_tile_overlay(const xstring& name, tile2i tile, vec2i pixel) {
    if (!game) {
        return;
    }
    const auto it = game->tile_overlays.find(name);
    if (it == game->tile_overlays.end()) {
        return;
    }
    vec4f args[2] = {das::cast<tile2i*>::from(&tile), das::cast<das::int2>::from(das::int2(pixel.x, pixel.y))};
    game->eval(it->second, args, "debug overlay", 0);
    game->collect();
}

void das_vm_t::draw_screen_overlay(const xstring& name) {
    if (!game) {
        return;
    }
    const auto it = game->screen_overlays.find(name);
    if (it != game->screen_overlays.end()) {
        game->eval(it->second, nullptr, "debug overlay", 0);
        game->collect();
    }
}

void das_vm_t::draw_figure_overlay(figure& f) {
    if (f.draw_mode == 0) {
        f.debug_lines_clear();
        return;
    }
    f.debug_lines().clear();
    if (game && game->figure_overlay.function) {
        vec4f args[1] = {das::cast<figure*>::from(&f)};
        game->eval(game->figure_overlay, args, "debug overlay", f.id);
        game->collect();
    }
}

void das_vm_t::game_event(const xstring& name, const bvariant_map& payload) {
    if (!game) {
        return;
    }
    const auto it = game->event_hooks.find(name);
    if (it != game->event_hooks.end()) {
        for (das_game_t::event_hook_t& target : it->second) {
            game->game_event(target, name, payload);
        }
    }
    das_missions().game_event(name, payload);
}

bool das_vm_t::has_mission(int id) const {
    return das_missions().has(id);
}

std::shared_ptr<const mission_script_t> das_vm_t::mission_script(int id) {
    return das_missions().script(id);
}

void das_vm_t::start_mission(int id) {
    das_missions().start(id);
}

xstring das_vm_t::mission_goal_tooltip(int id) {
    return das_missions().goal_tooltip(id);
}

void das_vm_t::reload_missions() {
    das_missions().reload();
}

int das_vm_t::check_missions(int shard, int shards) {
    const std::vector<int> ids = das_missions().ids();
    int broken = 0;
    for (size_t i = shard; i < ids.size(); i += shards) {
        const std::shared_ptr<const mission_script_t> mission = das_missions().script(ids[i]);
        broken += mission && mission->timeline.links_valid() ? 0 : 1;
    }
    return broken;
}

bvariant das_vm_t::script_call(pcstr name, std::initializer_list<bvariant> args) {
    return script_call(name, args.begin(), args.size());
}

bool das_vm_t::load_test(pcstr path, das_script& script) {
    return game && script.load(path, game->folder.c_str(), das_script::LOAD_TEST);
}

bvariant das_vm_t::script_call(pcstr name, const bvariant* args, size_t count) {
    if (!game) {
        return {};
    }
    const auto it = game->script_calls.find(xstring(name));
    if (it == game->script_calls.end()) {
        logs::error("[das] no script call %s", name);
        return {};
    }
    return game->script_call(it->second, name, args, count);
}

bool das_vm_t::has_building_config(e_building_type type) const {
    return has_building_hook(type, DAS_BUILDING_CONFIG);
}

bool das_vm_t::has_building_hook(e_building_type type, e_das_building_hook hook) const {
    return game && type < BUILDING_MAX && game->building_hooks[type][hook].function;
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
