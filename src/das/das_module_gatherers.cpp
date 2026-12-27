#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include <vector>

#include "building/building_impl.h"
#include "city/city_animals.h"
#include "city/city_figures.h"
#include "core/calc.h"
#include "core/random.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "figuretype/figure_animal.h"
#include "figuretype/figure_missile.h"
#include "game/simulation_time.h"
#include "grid/figure.h"
#include "grid/grid.h"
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

        static tile2i previous_tile(const figure& f) { return tile2i(f.previous_tile.x(), f.previous_tile.y()); }
        static bool animation_finished(const figure& f) { return f.animctx.finished(); }
        static bool prey_is_downed(int32_t id) { return figure_animal::is_downed(*figure_get(id)); }
        static int32_t throw_direction(const tile2i& from, const tile2i& to) {
            return calc_missile_shooter_direction(from, to);
        }
        static bool building_touches(const building& b, const tile2i& tile) { return b.is_ajacent_tile(tile); }

        static void set_load(figure& f, e_resource resource, int32_t amount) {
            f.resource_id = resource;
            f.resource_amount_full = (uint16_t)amount;
        }

        static void throw_spear(figure& f, const tile2i& target, e_figure_type spear) {
            f.play_hunter_shot_sound();
            figure_missile::create(f.id, f.tile, target, spear);
        }

        static int32_t closest_by_land(figure& f, e_figure_type type, int32_t limit,
          const das::TBlock<bool, int32_t>& wanted, das::Context* context, das::LineInfoArg* at) {
            std::vector<int> ids;
            std::vector<int> offsets;
            for (const figure* other : map_figures()) {
                if ((int)ids.size() < limit && other->is_valid() && other->type == type
                    && das::das_invoke<bool>::invoke<int32_t>(context, at, wanted, (int32_t)other->id)) {
                    ids.push_back(other->id);
                    offsets.push_back(other->tile.grid_offset());
                }
            }
            const int index = ids.empty() ? 0
                                          : routing().citizen_find_first_of_land(f.tile, offsets.data(),
                                              (int)offsets.size(), f.can_cross_ferry());
            return index ? ids[index - 1] : 0;
        }

        static void scare_herds(const tile2i& center, int32_t radius) {
            map_grid_area_foreach(center, radius, [](tile2i tile) {
                for (int id = map_figure_id_get(tile); id > 0;) {
                    figure* f = figure_get(id);
                    const int next_id = f->next_figure != id ? f->next_figure : 0;
                    figure_animal* animal = figure_animal::is_downed(*f) ? nullptr : f->dcast_animal();
                    if (animal) {
                        animal->herd_scare();
                    }
                    id = next_id;
                }
            });
        }

        static tile2i free_tile_around(const figure& f, int32_t terrain_usage) {
            svector<tile2i, 16> free_tiles;
            map_grid_get_area(f.tile, 1, 1).find_all(free_tiles, [&](tile2i tile) {
                return routing().passable_by_usage((e_terrain_usage)terrain_usage, tile.grid_offset());
            });
            const tile2i tile = map_random_choose(free_tiles, f.tile,
              random_hash(simtime().absolute_tick(), f.id, RANDOM_SALT_HUNTER_LOOK));
            return tile2i(tile.x(), tile.y());
        }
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

    addExtern<DAS_BIND_FUN(B::previous_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`previous_tile", read,
      "B::previous_tile")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::animation_finished)>(module, lib, ".`animation_finished", read, "B::animation_finished")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::prey_is_downed)>(module, lib, "prey_is_downed", read, "B::prey_is_downed")->args({"id"});
    addExtern<DAS_BIND_FUN(B::throw_direction)>(module, lib, "throw_direction", read, "B::throw_direction")
      ->args({"from", "to"});
    addExtern<DAS_BIND_FUN(B::building_touches)>(module, lib, "touches", read, "B::building_touches")
      ->args({"b", "tile"});
    addExtern<DAS_BIND_FUN(B::set_load)>(module, lib, "set_load", SideEffects::modifyArgument, "B::set_load")
      ->args({"f", "resource", "amount"});
    addExtern<DAS_BIND_FUN(B::throw_spear)>(module, lib, "throw_spear", change, "B::throw_spear")
      ->args({"f", "target", "spear"});
    addExtern<DAS_BIND_FUN(B::closest_by_land)>(module, lib, "closest_by_land", change, "B::closest_by_land")
      ->args({"f", "type", "limit", "wanted", "context", "at"});
    addExtern<DAS_BIND_FUN(B::scare_herds)>(module, lib, "scare_herds", SideEffects::modifyExternal, "B::scare_herds")
      ->args({"center", "radius"});
    addExtern<DAS_BIND_FUN(B::free_tile_around), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "free_tile_around",
      read, "B::free_tile_around")
      ->args({"f", "terrain_usage"});
}
