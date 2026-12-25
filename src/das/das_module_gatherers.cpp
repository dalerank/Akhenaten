#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_impl.h"
#include "city/city_animals.h"
#include "das/das_types.h"
#include "figuretype/figure_lumberjack.h"
#include "figuretype/figure_reed_gatherer.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/trees.h"
#include "scenario/scenario.h"

namespace {

    struct das_gatherer_bindings {
        static int32_t building_max_workers(const building& b) { return b.max_workers; }
        static bool building_enemies_nearby(building& b) { return b.dcast()->is_enemies_nearby(); }
        static int32_t building_figures_count(building& b, e_figure_type type) {
            return b.dcast()->get_figures_number(type);
        }

        static bool building_citizen_found_terrain(const building& b, int32_t terrain) {
            return b.road_access.valid() && routing().citizen_found_terrain(b.road_access, nullptr, terrain);
        }

        static figure* building_create_figure(building& b, e_figure_type type, int32_t action, e_building_slot slot) {
            figure* f = b.dcast()->create_figure_generic(type, (e_figure_action)action, slot, DIR_4_BOTTOM_LEFT);
            return (f && f->id > 0) ? f : nullptr;
        }

        static void building_spawn_goods_cartpusher(building& b) { b.dcast()->common_spawn_goods_output_cartpusher(); }

        static void building_produced_resources(building& b, e_resource resource, int32_t amount) {
            b.dcast()->produced_resources(resource, amount);
        }

        static int32_t lumberjack_load() { return figure_lumberjack::current_params().max_amount; }
        static int32_t reed_gatherer_load() { return figure_reed_gatherer::current_params().max_amount; }
        static int32_t scenario_climate() { return scenario().climate; }
    };

} // namespace

void das_bind_gatherers(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_gatherer_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::building_max_workers)>(module, lib, ".`max_workers", read, "B::building_max_workers")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_enemies_nearby)>(module, lib, "enemies_nearby", read,
      "B::building_enemies_nearby")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_figures_count)>(module, lib, "figures_count", read, "B::building_figures_count")
      ->args({"b", "type"});
    addExtern<DAS_BIND_FUN(B::building_citizen_found_terrain)>(module, lib, "citizen_found_terrain", read,
      "B::building_citizen_found_terrain")
      ->args({"b", "terrain"});
    addExtern<DAS_BIND_FUN(B::building_create_figure)>(module, lib, "create_figure", change,
      "B::building_create_figure")
      ->args({"b", "type", "action", "slot"});
    addExtern<DAS_BIND_FUN(B::building_spawn_goods_cartpusher)>(module, lib, "spawn_goods_cartpusher", change,
      "B::building_spawn_goods_cartpusher")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_produced_resources)>(module, lib, "produced_resources", change,
      "B::building_produced_resources")
      ->args({"b", "resource", "amount"});
    addExtern<DAS_BIND_FUN(B::lumberjack_load)>(module, lib, "lumberjack_load", read, "B::lumberjack_load");
    addExtern<DAS_BIND_FUN(B::reed_gatherer_load)>(module, lib, "reed_gatherer_load", read, "B::reed_gatherer_load");
    addExtern<DAS_BIND_FUN(B::scenario_climate)>(module, lib, "scenario_climate", read, "B::scenario_climate");
    addExtern<DAS_BIND_FUN(::scenario_has_prey_points)>(module, lib, "scenario_has_prey_points", read,
      "::scenario_has_prey_points");
    addExtern<DAS_BIND_FUN(::map_trees_reachable)>(module, lib, "map_trees_reachable", read, "::map_trees_reachable");
    addConstant(module, "TERRAIN_TREE", (int32_t)TERRAIN_TREE);
}
