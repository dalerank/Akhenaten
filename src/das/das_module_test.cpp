#include "daScript/daScript.h"
#include "daScript/simulate/interop.h"

#include "core/log.h"
#include "das/das_native.h"
#include "das/das_script.h"
#include "das/das_test.h"
#include "das/das_types.h"
#include "das/das_value.h"
#include "das/das_vm.h"

#include <cstring>
#include <map>
#include <string>
#include <vector>

namespace {

    struct SimNode_TestNative : SimNode_Native {
        using SimNode_Native::SimNode_Native;

        DAS_EVAL_ABI vec4f eval(das::Context& ctx) override {
            DAS_PROFILE_NODE
            das_tests().check_time(ctx, debugInfo);
            const bvariant value = invoke(ctx);
            if (native->result.kind == script_type_any && !holds(value)) {
                ctx.throw_error_at(debugInfo, "%s: the value is %s", extFnName, value.debug_str().c_str());
            }
            return result.write(ctx, value);
        }

        bool holds(const bvariant& value) const {
            const bool whole = value.is_int32() || value.is_uint32() || value.is_u16();
            switch (result.type) {
            case das::Type::tBool:
                return value.is_bool();
            case das::Type::tInt:
                return whole;
            case das::Type::tFloat:
                return whole || value.is_float();
            case das::Type::tString:
                return value.is_str();
            case das::Type::tInt2:
                return value.is_vec2i() || value.is_tile2i();
            default:
                return false;
            }
        }
    };

    struct SimNode_ObjectField : das::SimNode_ExtFuncCallBase {
        SimNode_ObjectField(const das::LineInfo& at, const char* name, const script_field* object_field,
          das_value_type value_type)
          : SimNode_ExtFuncCallBase(at, name), field(object_field), type(value_type) {}

        DAS_EVAL_ABI vec4f eval(das::Context& ctx) override {
            DAS_PROFILE_NODE
            if (nArguments == 0) {
                return type.write(ctx, field->read(field->address));
            }
            vec4f raw[1];
            evalArgs(ctx, raw);
            field->write(field->address, type.read(raw[0]));
            return v_zero();
        }

        const script_field* field;
        das_value_type type;
    };

    class ObjectFieldFn : public das::BuiltInFunction {
    public:
        ObjectFieldFn(const std::string& das_name, const script_field& object_field, bool setter)
          : BuiltInFunction(das_name.c_str(), object_field.name.c_str()), field(object_field) {
            callBased = true;
            interopFn = true;
            das::TypeDeclPtr type = das_value_type::declare(field.type);
            value_type = das_value_type::of(type);
            das::vector<das::TypeDeclPtr> types = {type};
            if (setter) {
                types = {new das::TypeDecl(das::Type::tVoid, das::LineInfo()), type};
            }
            constructInterop(types);
            setSideEffects(das::SideEffects::worstDefault);
        }

        das::SimNode* makeSimNode(das::Context& ctx, const das::vector<das::ExpressionPtr>&) override {
            const char* fn_name = ctx.code->allocateName(name);
            return ctx.code->makeNode<SimNode_ObjectField>(at, fn_name, &field, value_type);
        }

    private:
        const script_field& field;
        das_value_type value_type;
    };

    struct SimNode_GameCall : das::SimNode_ExtFuncCallBase {
        using arg_types = std::vector<das_value_type>;

        SimNode_GameCall(const das::LineInfo& at, const char* name, das_value_type fn_result, const arg_types* fn_args)
          : SimNode_ExtFuncCallBase(at, name), result(fn_result), args(fn_args) {}

        DAS_EVAL_ABI vec4f eval(das::Context& ctx) override {
            DAS_PROFILE_NODE
            das_tests().check_time(ctx, debugInfo);
            std::vector<vec4f> raw(args->size() + 1);
            evalArgs(ctx, raw.data());
            std::vector<bvariant> values;
            for (size_t i = 0; i < args->size(); i++) {
                values.push_back((*args)[i].read(raw[i]));
            }
            return result.write(ctx, das_vm().script_call(extFnName, values.data(), values.size()));
        }

        das_value_type result;
        const arg_types* args;
    };

    class GameCallFn : public das::BuiltInFunction {
    public:
        explicit GameCallFn(const das::Function& fn) : BuiltInFunction(fn.name.c_str(), fn.name.c_str()) {
            callBased = true;
            interopFn = true;
            das::vector<das::TypeDeclPtr> types = {declare(fn.result)};
            for (const das::VariablePtr& arg : fn.arguments) {
                types.push_back(declare(arg->type));
                arg_types.push_back(das_value_type::of(types.back()));
            }
            result_type = das_value_type::of(types[0]);
            constructInterop(types);
            for (size_t i = 0; i < fn.arguments.size(); i++) {
                arguments[i]->name = fn.arguments[i]->name;
            }
            setSideEffects(das::SideEffects::worstDefault);
        }

        das::SimNode* makeSimNode(das::Context& ctx, const das::vector<das::ExpressionPtr>&) override {
            const char* fn_name = ctx.code->allocateName(name);
            return ctx.code->makeNode<SimNode_GameCall>(at, fn_name, result_type, &arg_types);
        }

    private:
        static das::TypeDeclPtr declare(const das::TypeDecl* type) {
            if (type->enumType) {
                return type->enumType->module && type->enumType->module->builtIn
                         ? type->enumType->makeEnumType()
                         : new das::TypeDecl(das::Type::tInt, das::LineInfo());
            }
            return new das::TypeDecl(type->baseType, das::LineInfo());
        }

        das_value_type result_type;
        std::vector<das_value_type> arg_types;
    };

    struct das_test_bindings {
        static bool pass_check() { return das_tests().pass_check(); }
        static bool fail_check(const char* what, das::Context* ctx, das::LineInfoArg* at) {
            return das_tests().fail_check(what, *ctx, *at);
        }

        static vec4f call_record_native(das::Context& ctx, das::SimNode_CallBase* call, vec4f* args) {
            const char* name = das::cast<char*>::to(args[0]);
            const das::TypeInfo* info = call->types[1];
            for (const script_record_native* fn = script_record_native::tail; fn; fn = fn->next) {
                if (name && !strcmp(das_native_name(fn->name), name)) {
                    if (info->type != das::Type::tStructure) {
                        break;
                    }
                    bvariant_map::scoped values;
                    das_struct_values(*info->structType, das::cast<char*>::to(args[1]), *values);
                    return das::cast<int32_t>::from(fn->invoke(*values).int32_or_def(0));
                }
            }
            ctx.throw_error_at(call->debugInfo, "no native %s that takes a record", name ? name : "");
            return v_zero();
        }
    };

    struct any_kind {
        script_type type;
        pcstr suffix;

        static const std::vector<any_kind>& all() {
            static const std::vector<any_kind> kinds = {
              {script_type::of<bool>(), "_bool"},
              {script_type::of<int>(), "_int"},
              {script_type::of<float>(), "_float"},
              {script_type::of<xstring>(), "_string"},
              {script_type::of<vec2i>(), "_point"},
            };
            return kinds;
        }
    };

} // namespace

class Module_AkhenatenTest : public das::Module {
public:
    Module_AkhenatenTest() : Module(das_tests_t::natives_module) {}

    bool initDependencies() override {
        if (initialized) {
            return true;
        }
        das::Module* game = Module::require("akhenaten");
        das::Module* natives = Module::require("engine_natives");
        if (!game || !game->initDependencies() || !natives || !natives->initDependencies()) {
            return false;
        }
        initialized = true;

        das::ModuleLibrary lib(this);
        lib.addBuiltInModule();
        addBuiltinDependency(lib, game);
        addBuiltinDependency(lib, natives);

        for (const script_native* native = script_native::test_tail; native; native = native->next) {
            add_native(*native);
        }

        for (const script_object* object = script_object::tail; object; object = object->next) {
            object->add_fields(fields[object->name]);
        }
        for (const auto& [object, object_fields] : fields) {
            for (const script_field& field : object_fields) {
                const std::string name = std::string(das_native_name(object.c_str())) + "_" + field.name;
                if (!has_getter(*game, name) && !has_getter(*natives, name)) {
                    addFunction(new ObjectFieldFn(name, field, false), true);
                }
                addFunction(new ObjectFieldFn("set_" + name, field, true), true);
            }
        }

        using B = das_test_bindings;
        das::addExtern<DAS_BIND_FUN(B::pass_check)>(*this, lib, "pass_check", das::SideEffects::modifyExternal,
          "B::pass_check");
        das::addExtern<DAS_BIND_FUN(B::fail_check)>(*this, lib, "fail_check", das::SideEffects::modifyExternal,
          "B::fail_check")
          ->args({"what", "context", "at"});
        das::addInterop<B::call_record_native, int32_t, const char*, vec4f>(*this, lib, "call_record_native",
          das::SideEffects::worstDefault, "B::call_record_native")
          ->args({"name", "record"});
        return true;
    }

private:
    static bool has_getter(das::Module& module, const std::string& name) {
        for (const das::FunctionPtr& fn : module.functions.each()) {
            if (fn->arguments.empty() && !name.compare(fn->name.c_str())) {
                return true;
            }
        }
        return false;
    }

    void add_native(const script_native& native) {
        const std::string name = das_native_name(native.name);
        std::vector<das_native_signature> signatures = {{native.result, {}}};
        for (const script_type& arg : native.args) {
            std::vector<das_native_signature> wider;
            for (const das_native_signature& signature : signatures) {
                for (const any_kind& kind : any_kind::all()) {
                    das_native_signature next = signature;
                    next.args.push_back(arg.kind == script_type_any ? kind.type : arg);
                    wider.push_back(next);
                    if (arg.kind != script_type_any) {
                        break;
                    }
                }
            }
            signatures = wider;
        }
        for (const das_native_signature& signature : signatures) {
            if (signature.args.size() > das_native_signature::max_args) {
                logs::error("[das] native %s has too many arguments", native.name);
                return;
            }
            if (signature.result.kind != script_type_any) {
                addFunction(new das_native_fn<SimNode_TestNative>(name, native, signature), true);
                continue;
            }
            for (const any_kind& kind : any_kind::all()) {
                addFunction(
                  new das_native_fn<SimNode_TestNative>(name + kind.suffix, native, {kind.type, signature.args}), true);
            }
        }
    }

    std::map<std::string, std::vector<script_field>> fields;
    bool initialized = false;
};
REGISTER_MODULE(Module_AkhenatenTest);

class Module_AkhenatenGameCalls : public das::Module {
public:
    Module_AkhenatenGameCalls() : Module(das_tests_t::game_calls_module) {}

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
        return true;
    }

private:
    bool initialized = false;
};
REGISTER_MODULE(Module_AkhenatenGameCalls);

void das_tests_t::bind_game_calls(das_script& game) {
    das::Module* module = das::Module::require(game_calls_module);
    if (!module || !module->initDependencies()) {
        return;
    }
    game.foreach_function([&](const das::Function& fn) {
        for (const das::AnnotationDeclarationPtr& decl : fn.annotations) {
            if (decl->annotation && decl->annotation->name == "script_call") {
                module->addFunction(new GameCallFn(fn), true);
            }
        }
    });
    module->gc_collect(&das::gc_root::gc_get_thread_root());
}
