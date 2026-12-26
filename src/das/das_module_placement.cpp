#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_static_params.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "core/color.h"
#include "das/das_types.h"
#include "graphics/view/view.h"
#include "grid/building.h"
#include "grid/orientation.h"
#include "grid/terrain.h"

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);

namespace {

    struct das_placement_bindings {
        static bool tile_blocked_for_building(const tile2i& tile, int32_t restricted) {
            blocked_tile_vec tiles;
            return build_planner::is_blocked_for_building(tile, 1, tiles, (uint32_t)restricted) != 0;
        }

        static tile2i footprint_tile(const tile2i& tile, int32_t index) {
            tile2i part(tile.x(), tile.y());
            part = part.shifted(build_planner::tile_grid_offset(camera().orientation / 2, index));
            return tile2i(part.x(), part.y());
        }

        static int32_t gatehouse_orientation(const tile2i& tile) {
            return map_orientation_for_gatehouse(tile.x(), tile.y());
        }

        static int32_t adjacent_building_orientation(const tile2i& tile, int32_t size, e_building_type type) {
            const adjust_orientation result = map_adjust_building_determine_orientation(tile, size, true, true, type);
            return result.match ? result.orientation : -1;
        }

        static void preview_draw_flat_tile(das_planner_preview& p, das::int2 pixel, uint32_t mask) {
            if (p.ctx) {
                ghost_draw::draw_ground_tile(*p.ctx, {pixel.x, pixel.y}, mask);
            }
        }

        static void preview_update_tiles(das_planner_preview& p, int32_t image) {
            p.planner.update_tiles_building(image);
        }

        static void preview_draw_tiles(das_planner_preview& p) {
            if (p.ctx) {
                ghost_draw::draw_tile_graphics_array(p.planner, *p.ctx);
            }
        }

        static int32_t preview_road_orientation(const das_planner_preview& p) { return p.planner.road_orientation; }
    };

} // namespace

void das_bind_placement(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_placement_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::tile_blocked_for_building)>(module, lib, "is_blocked_for_building", read,
      "B::tile_blocked_for_building")
      ->args({"tile", "restricted"});
    addExtern<DAS_BIND_FUN(B::footprint_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "footprint_tile", read,
      "B::footprint_tile")
      ->args({"tile", "index"});
    addExtern<DAS_BIND_FUN(B::gatehouse_orientation)>(module, lib, "gatehouse_orientation", read,
      "B::gatehouse_orientation")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::adjacent_building_orientation)>(module, lib, "adjacent_building_orientation", read,
      "B::adjacent_building_orientation")
      ->args({"tile", "size", "type"});
    addExtern<DAS_BIND_FUN(B::preview_draw_flat_tile)>(module, lib, "draw_flat_tile", change,
      "B::preview_draw_flat_tile")
      ->args({"p", "pixel", "mask"});
    addExtern<DAS_BIND_FUN(B::preview_update_tiles)>(module, lib, "update_tiles", change, "B::preview_update_tiles")
      ->args({"p", "image"});
    addExtern<DAS_BIND_FUN(B::preview_draw_tiles)>(module, lib, "draw_tiles", change, "B::preview_draw_tiles")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_road_orientation)>(module, lib, ".`road_orientation", read,
      "B::preview_road_orientation")
      ->args({"p"});

    addConstant(module, "COLOR_MASK_RED_30", (uint32_t)COLOR_MASK_RED_30);
    addConstant(module, "COLOR_MASK_GREEN_30", (uint32_t)COLOR_MASK_GREEN_30);
    addConstant(module, "TERRAIN_ALL", (int32_t)TERRAIN_ALL);
}
