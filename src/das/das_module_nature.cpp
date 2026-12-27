#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "das/das_types.h"
#include "grid/water.h"

namespace {

    struct das_nature_bindings {
        static void figure_fly_to(figure& f, const tile2i& tile, int32_t offset) {
            f.cc_coords.x += offset;
            f.cc_coords.y += offset;
            f.destination_tile = tile;
            f.set_cross_country_direction(f.cc_coords.x, f.cc_coords.y, 15 * tile.x() + offset, 15 * tile.y() + offset,
              true);
        }

        static void figure_settle_wreck(figure& f) {
            f.map_figure_remove();
            const water_dest spot = map_water_find_shipwreck_tile(f);
            if (spot.found) {
                f.tile = spot.tile;
                f.cc_coords.x = 15 * f.tile.x() + 7;
                f.cc_coords.y = 15 * f.tile.y() + 7;
            }
            f.map_figure_add();
        }
    };

} // namespace

void das_bind_nature(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_nature_bindings;
    const auto change = SideEffects::modifyArgumentAndExternal;

    addConstant(module, "MOVE_DEEPWATER", (int32_t)EMOVE_DEEPWATER);

    addExtern<DAS_BIND_FUN(B::figure_fly_to)>(module, lib, "fly_to", change, "B::figure_fly_to")
      ->args({"f", "tile", "offset"});
    addExtern<DAS_BIND_FUN(B::figure_settle_wreck)>(module, lib, "settle_wreck", change, "B::figure_settle_wreck")
      ->args({"f"});
}
