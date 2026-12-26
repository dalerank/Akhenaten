#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_temple_complex.h"
#include "building/construction/building_menu.h"
#include "das/das_types.h"
#include "widget/widget_city.h"

MAKE_TYPE_FACTORY(building_static_params, building_static_params);
MAKE_TYPE_FACTORY(BuildMenuState, building_menu_t);

namespace {

    struct das_build_menu_bindings {
        static building_menu_t& state() { return building_menu(); }
        static void clear(building_menu_t& menu) { menu.clear(); }

        static bool is_unique(const building_static_params& params) { return params.is_unique_building(); }
        static int32_t price(const building_static_params& params) { return params.get_cost(); }

        static const svector<e_building_type, 4>* upgrades(building& b, bool oracle) {
            const building_temple_complex* complex = b.dcast_temple_complex();
            return !complex ? nullptr
                   : oracle ? &complex->base_params().allowed_oracle
                            : &complex->base_params().allowed_altar;
        }
        static bool upgrade_built(building& b, bool oracle) {
            const building_temple_complex* complex = b.dcast_temple_complex();
            return complex && complex->has_upgrade(oracle ? etc_upgrade_oracle : etc_upgrade_altar);
        }
        static int32_t upgrades_count(building& b, bool oracle) {
            const auto* types = upgrades(b, oracle);
            return types ? (int32_t)types->size() : 0;
        }
        static e_building_type upgrade_at(building& b, bool oracle, int32_t index) {
            const auto* types = upgrades(b, oracle);
            return types && index >= 0 && index < (int32_t)types->size() ? (*types)[index] : BUILDING_NONE;
        }

        static void forget_pointed_tile() { screen_city().clear_current_tile(); }
    };

} // namespace

namespace das {

    struct BuildMenuStateAnnotation : ManagedStructureAnnotation<building_menu_t, false, false> {
        BuildMenuStateAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("BuildMenuState", ml) {
            addField<DAS_BIND_MANAGED_FIELD(enabled)>("enabled", "enabled");
            addField<DAS_BIND_MANAGED_FIELD(hidden)>("hidden", "hidden");
            addField<DAS_BIND_MANAGED_FIELD(opened)>("opened", "opened");
            addField<DAS_BIND_MANAGED_FIELD(requested)>("requested", "requested");
        }
    };

} // namespace das

void das_bind_build_menu(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_build_menu_bindings;
    const auto read = SideEffects::accessExternal;
    const auto action = SideEffects::modifyExternal;

    module.addAnnotation(new BuildMenuStateAnnotation(lib));
    addExtern<DAS_BIND_FUN(B::state), SimNode_ExtFuncCallRef>(module, lib, "build_menu", read, "B::state");
    addExtern<DAS_BIND_FUN(B::clear)>(module, lib, "clear", SideEffects::modifyArgument, "B::clear")->args({"menu"});

    addExtern<DAS_BIND_FUN(B::is_unique)>(module, lib, ".`is_unique", read, "B::is_unique")->args({"params"});
    addExtern<DAS_BIND_FUN(B::price)>(module, lib, ".`price", read, "B::price")->args({"params"});
    addExtern<DAS_BIND_FUN(B::upgrade_built)>(module, lib, "temple_upgrade_built", read, "B::upgrade_built")
      ->args({"b", "oracle"});
    addExtern<DAS_BIND_FUN(B::upgrades_count)>(module, lib, "temple_upgrades_count", read, "B::upgrades_count")
      ->args({"b", "oracle"});
    addExtern<DAS_BIND_FUN(B::upgrade_at)>(module, lib, "temple_upgrade_at", read, "B::upgrade_at")
      ->args({"b", "oracle", "index"});
    addExtern<DAS_BIND_FUN(B::forget_pointed_tile)>(module, lib, "forget_pointed_tile", action,
      "B::forget_pointed_tile");
}
