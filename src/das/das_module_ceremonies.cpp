#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/monuments.h"
#include "city/buildings.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/map.h"
#include "das/das_types.h"
#include "figure/figure_names.h"
#include "grid/road_access.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

namespace {

    struct das_ceremony_bindings {
        static tile2i festival_square_tile() { return city_building_stats().festival_square; }
        static figure& figure_record(int32_t id) { return *figure_get(id); }
        static void figure_set_home(figure& f, building& b) { f.set_home(b.id); }
        static void figure_take_name(figure& f, e_figure_type type) { f.name = figure_name_get(type, f.id); }

        static tile2i building_road_access_tile(const building& b) { return map_get_road_access_tile(b.tile, b.size); }
        static tile2i building_adjacent_land_tile(const building& b) {
            tile2i tile = tile2i::invalid;
            int x = 0;
            int y = 0;
            if (map_terrain_get_adjacent_road_or_clear_land(b.tile.x(), b.tile.y(), b.size, &x, &y)) {
                tile = tile2i(x, y);
            }
            return tile;
        }
        static tile2i building_access_tile(building& b) { return b.access_tile(); }

        static bool burial_provisions_complete() { return scenario().burial_provisions_complete(); }

        static bool tomb_awaits_funeral(building& b) {
            if (!building_monument_is_finished_burial_tomb(b)) {
                return false;
            }
            const auto* monument = b.dcast_monument();
            return monument && !monument->has_funeral_done();
        }

        static int32_t next_tomb_awaiting_funeral(int32_t id) {
            for (int next = std::max(id, 0) + 1; next < (int)MAX_BUILDINGS; ++next) {
                if (tomb_awaits_funeral(*building_get(next))) {
                    return next;
                }
            }
            return 0;
        }

        static void tomb_finish_funeral(building& b) {
            if (auto* monument = b.dcast_monument()) {
                monument->set_funeral_done(true);
            }
        }

        static tile2i city_entry_tile() {
            if (city_map().entry_point.valid()) {
                return city_map().entry_point;
            }
            if (city_map().exit_point.valid()) {
                return city_map().exit_point;
            }
            scenario().init_entry_exit();
            const auto& map = scenario().map;
            return map.entry_point.valid() ? map.entry_point : tile2i(map.width - 1, map.height / 2);
        }
    };

} // namespace

void das_bind_ceremonies(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_ceremony_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

    addConstant(module, "TERRAIN_FERRY_ROUTE", (int32_t)TERRAIN_FERRY_ROUTE);

    addExtern<DAS_BIND_FUN(B::festival_square_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "festival_square_tile", read, "B::festival_square_tile");
    addExtern<DAS_BIND_FUN(B::figure_record), SimNode_ExtFuncCallRef>(module, lib, "figure_record",
      SideEffects::modifyExternal, "B::figure_record")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::figure_set_home)>(module, lib, "set_home", change, "B::figure_set_home")
      ->args({"f", "b"});
    addExtern<DAS_BIND_FUN(B::figure_take_name)>(module, lib, "take_name", change, "B::figure_take_name")
      ->args({"f", "type"});
    addExtern<DAS_BIND_FUN(B::building_road_access_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "road_access_tile", read, "B::building_road_access_tile")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_adjacent_land_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "adjacent_land_tile", read, "B::building_adjacent_land_tile")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_access_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "access_tile", read,
      "B::building_access_tile")
      ->args({"b"});

    addExtern<DAS_BIND_FUN(B::burial_provisions_complete)>(module, lib, "burial_provisions_complete", read,
      "B::burial_provisions_complete");
    addExtern<DAS_BIND_FUN(B::tomb_awaits_funeral)>(module, lib, ".`awaits_funeral", read, "B::tomb_awaits_funeral")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::next_tomb_awaiting_funeral)>(module, lib, "next_tomb_awaiting_funeral", read,
      "B::next_tomb_awaiting_funeral")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::tomb_finish_funeral)>(module, lib, "finish_funeral", change, "B::tomb_finish_funeral")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::city_entry_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "city_entry_tile",
      SideEffects::modifyExternal, "B::city_entry_tile");
}
