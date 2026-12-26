#include "daScript/daScript.h"
#include "daScript/simulate/interop.h"

#include "core/log.h"
#include "das/das_types.h"
#include "das/das_value.h"

#include <array>
#include <cstring>
#include <map>

namespace {

    constexpr int max_native_args = 8;

    struct SimNode_Native : das::SimNode_ExtFuncCallBase {
        SimNode_Native(const das::LineInfo& at, const char* name, const script_native* fn, das_value_type fn_result,
          const std::array<das_value_type, max_native_args>& fn_args)
          : SimNode_ExtFuncCallBase(at, name), native(fn), result(fn_result), args(fn_args) {}

        DAS_EVAL_ABI vec4f eval(das::Context& ctx) override {
            DAS_PROFILE_NODE
            vec4f raw[max_native_args];
            evalArgs(ctx, raw);
            std::array<bvariant, max_native_args> values;
            for (int i = 0; i < nArguments; i++) {
                values[i] = args[i].read(raw[i]);
            }
            return result.write(ctx, native->invoke(values.data()));
        }

        const script_native* native;
        das_value_type result;
        std::array<das_value_type, max_native_args> args;
    };

    class NativeFn : public das::BuiltInFunction {
    public:
        NativeFn(const char* das_name, const script_native& fn) : BuiltInFunction(das_name, fn.name), native(fn) {
            callBased = true;
            interopFn = true;
            das::vector<das::TypeDeclPtr> types = {das_value_type::declare(fn.result)};
            for (const script_type& arg : fn.args) {
                types.push_back(das_value_type::declare(arg));
            }
            result_type = das_value_type::of(types[0]);
            for (size_t i = 0; i < fn.args.size(); i++) {
                arg_types[i] = das_value_type::of(types[i + 1]);
            }
            constructInterop(types);
            setSideEffects(das::SideEffects::worstDefault);
        }

        das::SimNode* makeSimNode(das::Context& ctx, const das::vector<das::ExpressionPtr>&) override {
            const char* fn_name = ctx.code->allocateName(name);
            return ctx.code->makeNode<SimNode_Native>(at, fn_name, &native, result_type, arg_types);
        }

    private:
        const script_native& native;
        das_value_type result_type;
        std::array<das_value_type, max_native_args> arg_types;
    };

    das::string das_type_name(const script_type& type) {
        switch (type.kind) {
        case script_type_bool:
            return "bool";
        case script_type_uint:
            return "uint";
        case script_type_float:
            return "float";
        case script_type_string:
            return "string";
        case script_type_vec2i:
        case script_type_tile:
            return "int2";
        default:
            break;
        }
        const das::EnumerationPtr en = das_enum_for(*type.type);
        return en ? en->name : "int";
    }

    struct das_event_bindings {
        static const script_event* find(const char* name) {
            for (const script_event* event = script_event::tail; event; event = event->next) {
                if (!strcmp(event->name, name)) {
                    return event;
                }
            }
            return nullptr;
        }

        static vec4f emit(das::Context&, das::SimNode_CallBase* call, vec4f* args) {
            const das::TypeInfo* info = call->types[0];
            const char* data = das::cast<char*>::to(args[0]);
            const script_event* event = find(info->structType->name);
            if (!event) {
                logs::error("[das] no script event %s", info->structType->name);
                return v_zero();
            }

            bvariant_map::scoped values;
            for (uint32_t i = 0; i < info->structType->count; i++) {
                const das::VarInfo* field = info->structType->fields[i];
                const char* at = data + field->offset;
                bvariant& value = (*values)[xstring(das_field_name::from_das(field->name))];
                switch (field->type) {
                case das::Type::tBool:
                    value = bvariant(*(const bool*)at);
                    break;
                case das::Type::tInt:
                case das::Type::tEnumeration:
                    value = bvariant(*(const int32_t*)at);
                    break;
                case das::Type::tEnumeration16:
                    value = bvariant((int32_t)*(const int16_t*)at);
                    break;
                case das::Type::tEnumeration8:
                    value = bvariant((int32_t)*(const uint8_t*)at);
                    break;
                case das::Type::tUInt:
                    value = bvariant(*(const uint32_t*)at);
                    break;
                case das::Type::tFloat:
                    value = bvariant(*(const float*)at);
                    break;
                case das::Type::tInt2:
                    value = is_tile(*event, field->name)
                              ? bvariant(tile2i(((const int32_t*)at)[0], ((const int32_t*)at)[1]))
                              : bvariant(vec2i(((const int32_t*)at)[0], ((const int32_t*)at)[1]));
                    break;
                case das::Type::tString: {
                    const char* text = *(const char* const*)at;
                    value = bvariant(xstring(text ? text : ""));
                    break;
                }
                default:
                    break;
                }
            }
            event->emit(*values);
            return v_zero();
        }

        static bool is_tile(const script_event& event, const char* field) {
            for (const script_event_field& f : event.fields) {
                if (!strcmp(f.name, field)) {
                    return f.type.kind == script_type_tile;
                }
            }
            return false;
        }
    };

} // namespace

das_value_type das_value_type::of(const das::TypeDecl* decl) {
    das_value_type result;
    result.type = decl ? decl->baseType : das::Type::tVoid;
    if (decl && decl->enumType) {
        const das::Type base = decl->enumType->baseType;
        result.is_unsigned = base == das::Type::tUInt8 || base == das::Type::tUInt16 || base == das::Type::tUInt;
    }
    return result;
}

das::TypeDeclPtr das_value_type::declare(const script_type& type) {
    switch (type.kind) {
    case script_type_bool:
        return new das::TypeDecl(das::Type::tBool, das::LineInfo());
    case script_type_uint:
        return new das::TypeDecl(das::Type::tUInt, das::LineInfo());
    case script_type_float:
        return new das::TypeDecl(das::Type::tFloat, das::LineInfo());
    case script_type_string:
        return new das::TypeDecl(das::Type::tString, das::LineInfo());
    case script_type_vec2i:
    case script_type_tile:
        return new das::TypeDecl(das::Type::tInt2, das::LineInfo());
    case script_type_int:
        if (das::EnumerationPtr en = das_enum_for(*type.type)) {
            return en->makeEnumType();
        }
        return new das::TypeDecl(das::Type::tInt, das::LineInfo());
    default:
        return new das::TypeDecl(das::Type::tVoid, das::LineInfo());
    }
}

bool das_value_type::supported() const {
    using das::Type;
    switch (type) {
    case Type::tVoid:
    case Type::tBool:
    case Type::tInt:
    case Type::tUInt:
    case Type::tFloat:
    case Type::tString:
    case Type::tInt2:
    case Type::tEnumeration:
    case Type::tEnumeration8:
    case Type::tEnumeration16:
        return true;
    default:
        return false;
    }
}

bvariant das_value_type::read(vec4f value) const {
    using das::cast;
    using das::Type;
    switch (type) {
    case Type::tBool:
        return bvariant(cast<bool>::to(value));
    case Type::tInt:
    case Type::tEnumeration:
        return bvariant(cast<int32_t>::to(value));
    case Type::tEnumeration8:
        return bvariant(is_unsigned ? (int32_t)cast<uint8_t>::to(value) : (int32_t)cast<int8_t>::to(value));
    case Type::tEnumeration16:
        return bvariant(is_unsigned ? (int32_t)cast<uint16_t>::to(value) : (int32_t)cast<int16_t>::to(value));
    case Type::tUInt:
        return bvariant(cast<uint32_t>::to(value));
    case Type::tFloat:
        return bvariant(cast<float>::to(value));
    case Type::tInt2: {
        const das::int2 point = cast<das::int2>::to(value);
        return bvariant(vec2i(point.x, point.y));
    }
    case Type::tString: {
        const char* text = cast<char*>::to(value);
        return bvariant(xstring(text ? text : ""));
    }
    default:
        return {};
    }
}

vec4f das_value_type::write(das::Context& ctx, const bvariant& value) const {
    using das::cast;
    using das::Type;
    const auto number = [&]() -> int32_t {
        switch (value.value_type()) {
        case bvariant::etype_bool:
            return value.as_bool() ? 1 : 0;
        case bvariant::etype_u16:
            return value.as_u16();
        case bvariant::etype_uint32:
            return (int32_t)value.as_uint32();
        case bvariant::etype_float:
            return (int32_t)value.as_float();
        case bvariant::etype_int32:
            return value.as_int32();
        default:
            return 0;
        }
    };
    switch (type) {
    case Type::tBool:
        return cast<bool>::from(value.to_bool());
    case Type::tInt:
    case Type::tEnumeration:
        return cast<int32_t>::from(number());
    case Type::tEnumeration8:
        return is_unsigned ? cast<uint8_t>::from((uint8_t)number()) : cast<int8_t>::from((int8_t)number());
    case Type::tEnumeration16:
        return is_unsigned ? cast<uint16_t>::from((uint16_t)number()) : cast<int16_t>::from((int16_t)number());
    case Type::tUInt:
        return cast<uint32_t>::from((uint32_t)number());
    case Type::tFloat:
        return cast<float>::from(value.is_float() ? value.as_float() : (float)number());
    case Type::tInt2: {
        if (value.is_tile2i()) {
            const tile2i& tile = value.as_tile2i();
            return cast<das::int2>::from(das::int2(tile.x(), tile.y()));
        }
        const vec2i point = value.vec2i_or_def({0, 0});
        return cast<das::int2>::from(das::int2(point.x, point.y));
    }
    case Type::tString: {
        if (!value.is_str() || value.as_str().empty()) {
            return cast<char*>::from(nullptr);
        }
        const xstring& text = value.as_str();
        return cast<char*>::from(ctx.allocateString(text.c_str(), (uint32_t)strlen(text.c_str()), nullptr));
    }
    default:
        return v_zero();
    }
}

das::string das_script_events_source() {
    std::map<std::string, const script_event*> events;
    for (const script_event* event = script_event::tail; event; event = event->next) {
        events.emplace(event->name, event);
    }

    das::string text = "module script_events\n\nrequire engine_natives\n\n";
    for (const auto& [name, event] : events) {
        text += "struct " + das::string(name.c_str()) + " {\n";
        for (const script_event_field& field : event->fields) {
            if (field.type.kind != script_type_unsupported) {
                text += das::string("    ") + das_field_name::to_das(field.name) + " : " + das_type_name(field.type)
                        + "\n";
            }
        }
        text += "}\n\n";
        text += "function emit(event : " + das::string(name.c_str()) + ") {\n    emit_script_event(event)\n}\n\n";
    }
    return text;
}

class Module_AkhenatenNative : public das::Module {
public:
    Module_AkhenatenNative() : Module("engine_natives") {}

    bool initDependencies() override {
        if (initialized) {
            return true;
        }
        das::Module* game = Module::require("akhenaten");
        if (!game || !game->initDependencies()) {
            return false;
        }
        initialized = true;

        das::ModuleLibrary lib(this);
        lib.addBuiltInModule();
        addBuiltinDependency(lib, game);

        int count = 0;
        for (const script_native* native = script_native::tail; native; native = native->next) {
            if ((int)native->args.size() > max_native_args) {
                logs::error("[das] native %s has too many arguments", native->name);
                continue;
            }
            const char* name = native->name;
            while (*name == '_') {
                name++;
            }
            count += addFunction(new NativeFn(name, *native), true) ? 1 : 0;
        }
        logs::info("[das] %d native functions", count);

        das::addInterop<das_event_bindings::emit, void, vec4f>(*this, lib, "emit_script_event",
          das::SideEffects::worstDefault, "das_event_bindings::emit")
          ->arg("event");
        return true;
    }

private:
    bool initialized = false;
};
REGISTER_MODULE(Module_AkhenatenNative);
