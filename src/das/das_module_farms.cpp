#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_farm.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "das/das_types.h"
#include "graphics/view/view.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/floodplain.h"
#include "grid/terrain.h"

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);

namespace {

    struct das_farm_bindings {
        static tile2i preview_start(const das_planner_preview& p) {
            return tile2i(p.planner.start.x(), p.planner.start.y());
        }

        static tile2i preview_footprint_tile(const das_planner_preview&, const tile2i& tile, int32_t index) {
            tile2i from(tile.x(), tile.y());
            return from.shifted(build_planner::tile_grid_offset(camera().orientation / 2, index));
        }

        static void preview_draw_flat_tile(das_planner_preview& p, const tile2i& tile, bool blocked) {
            if (p.ctx) {
                ghost_draw::draw_ground_tile(*p.ctx, camera().lookup_tile_to_pixel(tile),
                  blocked ? COLOR_MASK_RED_30 : COLOR_MASK_GREEN_30);
            }
        }

        static void preview_draw_from_below(das_planner_preview& p, das::int2 pixel, int32_t image) {
            if (p.ctx) {
                ghost_draw::draw_from_below(*p.ctx, image, {pixel.x, pixel.y}, COLOR_MASK_GREEN);
            }
        }

        static bool tile_has_building(const tile2i& tile) { return map_building_at(tile) != 0; }
        static bool tile_has_figure(const tile2i& tile) { return map_has_figure_at(tile); }
        static bool tile_terrain_is(const tile2i& tile, int32_t mask) { return map_terrain_is(tile, mask); }
        static int32_t tile_farm_fertility(const tile2i& tile) { return map_get_fertility_for_farm(tile); }

        static void building_set_farm_worker(building& b, int32_t action, das::int2 tile) {
            building_farm* farm = b.dcast_farm();
            if (farm) {
                farm->runtime_data().worker_tile = {tile.x, tile.y};
                farm->runtime_data().worker_action = (uint8_t)action;
            }
        }
    };

} // namespace

void das_bind_farms(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_farm_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::preview_start), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`start", read,
      "B::preview_start")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_footprint_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "footprint_tile",
      read, "B::preview_footprint_tile")
      ->args({"p", "tile", "index"});
    addExtern<DAS_BIND_FUN(B::preview_draw_flat_tile)>(module, lib, "draw_flat_tile", change,
      "B::preview_draw_flat_tile")
      ->args({"p", "tile", "blocked"});
    addExtern<DAS_BIND_FUN(B::preview_draw_from_below)>(module, lib, "draw_from_below", change,
      "B::preview_draw_from_below")
      ->args({"p", "pixel", "image"});
    addExtern<DAS_BIND_FUN(B::tile_has_building)>(module, lib, "has_building", read, "B::tile_has_building")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_has_figure)>(module, lib, "has_figure", read, "B::tile_has_figure")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_terrain_is)>(module, lib, "terrain_is", read, "B::tile_terrain_is")
      ->args({"tile", "mask"});
    addExtern<DAS_BIND_FUN(B::tile_farm_fertility)>(module, lib, "farm_fertility", read, "B::tile_farm_fertility")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::building_set_farm_worker)>(module, lib, "set_farm_worker", change,
      "B::building_set_farm_worker")
      ->args({"b", "action", "tile"});
    addConstant(module, "TERRAIN_MEADOW", (int32_t)TERRAIN_MEADOW);
}
