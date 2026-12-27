#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_impl.h"
#include "city/city_animals.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/trees.h"
#include "grid/vegetation.h"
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

        static int32_t scenario_climate() { return scenario().climate; }

        static tile2i find_resource_tile(figure& f, e_resource resource) {
            resource_tile found = f.find_resource_tile(resource);
            return found.res == resource ? tile2i(found.tile.x(), found.tile.y()) : tile2i();
        }

        static int32_t tile_vegetation_growth(const tile2i& tile) { return map_get_vegetation_growth(tile); }
        static void tile_deplete_vegetation(const tile2i& tile) { map_vegetation_deplete(tile); }
        static bool tile_can_harvest(const tile2i& tile) { return can_harvest_point(tile); }
        static int32_t tile_gatherers_count(const tile2i& tile) { return gatherers_harvesting_point(tile); }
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
    addExtern<DAS_BIND_FUN(B::scenario_climate)>(module, lib, "scenario_climate", read, "B::scenario_climate");
    addExtern<DAS_BIND_FUN(::scenario_has_prey_points)>(module, lib, "scenario_has_prey_points", read,
      "::scenario_has_prey_points");
    addExtern<DAS_BIND_FUN(::map_trees_reachable)>(module, lib, "map_trees_reachable", read, "::map_trees_reachable");
    addConstant(module, "TERRAIN_TREE", (int32_t)TERRAIN_TREE);

    addExtern<DAS_BIND_FUN(B::find_resource_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "find_resource_tile",
      change, "B::find_resource_tile")
      ->args({"f", "resource"});
    addExtern<DAS_BIND_FUN(B::tile_vegetation_growth)>(module, lib, "vegetation_growth", read,
      "B::tile_vegetation_growth")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_deplete_vegetation)>(module, lib, "deplete_vegetation", SideEffects::modifyExternal,
      "B::tile_deplete_vegetation")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_can_harvest)>(module, lib, "can_harvest", read, "B::tile_can_harvest")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_gatherers_count)>(module, lib, "gatherers_count", read, "B::tile_gatherers_count")
      ->args({"tile"});
}
