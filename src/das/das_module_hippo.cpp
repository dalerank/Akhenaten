#include "das/das_module_hippo.h"

#include "daScript/ast/ast_handle.h"

#include "city/city_figures.h"
#include "grid/terrain.h"

using das_hippo_weights = svector<uint8_t, 4>;

MAKE_TYPE_FACTORY(HippoWeights, das_hippo_weights);
MAKE_TYPE_FACTORY(HippoParams, figure_hippo::static_params);
MAKE_TYPE_FACTORY(HippoData, figure_hippo::runtime_data_t);

namespace das {

    struct HippoParamsAnnotation : ManagedStructureAnnotation<figure_hippo::static_params, false, false> {
        HippoParamsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("HippoParams", ml) {
            addField<DAS_BIND_MANAGED_FIELD(rest_base_ticks)>("rest_base_ticks", "rest_base_ticks");
            addField<DAS_BIND_MANAGED_FIELD(rest_random_ticks)>("rest_random_ticks", "rest_random_ticks");
            addField<DAS_BIND_MANAGED_FIELD(no_tile_wait_ticks)>("no_tile_wait_ticks", "no_tile_wait_ticks");
            addField<DAS_BIND_MANAGED_FIELD(dying_ticks)>("dying_ticks", "dying_ticks");
            addField<DAS_BIND_MANAGED_FIELD(hunt_delay)>("hunt_delay", "hunt_delay");
            addField<DAS_BIND_MANAGED_FIELD(hunt_radius)>("hunt_radius", "hunt_radius");
            addField<DAS_BIND_MANAGED_FIELD(chase_ticks_per_ring)>("chase_ticks_per_ring", "chase_ticks_per_ring");
            addField<DAS_BIND_MANAGED_FIELD(animate_ticks)>("animate_ticks", "animate_ticks");
            addField<DAS_BIND_MANAGED_FIELD(after_hunt_ticks)>("after_hunt_ticks", "after_hunt_ticks");
            addField<DAS_BIND_MANAGED_FIELD(choice_idle)>("choice_idle", "choice_idle");
            addField<DAS_BIND_MANAGED_FIELD(choice_in_water)>("choice_in_water", "choice_in_water");
            addField<DAS_BIND_MANAGED_FIELD(choice_animating)>("choice_animating", "choice_animating");
            addField<DAS_BIND_MANAGED_FIELD(choice_other)>("choice_other", "choice_other");
        }
    };

    struct HippoDataAnnotation : ManagedStructureAnnotation<figure_hippo::runtime_data_t, false, false> {
        HippoDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("HippoData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(hunt_ticks)>("hunt_ticks", "hunt_ticks");
            addField<DAS_BIND_MANAGED_FIELD(anim_tick)>("anim_tick", "anim_tick");
            addField<DAS_BIND_MANAGED_FIELD(frame_count)>("frame_count", "frame_count");
            addField<DAS_BIND_MANAGED_FIELD(frame_advanced)>("frame_advanced", "frame_advanced");
        }
    };

} // namespace das

const figure_hippo::static_params* das_hippo_bindings::params() {
    return &figure_hippo::current_params();
}

figure_hippo::runtime_data_t* das_hippo_bindings::data(figure& f) {
    figure_hippo* hippo = f.dcast_hippo();
    return hippo ? &hippo->runtime_data() : nullptr;
}

bool das_hippo_bindings::forbidden_prey(int32_t type) {
    return figure_type_any_of((e_figure_type)type, figure_hippo::current_params().forbidden_prey);
}

void das_hippo_bindings::add(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    module.addAnnotation(new ManagedVectorAnnotation<das_hippo_weights>("HippoWeights", lib));
    module.addAnnotation(new HippoParamsAnnotation(lib));
    module.addAnnotation(new HippoDataAnnotation(lib));

    addConstant(module, "TERRAIN_IMPASSABLE_HIPPO", (int32_t)TERRAIN_IMPASSABLE_HIPPO);

    addExtern<DAS_BIND_FUN(das_hippo_bindings::params)>(module, lib, "hippo_params", SideEffects::accessExternal,
      "das_hippo_bindings::params");
    addExtern<DAS_BIND_FUN(das_hippo_bindings::data)>(module, lib, "hippo_data", SideEffects::modifyArgumentAndExternal,
      "das_hippo_bindings::data")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(das_hippo_bindings::forbidden_prey)>(module, lib, "hippo_forbidden_prey",
      SideEffects::accessExternal, "das_hippo_bindings::forbidden_prey")
      ->args({"type"});
}
