#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "das/das_types.h"
#include "grid/water.h"
#include "scenario/scenario.h"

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

        static tile2i river_entry() { return scenario().map.river_entry_point; }
        static tile2i river_exit() { return scenario().map.river_exit_point; }
        static void figure_set_resource(figure& f, int32_t resource) { f.set_resource((e_resource)resource); }
    };

} // namespace

void das_bind_nature(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_nature_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

    addConstant(module, "MOVE_DEEPWATER", (int32_t)EMOVE_DEEPWATER);

    addExtern<DAS_BIND_FUN(B::figure_fly_to)>(module, lib, "fly_to", change, "B::figure_fly_to")
      ->args({"f", "tile", "offset"});
    addExtern<DAS_BIND_FUN(B::figure_settle_wreck)>(module, lib, "settle_wreck", change, "B::figure_settle_wreck")
      ->args({"f"});

    addExtern<DAS_BIND_FUN(B::river_entry), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "river_entry", read,
      "B::river_entry");
    addExtern<DAS_BIND_FUN(B::river_exit), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "river_exit", read,
      "B::river_exit");
    addExtern<DAS_BIND_FUN(B::figure_set_resource)>(module, lib, "set_resource", SideEffects::modifyArgument,
      "B::figure_set_resource")
      ->args({"f", "resource"});
}
