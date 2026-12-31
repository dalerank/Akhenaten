#include "daScript/daScript.h"

#include "das/das_types.h"
#include "das/das_value.h"

namespace das {

    struct ScriptHooks : ModuleGroupUserData {
        ScriptHooks() : ModuleGroupUserData("akhenaten_script_calls") {}
        das_map<string, string> functions;

        static ScriptHooks& of(ModuleGroup& group) {
            auto* hooks = static_cast<ScriptHooks*>(group.getUserData("akhenaten_script_calls"));
            if (!hooks) {
                hooks = new ScriptHooks();
                group.setUserData(hooks);
            }
            return *hooks;
        }
    };

    struct ScriptHookAnnotation : FunctionAnnotation {
        explicit ScriptHookAnnotation(const char* annotation) : FunctionAnnotation(annotation) {}

        virtual bool check(const Function& func, ModuleGroup& group, string& err) const = 0;

        bool apply(const FunctionPtr& func, ModuleGroup&, AnnotationArgumentList& args, string& err) override {
            if (!args.empty()) {
                err = name + " takes no arguments";
                return false;
            }
            func->exports = true;
            return true;
        }

        bool finalize(const FunctionPtr& func, ModuleGroup& group, AnnotationArgumentList&,
          const AnnotationArgumentList&, string& err) override {
            if (func->isClassMethod || func->classParent || func->lambda || func->generator) {
                err = name + ": " + func->name + " must be a top-level function";
                return false;
            }
            return check(*func, group, err);
        }

        bool apply(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, string& err) override {
            err = name + " is not supported for blocks";
            return false;
        }

        bool finalize(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }
    };

    struct OnEventAnnotation : ScriptHookAnnotation {
        OnEventAnnotation() : ScriptHookAnnotation("on_event") {}

        bool check(const Function& func, ModuleGroup&, string& err) const override {
            const bool no_result = !func.result || func.result->isVoid();
            if (!no_result || func.arguments.size() != 1 || !func.arguments[0]->type->isStructure()) {
                err = "on_event: " + func.name + " must be (ev : <event>) : void";
                return false;
            }
            const char* event = func.arguments[0]->type->structType->name.c_str();
            if (!das_find_script_event(event)) {
                err = "on_event: " + func.name + ": " + event + " is not an event from game/script_events";
                return false;
            }
            return true;
        }
    };

    struct ScriptCallAnnotation : ScriptHookAnnotation {
        ScriptCallAnnotation() : ScriptHookAnnotation("script_call") {}

        bool check(const Function& func, ModuleGroup& group, string& err) const override {
            if (!das_value_type::of(func.result).supported()) {
                err = "script_call: " + func.name + " returns " + func.result->describe() + ", scripts cannot take it";
                return false;
            }
            for (const VariablePtr& arg : func.arguments) {
                if (!das_value_type::of(arg->type).supported()) {
                    err = "script_call: " + func.name + ": scripts cannot pass " + arg->name;
                    return false;
                }
            }
            const string full = (func.module ? func.module->name + "::" : string()) + func.name;
            const auto it = ScriptHooks::of(group).functions.emplace(func.name, full).first;
            if (it->second != full) {
                err = "script_call: " + func.name + " is already defined by " + it->second;
                return false;
            }
            return true;
        }
    };

    struct OnLoadAnnotation : ScriptHookAnnotation {
        OnLoadAnnotation() : ScriptHookAnnotation("on_load") {}

        bool check(const Function& func, ModuleGroup&, string& err) const override {
            if ((func.result && !func.result->isVoid()) || !func.arguments.empty()) {
                err = "on_load: " + func.name + " must be () : void";
                return false;
            }
            return true;
        }
    };

    struct DebugOverlayAnnotation : ScriptHookAnnotation {
        DebugOverlayAnnotation() : ScriptHookAnnotation("debug_overlay") {}

        bool check(const Function& func, ModuleGroup&, string& err) const override {
            const bool draws_screen = func.arguments.empty();
            const bool draws_tile = func.arguments.size() == 2 && func.arguments[0]->type->baseType == Type::tHandle
                                    && func.arguments[0]->type->annotation->name == "Tile"
                                    && func.arguments[1]->type->baseType == Type::tInt2;
            const bool draws_figure = func.arguments.size() == 1 && func.arguments[0]->type->baseType == Type::tHandle
                                      && func.arguments[0]->type->annotation->name == "Figure";
            if ((func.result && !func.result->isVoid()) || (!draws_screen && !draws_tile && !draws_figure)) {
                err = "debug_overlay: " + func.name
                      + " must be (tile : Tile; pixel : int2), (var f : Figure) or () : void";
                return false;
            }
            return true;
        }
    };

} // namespace das

void das_bind_hooks(das::Module& module) {
    module.addAnnotation(new das::OnEventAnnotation());
    module.addAnnotation(new das::ScriptCallAnnotation());
    module.addAnnotation(new das::OnLoadAnnotation());
    module.addAnnotation(new das::DebugOverlayAnnotation());
}
