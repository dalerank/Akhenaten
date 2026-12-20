#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_static_params.h"
#include "city/labor_category.h"
#include "core/animation.h"
#include "core/image_groups.h"
#include "core/log.h"
#include "das/das_types.h"
#include "game/difficulty.h"
#include "game/resource.h"

#include <map>
#include <string>
#include <typeindex>

using overlay_anims_t = std::unordered_map<xstring, building_overlay_anim>;
using int8_list = svector<int8_t, 6>;

MAKE_TYPE_FACTORY(xstring, xstring);
MAKE_TYPE_FACTORY(vec2i, vec2i);
MAKE_TYPE_FACTORY(int_dcy, int_dcy);
MAKE_TYPE_FACTORY(int8_list, int8_list);
MAKE_TYPE_FACTORY(animations_t, animations_t);
MAKE_TYPE_FACTORY(overlay_anims_t, overlay_anims_t);
MAKE_TYPE_FACTORY(animation_t, animation_t);
MAKE_TYPE_FACTORY(building_overlay_anim, building_overlay_anim);
MAKE_TYPE_FACTORY(building_static_params, building_static_params);

namespace {

    struct das_config_bindings {
        static void assign_xstring(xstring& to, const char* value) {
            to = (value && *value) ? xstring(value) : xstring();
        }
        static void assign_vec2i(vec2i& to, das::int2 value) {
            to.x = value.x;
            to.y = value.y;
        }

        template <typename C>
        static C& values(C& list) {
            return list;
        }

        static svector<int, 5>& values(int_dcy& d) { return d.value; }

        template <typename C>
        static void assign(C& list, std::initializer_list<int32_t> items) {
            auto& v = values(list);
            using item_t = typename std::decay_t<decltype(v)>::value_type;
            v.clear();
            for (int32_t item : items) {
                v.push_back(item_t(item));
            }
        }

        template <typename C>
        static void set1(C& l, int32_t a) {
            assign(l, {a});
        }
        template <typename C>
        static void set2(C& l, int32_t a, int32_t b) {
            assign(l, {a, b});
        }
        template <typename C>
        static void set3(C& l, int32_t a, int32_t b, int32_t c) {
            assign(l, {a, b, c});
        }
        template <typename C>
        static void set4(C& l, int32_t a, int32_t b, int32_t c, int32_t d) {
            assign(l, {a, b, c, d});
        }
        template <typename C>
        static void set5(C& l, int32_t a, int32_t b, int32_t c, int32_t d, int32_t e) {
            assign(l, {a, b, c, d, e});
        }
        template <typename C>
        static void set6(C& l, int32_t a, int32_t b, int32_t c, int32_t d, int32_t e, int32_t f) {
            assign(l, {a, b, c, d, e, f});
        }

        static animation_t& animations_add(animations_t& anims, const char* key) {
            const xstring name(key ? key : "");
            animation_t& anim = anims.data[name];
            anim = animation_t{};
            anim.key = name;
            return anim;
        }

        static const building_static_params& building_params(const building& b) { return b.params(); }

        static building_overlay_anim& overlay_anims_add(overlay_anims_t& anims, const char* key) {
            const xstring name(key ? key : "");
            building_overlay_anim& anim = anims[name];
            anim = building_overlay_anim{};
            anim.key = name;
            return anim;
        }
    };

} // namespace

namespace das {

    struct ConfigStructAnnotation : BasicStructureAnnotation {
        ConfigStructAnnotation(const config_reflect::struct_info& info, const string& name, ModuleLibrary& ml)
          : BasicStructureAnnotation(name, info.name, &ml), size(info.size), align(info.align) {}

        size_t getSizeOf() const override { return size; }
        size_t getAlignOf() const override { return align; }

        size_t size;
        size_t align;
    };

    struct XStringAnnotation : ManagedStructureAnnotation<xstring, false, false> {
        XStringAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("xstring", ml) {}
    };

    struct Vec2iAnnotation : ManagedStructureAnnotation<vec2i, false, false> {
        Vec2iAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("vec2i", ml) {
            addField<DAS_BIND_MANAGED_FIELD(x)>("x", "x");
            addField<DAS_BIND_MANAGED_FIELD(y)>("y", "y");
        }
    };

    struct IntDcyAnnotation : ManagedStructureAnnotation<int_dcy, false, false> {
        IntDcyAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("int_dcy", ml) {}
    };

    struct Int8ListAnnotation : ManagedStructureAnnotation<int8_list, false, false> {
        Int8ListAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("int8_list", ml) {}
    };

    struct AnimationsAnnotation : ManagedStructureAnnotation<animations_t, false, false> {
        AnimationsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("animations_t", ml) {}
    };

    struct OverlayAnimsAnnotation : ManagedStructureAnnotation<overlay_anims_t, false, false> {
        OverlayAnimsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("overlay_anims_t", ml) {}
    };

    struct ConfigTypes {
        Module& module;
        ModuleLibrary& lib;
        std::map<string, ConfigStructAnnotation*> structs;
        std::map<std::type_index, TypeAnnotation*> custom;

        static string das_name(pcstr cpp_name) {
            string name = cpp_name;
            for (size_t at = name.find("::"); at != string::npos; at = name.find("::")) {
                name.replace(at, 2, "_");
            }
            return name;
        }

        ConfigStructAnnotation* bind(const config_reflect::struct_info* info) {
            if (!info) {
                return nullptr;
            }
            const string name = das_name(info->name);
            if (auto it = structs.find(name); it != structs.end()) {
                return it->second;
            }
            auto* ann = new ConfigStructAnnotation(*info, name, lib);
            structs.emplace(name, ann);
            for (const config_reflect::field_info& field : info->fields) {
                if (TypeDeclPtr type = field_type(field)) {
                    ann->addFieldEx(field.name, field.name, field.offset, type);
                }
            }
            module.addAnnotation(ann);
            return ann;
        }

        TypeDeclPtr field_type(const config_reflect::field_info& field) {
            using namespace config_reflect;
            switch (field.kind) {
            case kind_bool:
                return new TypeDecl(Type::tBool, LineInfo());
            case kind_float:
                return new TypeDecl(field.size == 8 ? Type::tDouble : Type::tFloat, LineInfo());
            case kind_int:
                return new TypeDecl(field.size == 1   ? Type::tInt8
                                    : field.size == 2 ? Type::tInt16
                                    : field.size == 8 ? Type::tInt64
                                                      : Type::tInt,
                  LineInfo());
            case kind_uint:
                return new TypeDecl(field.size == 1   ? Type::tUInt8
                                    : field.size == 2 ? Type::tUInt16
                                    : field.size == 8 ? Type::tUInt64
                                                      : Type::tUInt,
                  LineInfo());
            case kind_struct:
                if (ConfigStructAnnotation* nested = bind(field.nested)) {
                    return handle(nested);
                }
                return nullptr;
            case kind_custom:
                if (auto it = custom.find(std::type_index(*field.custom)); it != custom.end()) {
                    return handle(it->second);
                }
                return nullptr;
            }
            return nullptr;
        }

        static TypeDeclPtr handle(TypeAnnotation* ann) {
            auto* type = new TypeDecl(Type::tHandle, LineInfo());
            type->annotation = ann;
            return type;
        }

        template <typename T, typename A>
        void add_custom() {
            auto* ann = new A(lib);
            module.addAnnotation(ann);
            custom.emplace(std::type_index(typeid(T)), ann);
        }
    };

    template <typename C, int N>
    static void add_list_setters(Module& module, ModuleLibrary& lib) {
        using B = das_config_bindings;
        const auto side = SideEffects::modifyArgument;
        addExtern<DAS_BIND_FUN(B::set1<C>)>(module, lib, "set", side, "set1")->args({"list", "a"});
        addExtern<DAS_BIND_FUN(B::set2<C>)>(module, lib, "set", side, "set2")->args({"list", "a", "b"});
        addExtern<DAS_BIND_FUN(B::set3<C>)>(module, lib, "set", side, "set3")->args({"list", "a", "b", "c"});
        addExtern<DAS_BIND_FUN(B::set4<C>)>(module, lib, "set", side, "set4")->args({"list", "a", "b", "c", "d"});
        addExtern<DAS_BIND_FUN(B::set5<C>)>(module, lib, "set", side, "set5")->args({"list", "a", "b", "c", "d", "e"});
        if constexpr (N >= 6) {
            addExtern<DAS_BIND_FUN(B::set6<C>)>(module, lib, "set", side, "set6")
              ->args({"list", "a", "b", "c", "d", "e", "f"});
        }
    }

    struct EnumConstants {
        static Module*& target() {
            static Module* module = nullptr;
            return module;
        }

        static bool is_identifier(pcstr name) {
            if (!name || !(isalpha((unsigned char)*name) || *name == '_')) {
                return false;
            }
            for (pcstr c = name; *c; c++) {
                if (!isalnum((unsigned char)*c) && *c != '_') {
                    return false;
                }
            }
            return true;
        }

        static void add(int id, pcstr name) {
            Module* module = target();
            if (!module || !is_identifier(name)) {
                return;
            }
            const VariablePtr existing = module->findVariable(name);
            if (!existing) {
                addConstant(*module, name, (int32_t)id);
                return;
            }
            const auto* value = existing->init && existing->init->rtti_isConstant()
                                  ? static_cast<const ExprConst*>(existing->init)
                                  : nullptr;
            if (value && value->baseType == Type::tInt && static_cast<const ExprConstInt*>(value)->getValue() != id) {
                logs::warn("[das] constant %s is %d, another enum gives it %d (kept the first)", name,
                  static_cast<const ExprConstInt*>(value)->getValue(), id);
            }
        }

        static void add_all(Module& module) {
            target() = &module;
            for (config::EnumIterator* s = config::EnumIterator::tail; s; s = s->next) {
                s->func({&EnumConstants::add});
            }
            static const e_labor_category_tokens_t labor_tokens;
            for (int value = LABOR_CATEGORY_FOOD_PRODUCTION; value < LABOR_CATEGORY_SIZE; value++) {
                add(value, labor_tokens.name((e_labor_category)value));
            }
            target() = nullptr;
        }
    };

} // namespace das

void das_bind_config(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;

    ConfigTypes types{module, lib};
    types.add_custom<xstring, XStringAnnotation>();
    types.add_custom<vec2i, Vec2iAnnotation>();
    types.add_custom<int_dcy, IntDcyAnnotation>();
    types.add_custom<int8_list, Int8ListAnnotation>();
    types.add_custom<animations_t, AnimationsAnnotation>();
    types.add_custom<overlay_anims_t, OverlayAnimsAnnotation>();
    types.bind(config_reflect::reflect<animation_t>::info<>());
    types.bind(config_reflect::reflect<building_overlay_anim>::info<>());
    types.bind(config_reflect::reflect<building_static_params>::info<>());

    EnumConstants::add_all(module);

    addExtern<DAS_BIND_FUN(das_config_bindings::building_params), SimNode_ExtFuncCallRef>(module, lib, "params",
      SideEffects::accessExternal, "das_config_bindings::building_params")
      ->args({"b"});

    addExtern<DAS_BIND_FUN(das_config_bindings::assign_xstring)>(module, lib, "=", SideEffects::modifyArgument,
      "das_config_bindings::assign_xstring")
      ->args({"to", "value"});
    addExtern<DAS_BIND_FUN(das_config_bindings::assign_vec2i)>(module, lib, "=", SideEffects::modifyArgument,
      "das_config_bindings::assign_vec2i")
      ->args({"to", "value"});
    add_list_setters<int_dcy, 5>(module, lib);
    add_list_setters<int8_list, 6>(module, lib);
    addExtern<DAS_BIND_FUN(das_config_bindings::animations_add), SimNode_ExtFuncCallRef>(module, lib, "add",
      SideEffects::modifyArgument, "das_config_bindings::animations_add")
      ->args({"anims", "key"});
    addExtern<DAS_BIND_FUN(das_config_bindings::overlay_anims_add), SimNode_ExtFuncCallRef>(module, lib, "add",
      SideEffects::modifyArgument, "das_config_bindings::overlay_anims_add")
      ->args({"anims", "key"});
}
