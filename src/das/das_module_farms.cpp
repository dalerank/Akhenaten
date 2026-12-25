#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_farm.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "das/das_types.h"

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);

namespace {

    struct das_farm_bindings {
        static void preview_draw_from_below(das_planner_preview& p, das::int2 pixel, int32_t image) {
            if (p.ctx) {
                ghost_draw::draw_from_below(*p.ctx, image, {pixel.x, pixel.y}, COLOR_MASK_GREEN);
            }
        }

        static int32_t tile_farm_image(const tile2i& tile, e_building_type type) {
            return building_farm::get_farm_image(type, tile);
        }
    };

} // namespace

void das_bind_farms(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_farm_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::preview_draw_from_below)>(module, lib, "draw_from_below", change,
      "B::preview_draw_from_below")
      ->args({"p", "pixel", "image"});
    addExtern<DAS_BIND_FUN(B::tile_farm_image)>(module, lib, "farm_image", read, "B::tile_farm_image")
      ->args({"tile", "type"});
}
