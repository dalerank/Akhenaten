#include "daScript/daScript.h"

#include "das/das_windows.h"

#include "core/frame_hooks.h"
#include "core/log.h"
#include "das/das_script.h"
#include "das/das_types.h"
#include "das/das_value.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/ui_params.h"
#include "window/autoconfig_window.h"

#include <algorithm>
#include <cstring>
#include <memory>
#include <unordered_map>

static constexpr const char* windows_main_file = "das_scripts/windows.das";

struct das_window {
    struct argument {
        xstring name;
        das_value_type type;
    };

    struct method {
        das::SimFunction* function = nullptr;
        std::vector<argument> arguments;
        das_value_type result;
        bool failed = false;
    };

    xstring name;
    xstring kind;
    int opened_with = 0;
    const das::Structure* type = nullptr;
    das::SimFunction* factory = nullptr;
    das::SimFunction* config = nullptr;
    char* self = nullptr;
    uint32_t widget_offset = 0;
    std::unordered_map<xstring, method> methods;
    std::unordered_map<xstring, method*> events;

    bool derives(pcstr type_name) const {
        const das::Structure* st = type;
        while (st && st->name != type_name) {
            st = st->parent;
        }
        return st != nullptr;
    }

    void attach(ui::widget& w) { *(ui::widget**)(self + widget_offset) = &w; }
};

struct das_windows_program {
    das_script script;
    std::unordered_map<xstring, std::unique_ptr<das_window>> windows;
    std::unordered_map<xstring, std::vector<das_window*>> listeners;
    int depth = 0;

    void bind() {
        script.foreach_function([this](const das::Function& fn) {
            for (const das::AnnotationDeclarationPtr& decl : fn.annotations) {
                if (decl->annotation && decl->annotation->name == "window_factory") {
                    bind_window(fn, decl->arguments);
                }
            }
        });
        for (auto& [name, window] : windows) {
            for (const auto& [method, target] : window->methods) {
                if (!strncmp(method.c_str(), "on_event_", strlen("on_event_"))) {
                    listeners[xstring(method.c_str() + strlen("on_"))].push_back(window.get());
                }
            }
        }
        logs::info("[das] %d windows bound", (int)windows.size());
    }

    void bind_window(const das::Function& fn, const das::AnnotationArgumentList& args) {
        das::SimFunction* factory = script.sim_function(fn);
        if (!factory) {
            return;
        }
        auto window = std::make_unique<das_window>();
        window->name = args.find("name", das::Type::tString)->sValue.c_str();
        window->kind = args.find("kind", das::Type::tString)->sValue.c_str();
        window->type = fn.result->firstType->structType;
        window->factory = factory;
        window->widget_offset = (uint32_t)window->type->findField("w")->offset;

        for (const das::Structure::FieldDeclaration& field : window->type->fields) {
            const das::Function* method = das_window_method(*window->type, field);
            if (method) {
                bind_method(*window, field.name.c_str(), *method);
            }
        }
        std::unique_ptr<das_window>& bound = windows[window->name];
        if (bound && !das_script::from_mod(fn)) {
            logs::error("[das] window %s is defined twice", bound->name.c_str());
            return;
        }
        bound = std::move(window);
    }

    void bind_method(das_window& window, pcstr name, const das::Function& fn) {
        das::SimFunction* function = script.sim_function(fn);
        if (!function) {
            return;
        }
        if (!strcmp(name, "config")) {
            window.config = function;
            return;
        }
        das_window::method method;
        method.function = function;
        method.result = das_value_type::of(fn.result);
        for (size_t i = 1; i < fn.arguments.size(); i++) {
            method.arguments.push_back(
              {das_field_name::from_das(fn.arguments[i]->name.c_str()), das_value_type::of(fn.arguments[i]->type)});
        }
        window.methods.emplace(name, std::move(method));
    }

    static xstring event_method(const xstring& event) {
        static const std::unordered_map<xstring, xstring> names = {
          {"window_info_background", "draw_background"},
          {"draw_background", "draw_background"},
          {"ui_draw_foreground", "draw"},
          {"ui_handle_mouse", "handle_input"},
          {"init", "init"},
          {"on_restore", "on_restore"},
        };
        const auto it = names.find(event);
        return it != names.end() ? it->second : xstring(bstring128("on_", event.c_str()).c_str());
    }

    das_window::method* event_handler(das_window& window, const xstring& event) {
        const auto known = window.events.find(event);
        if (known != window.events.end()) {
            return known->second;
        }
        const auto it = window.methods.find(event_method(event));
        das_window::method* method = it != window.methods.end() ? &it->second : nullptr;
        window.events.emplace(event, method);
        return method;
    }

    bool report_failure(pcstr window, pcstr function) {
        das::Context& ctx = script.context();
        const char* exception = ctx.getException();
        if (!exception) {
            return false;
        }
        logs::error("[das] %s.%s at %s: %s", window, function, ctx.exceptionAt.describe().c_str(), exception);
        das_script::runtime_error(ctx);
        ctx.clearException();
        return true;
    }

    vec4f eval(das::SimFunction* function, vec4f* args) {
        depth++;
        const vec4f result = script.context().evalWithCatch(function, args);
        depth--;
        return result;
    }

    void collect() {
        if (depth == 0) {
            script.context().collectHeapIfMostlyFree();
        }
    }

    bool create(das_window& window) {
        if (window.self) {
            return true;
        }
        vec4f args[1] = {das::cast<void*>::from(nullptr)};
        const vec4f result = eval(window.factory, args);
        if (report_failure(window.name.c_str(), "new")) {
            return false;
        }
        window.self = das::cast<char*>::to(result);
        script.context().addGcRoot(&window.self, window.factory->debugInfo->result);
        return window.self != nullptr;
    }

    bvariant call(das_window& window, ui::widget& w, das_window::method& method, const bvariant_map& payload) {
        if (method.failed || !create(window)) {
            return {};
        }
        window.attach(w);

        das::Context& ctx = script.context();
        vec4f args[16];
        args[0] = das::cast<char*>::from(window.self);
        int count = 1;
        for (const das_window::argument& argument : method.arguments) {
            const auto value = payload.find(argument.name);
            if (value == payload.end()) {
                logs::error("[das] %s.%s: the event has no %s", window.name.c_str(), method.function->name,
                  argument.name.c_str());
                method.failed = true;
                return {};
            }
            args[count++] = argument.type.write(ctx, value->second);
        }

        const vec4f value = eval(method.function, args);
        bvariant result;
        if (report_failure(window.name.c_str(), method.function->name)) {
            method.failed = true;
        } else {
            result = method.result.read(value);
        }
        collect();
        return result;
    }
};

das_windows_t& das_windows() {
    static das_windows_t inst;
    return inst;
}

bool das_windows_t::load(pcstr scripts_folder) {
    auto loaded = std::make_unique<das_windows_program>();
    if (!loaded->script.load(windows_main_file, scripts_folder,
          das_script::LOAD_PERSISTENT_HEAP | das_script::LOAD_CACHED)) {
        error = loaded->script.load_error();
        return false;
    }
    loaded->bind();
    delete program;
    program = loaded.release();
    return true;
}

bool das_windows_t::is_running() const {
    return program && program->depth > 0;
}

void das_windows_t::game_event(const xstring& name, const bvariant_map& payload) {
    if (!program) {
        return;
    }
    const auto it = program->listeners.find(name);
    if (it == program->listeners.end()) {
        return;
    }
    for (das_window* window : it->second) {
        if (autoconfig_window* opened = autoconfig_window::find(window->name)) {
            event(*window, *opened, name, payload);
        }
    }
}

void das_windows_t::send(const xstring& section, const xstring& name, const bvariant_map& payload) {
    das_window* window = find(section);
    autoconfig_window* opened = autoconfig_window::find(section);
    if (window && opened) {
        event(*window, *opened, name, payload);
    }
}

void das_windows_t::send_after_frame(const xstring& section, const xstring& name) {
    frame_events().on_frame_end.add(
      [section, name] { frame_events().on_frame_end.add([section, name] { das_windows().send(section, name); }); });
}

void* das_windows_t::object(const xstring& section, pcstr type, const das::Context& caller) {
    das_window* window = find(section);
    if (!window || &caller != &program->script.context() || !window->derives(type) || !program->create(*window)) {
        return nullptr;
    }
    if (autoconfig_window* opened = autoconfig_window::find(section)) {
        window->attach(*opened);
    }
    return window->self;
}

void das_windows_t::shutdown() {
    delete program;
    program = nullptr;
}

void das_windows_t::reset() {
    if (!program) {
        return;
    }
    for (auto& [name, window] : program->windows) {
        if (window->self) {
            program->script.context().removeGcRoot(&window->self);
            window->self = nullptr;
        }
        for (auto& [method_name, method] : window->methods) {
            method.failed = false;
        }
    }
}

das_window* das_windows_t::find(const xstring& section) const {
    if (!program) {
        return nullptr;
    }
    const auto it = program->windows.find(section);
    return it != program->windows.end() ? it->second.get() : nullptr;
}

void das_windows_t::set_argument(const xstring& section, int value) {
    if (das_window* window = find(section)) {
        window->opened_with = value;
    }
}

int das_windows_t::argument(const das_window& window) const {
    return window.opened_with;
}

std::vector<xstring> das_windows_t::sections() const {
    std::vector<xstring> result;
    if (program) {
        for (const auto& [name, window] : program->windows) {
            result.push_back(name);
        }
    }
    std::sort(result.begin(), result.end(),
      [](const xstring& a, const xstring& b) { return strcmp(a.c_str(), b.c_str()) < 0; });
    return result;
}

std::vector<xstring> das_windows_t::sections_of(const xstring& kind) const {
    std::vector<xstring> result = sections();
    result.erase(
      std::remove_if(result.begin(), result.end(), [&](const xstring& name) { return find(name)->kind != kind; }),
      result.end());
    return result;
}

bool das_windows_t::config(das_window& window, ui::window_params& params) {
    if (!window.config || !program->create(window)) {
        return false;
    }
    vec4f args[2] = {das::cast<char*>::from(window.self), das::cast<void*>::from(&params)};
    program->eval(window.config, args);
    const bool ok = !program->report_failure(window.name.c_str(), "config");
    program->collect();
    return ok;
}

void das_windows_t::event(das_window& window, ui::widget& w, const xstring& name, const bvariant_map& payload) {
    if (das_window::method* method = program->event_handler(window, name)) {
        program->call(window, w, *method, payload);
    }
}

bvariant das_windows_t::call(das_window& window, ui::widget& w, const xstring& method, const bvariant_map& payload) {
    const auto it = window.methods.find(method);
    if (it == window.methods.end()) {
        return {};
    }
    return program->call(window, w, it->second, payload);
}
