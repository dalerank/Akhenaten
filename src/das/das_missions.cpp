#include "daScript/daScript.h"

#include "das/das_missions.h"

#include "core/log.h"
#include "das/das_script.h"
#include "das/das_types.h"
#include "das/das_value.h"
#include "das/das_vm.h"
#include "scenario/mission_script.h"
#include "scenario/scenario.h"

#include <cstring>
#include <unordered_map>

static constexpr const char* missions_folder = "missions";

struct das_mission_program {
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

    struct state_field {
        xstring name;
        uint32_t offset = 0;
        uint32_t size = 0;
        das_value_type type;
        setting_variant loaded;
    };

    std::unique_ptr<das_script> script;
    std::string name;
    std::shared_ptr<mission_script_t> data;
    const das::Structure* type = nullptr;
    das::SimFunction* factory = nullptr;
    char* self = nullptr;
    std::unordered_map<xstring, method> methods;
    std::unordered_map<xstring, method*> events;
    std::vector<state_field> state;
    int depth = 0;

    bool load(int id, const std::string& file) {
        name = file;
        script = das_vm().open_file((std::string(missions_folder) + "/" + file).c_str(), true);
        return script && bind(id) && create() && read_config();
    }

    static bool is_state(const das::TypeDecl& type) {
        switch (type.baseType) {
        case das::Type::tBool:
        case das::Type::tInt:
        case das::Type::tFloat:
        case das::Type::tString:
        case das::Type::tInt2:
            return true;
        default:
            return false;
        }
    }

    bool bind(int id) {
        script->foreach_function([&](const das::Function& fn) {
            for (const das::AnnotationDeclarationPtr& decl : fn.annotations) {
                if (decl->annotation && decl->annotation->name == "mission_factory"
                    && decl->arguments.find("id", das::Type::tInt)->iValue == id) {
                    type = fn.result->firstType->structType;
                    factory = script->sim_function(fn);
                }
            }
        });
        if (!factory) {
            logs::error("[das] %s has no [mission(id = %d)] struct", name.c_str(), id);
            return false;
        }
        for (const das::Structure::FieldDeclaration& field : type->fields) {
            if (const das::Function* function = das_window_method(*type, field)) {
                bind_method(field.name.c_str(), *function);
            } else if (is_state(*field.type)) {
                state.push_back({field.name.c_str(), (uint32_t)field.offset, (uint32_t)field.type->getSizeOf(),
                  das_value_type::of(field.type), {}});
            }
        }
        return true;
    }

    void bind_method(pcstr method_name, const das::Function& fn) {
        method target;
        target.function = script->sim_function(fn);
        target.result = das_value_type::of(fn.result);
        for (size_t i = 1; i < fn.arguments.size(); i++) {
            target.arguments.push_back(
              {das_field_name::from_das(fn.arguments[i]->name.c_str()), das_value_type::of(fn.arguments[i]->type)});
        }
        method& added = methods.emplace(method_name, std::move(target)).first->second;
        if (!strncmp(method_name, "on_event_", strlen("on_event_"))) {
            events.emplace(method_name + strlen("on_"), &added);
        }
    }

    bool create() {
        vec4f args[1] = {v_zero()};
        const vec4f result = eval(factory, args);
        if (report_failure("new")) {
            return false;
        }
        self = das::cast<char*>::to(result);
        script->context().addGcRoot(&self, factory->debugInfo->result);
        return self != nullptr;
    }

    bool read_config() {
        data = std::make_shared<mission_script_t>();
        *(mission_timeline_t**)(self + type->findField("plan")->offset) = &data->timeline;
        for (state_field& field : state) {
            data->vars.set(field.name, read(field));
        }

        vec4f args[3] = {
          das::cast<char*>::from(self), das::cast<void*>::from(&data->config), das::cast<void*>::from(&data->timeline)};
        eval(methods[xstring("load")].function, args);
        if (report_failure("load")) {
            return false;
        }
        for (const mission_point_t& point : data->config.invasion_points_land) {
            data->timeline.land_points.push_back({point.x, point.y});
        }
        data->build_events();
        data->timeline.register_vars(data->vars);
        return true;
    }

    setting_variant read(const state_field& field) const {
        vec4f value = v_zero();
        memcpy(&value, self + field.offset, field.size);
        const bvariant read = field.type.read(value);
        switch (field.type.type) {
        case das::Type::tBool:
            return read.as_bool();
        case das::Type::tString:
            return read.as_str();
        case das::Type::tInt2:
            return read.as_vec2i();
        case das::Type::tFloat:
            return read.as_float();
        default:
            return (float)read.as_int32();
        }
    }

    void write(const state_field& field, const setting_variant& value) {
        bvariant from;
        if (const bool* flag = std::get_if<bool>(&value)) {
            from = bvariant(*flag);
        } else if (const float* number = std::get_if<float>(&value)) {
            from = field.type.type == das::Type::tFloat ? bvariant(*number) : bvariant((int)*number);
        } else if (const vec2i* point = std::get_if<vec2i>(&value)) {
            from = bvariant(*point);
        } else {
            from = bvariant(std::get<xstring>(value));
        }
        const vec4f written = field.type.write(script->context(), from);
        memcpy(self + field.offset, &written, field.size);
    }

    void load_state() {
        for (state_field& field : state) {
            field.loaded = scenario().vars.get(field.name, data->vars.get(field.name));
            write(field, field.loaded);
        }
    }

    void save_state() {
        for (const state_field& field : state) {
            const setting_variant value = read(field);
            if (value != field.loaded) {
                scenario().vars.set(field.name, value);
            }
        }
    }

    bvariant call(method& target, const bvariant_map& payload) {
        if (target.failed) {
            return {};
        }
        vec4f args[16];
        args[0] = das::cast<char*>::from(self);
        int count = 1;
        for (const argument& argument : target.arguments) {
            const auto value = payload.find(argument.name);
            if (value == payload.end()) {
                logs::error("[das] %s: %s: the event has no %s", name.c_str(), target.function->name,
                  argument.name.c_str());
                target.failed = true;
                return {};
            }
            args[count++] = argument.type.write(script->context(), value->second);
        }

        if (depth == 0) {
            load_state();
        }
        const vec4f value = eval(target.function, args);
        target.failed = report_failure(target.function->name);
        const bvariant result = target.failed ? bvariant() : target.result.read(value);
        if (depth == 0) {
            save_state();
            script->context().collectHeapIfMostlyFree();
        }
        return result;
    }

    vec4f eval(das::SimFunction* function, vec4f* args) {
        depth++;
        const vec4f result = script->context().evalWithCatch(function, args);
        depth--;
        return result;
    }

    bool report_failure(pcstr function) {
        das::Context& ctx = script->context();
        const char* exception = ctx.getException();
        if (!exception) {
            return false;
        }
        logs::error("[das] %s: %s at %s: %s", name.c_str(), function, ctx.exceptionAt.describe().c_str(), exception);
        das_script::runtime_error(ctx);
        ctx.clearException();
        return true;
    }
};

das_missions_t& das_missions() {
    static das_missions_t inst;
    return inst;
}

void das_missions_t::load(pcstr scripts_folder) {
    files.clear();
    for (const std::string& file : das_script::files_in(missions_folder, scripts_folder)) {
        int id = no_mission;
        if (sscanf(file.c_str(), "m_%d_", &id) == 1) {
            files[id] = file.substr(0, file.rfind('.'));
        }
    }
    logs::info("[das] %d missions", (int)files.size());
}

void das_missions_t::shutdown() {
    programs.clear();
    files.clear();
    active = no_mission;
}

void das_missions_t::reload() {
    programs.clear();
}

std::vector<int> das_missions_t::ids() const {
    std::vector<int> result;
    for (const auto& [id, file] : files) {
        result.push_back(id);
    }
    return result;
}

das_mission_program* das_missions_t::program(int id) {
    const auto file = files.find(id);
    if (file == files.end()) {
        return nullptr;
    }
    const auto [it, added] = programs.try_emplace(id);
    if (!added) {
        return it->second.get();
    }

    auto loaded = std::make_unique<das_mission_program>();
    if (loaded->load(id, file->second)) {
        it->second = std::move(loaded);
        if (mission_script_t::js_exists(id)) {
            logs::warn("[das] the JS object mission%d is not used, %s replaces it", id, file->second.c_str());
        }
    }
    return it->second.get();
}

std::shared_ptr<const mission_script_t> das_missions_t::script(int id) {
    das_mission_program* mission = program(id);
    return mission ? mission->data : nullptr;
}

void das_missions_t::game_event(const xstring& name, const bvariant_map& payload) {
    das_mission_program* mission = program(active);
    if (!mission) {
        return;
    }
    const auto it = mission->events.find(name);
    if (it != mission->events.end()) {
        mission->call(*it->second, payload);
    }
}

xstring das_missions_t::goal_tooltip(int id) {
    das_mission_program* mission = program(id);
    return mission ? mission->call(mission->methods[xstring("goal_tooltip")], {}).as_str() : xstring();
}
