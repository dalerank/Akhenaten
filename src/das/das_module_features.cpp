#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "das/das_types.h"
#include "game/game_config.h"

namespace {

    struct das_feature_bindings {
        static bool enabled(const char* name) {
            const game_features::game_feature* feature = game_features::find(xstring(name ? name : ""));
            return feature && feature->to_bool();
        }

        static void set_enabled(const char* name, bool value) {
            if (game_features::game_feature* feature = game_features::find(xstring(name ? name : ""))) {
                feature->set(value);
            }
        }

        static void add_group(const char* id, const char* title, const das::TArray<char*>& features) {
            game_features::add_group(id ? id : "", title ? title : "", das_strings<xstring>(features));
        }

        static das::TypeDeclPtr all_features(das::Module& module) {
            auto* type = new das::TypeDecl(das::Type::tPointer, das::LineInfo());
            type->firstType = new das::TypeDecl(das::Type::tHandle, das::LineInfo());
            type->firstType->annotation = (das::TypeAnnotation*)module.findAnnotation("GameFeatures");
            type->firstType->constant = true;
            type->constant = true;
            return type;
        }

        static void add_variable(das::Module& module) {
            auto* none = new das::ExprConstPtr(das::LineInfo());
            none->ptrType = all_features(module)->firstType;
            none->type = all_features(module);
            none->constexpression = true;

            auto* variable = new das::Variable();
            variable->name = "game_feature";
            variable->type = all_features(module);
            variable->init = none;
            variable->initStackSize = sizeof(das::Prologue);
            module.addVariable(variable);
        }
    };

} // namespace

namespace das {

    struct SimNode_FeatureEnabled : SimNode_ExtFuncCallBase {
        SimNode_FeatureEnabled(const LineInfo& at, const char* name, game_features::game_feature* f)
          : SimNode_ExtFuncCallBase(at, name), feature(f) {}

        DAS_EVAL_ABI vec4f eval(Context&) override {
            DAS_PROFILE_NODE
            return cast<bool>::from(feature->to_bool());
        }

        game_features::game_feature* feature;
    };

    struct SimNode_SetFeature : SimNode_FeatureEnabled {
        using SimNode_FeatureEnabled::SimNode_FeatureEnabled;

        DAS_EVAL_ABI vec4f eval(Context& context) override {
            DAS_PROFILE_NODE
            vec4f args[2];
            evalArgs(context, args);
            if (!context.stopFlags) {
                feature->set(cast<bool>::to(args[1]));
            }
            return v_zero();
        }
    };

    template <typename Node>
    struct FeatureFunction : BuiltInFunction {
        FeatureFunction(const string& name, game_features::game_feature* f, const vector<TypeDeclPtr>& types,
          SideEffects effects)
          : BuiltInFunction(name.c_str(), name.c_str()), feature(f) {
            callBased = true;
            constructExternal(types);
            setSideEffects(effects);
        }

        SimNode* makeSimNode(Context& context, const vector<ExpressionPtr>&) override {
            return context.code->makeNode<Node>(at, context.code->allocateName(name), feature);
        }

        game_features::game_feature* feature;
    };

} // namespace das

void das_bind_features(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_feature_bindings;

    module.addAnnotation(new DummyTypeAnnotation("GameFeatures", "GameFeatures", 1, 1));
    B::add_variable(module);
    for (game_features::game_feature* feature : game_features::all()) {
        if (feature->type() != setting_bool) {
            continue;
        }
        const string property = string(".`") + feature->name.c_str();
        module.addFunction(new FeatureFunction<SimNode_FeatureEnabled>(property, feature,
          {new TypeDecl(Type::tBool, LineInfo()), B::all_features(module)}, SideEffects::accessExternal));
        module.addFunction(new FeatureFunction<SimNode_SetFeature>(property + "`clone", feature,
          {new TypeDecl(Type::tVoid, LineInfo()), B::all_features(module), new TypeDecl(Type::tBool, LineInfo())},
          SideEffects::modifyExternal));
    }

    addExtern<DAS_BIND_FUN(B::enabled)>(module, lib, "feature_enabled", SideEffects::accessExternal, "B::enabled")
      ->args({"name"});
    addExtern<DAS_BIND_FUN(B::set_enabled)>(module, lib, "set_feature_enabled", SideEffects::modifyExternal,
      "B::set_enabled")
      ->args({"name", "value"});
    addExtern<DAS_BIND_FUN(B::add_group)>(module, lib, "add_feature_group", SideEffects::modifyExternal, "B::add_group")
      ->args({"id", "title", "features"});
}
