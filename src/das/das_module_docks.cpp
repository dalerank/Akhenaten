#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_dock.h"
#include "building/building_impl.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "city/buildings.h"
#include "city/city_figures.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "grid/building.h"
#include "grid/image.h"
#include "grid/water.h"

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);
DAS_BASE_BIND_ENUM_FACTORY(e_highlight_mode, "HighlightMode")
DAS_BASE_BIND_ENUM_CAST(e_highlight_mode, "HighlightMode")

namespace {

    struct das_dock_bindings {
        static tile2i access_point(const water_access_tiles& tiles, int32_t index) {
            const tile2i& tile = index == 0 ? tiles.point_a : tiles.point_b;
            return tile2i(tile.x(), tile.y());
        }

        static tile2i building_water_access_tile(building& b, int32_t index) {
            return access_point(b.dcast()->get_water_access_tiles(), index);
        }

        static tile2i building_water_output_tile(building& b, int32_t index) {
            return access_point(b.dcast()->get_water_output_tiles(), index);
        }

        static figure* valid_figure(int32_t id) {
            figure* f = id > 0 ? figure_get(id) : nullptr;
            return f && f->is_valid() ? f : nullptr;
        }

        static figure* building_slot_figure(const building& b, e_building_slot slot) {
            return valid_figure(b.get_figure_id(slot));
        }

        static void building_clear_slot(building& b, e_building_slot slot) { b.set_figure(slot, 0); }

        static void building_update_docking_points(building& b, int32_t offset) {
            map_water_update_docking_points(b, b.dcast()->get_orientation(), offset);
        }

        static void request_transport_ship() { city_building_stats().request_transport_ship(); }
        static void request_warship_ship() { city_building_stats().request_warship_ship(); }

        static figure* dock_trade_ship(building& b) {
            const building_dock* dock = b.dcast()->dcast_dock();
            return dock ? valid_figure(dock->runtime_data().trade_ship) : nullptr;
        }

        static void tile_highlight(const tile2i& tile, e_highlight_mode mode) { map_highlight_set(tile, mode); }
        static int32_t tile_image(const tile2i& tile) { return map_image_at(tile); }

        static bool tile_connected_to_open_water(const tile2i& tile) {
            return map_tile_is_connected_to_open_water(tile);
        }

        static int32_t count_active_buildings(e_building_type type) { return city_building_stats().count_active(type); }

        static void preview_set_warning(das_planner_preview& p, const char* id) {
            p.planner.set_warning(xstring(id ? id : ""));
        }
    };

} // namespace

void das_bind_docks(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_dock_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::building_water_access_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "water_access_tile", read, "B::building_water_access_tile")
      ->args({"b", "index"});
    addExtern<DAS_BIND_FUN(B::building_water_output_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "water_output_tile", read, "B::building_water_output_tile")
      ->args({"b", "index"});
    addExtern<DAS_BIND_FUN(B::building_slot_figure)>(module, lib, "slot_figure", read, "B::building_slot_figure")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::building_clear_slot)>(module, lib, "clear_slot", change, "B::building_clear_slot")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::building_update_docking_points)>(module, lib, "update_docking_points", change,
      "B::building_update_docking_points")
      ->args({"b", "offset"});
    addExtern<DAS_BIND_FUN(B::request_transport_ship)>(module, lib, "request_transport_ship", write,
      "B::request_transport_ship");
    addExtern<DAS_BIND_FUN(B::request_warship_ship)>(module, lib, "request_warship_ship", write,
      "B::request_warship_ship");
    addExtern<DAS_BIND_FUN(B::dock_trade_ship)>(module, lib, "trade_ship", read, "B::dock_trade_ship")->args({"b"});
    addExtern<DAS_BIND_FUN(B::tile_highlight)>(module, lib, "highlight", write, "B::tile_highlight")
      ->args({"tile", "mode"});
    addExtern<DAS_BIND_FUN(B::tile_image)>(module, lib, "image", read, "B::tile_image")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_connected_to_open_water)>(module, lib, "is_connected_to_open_water", write,
      "B::tile_connected_to_open_water")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::count_active_buildings)>(module, lib, "count_active_buildings", read,
      "B::count_active_buildings")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::preview_set_warning)>(module, lib, "set_warning", change, "B::preview_set_warning")
      ->args({"p", "id"});
    addConstant(module, "CAN_PLACE", (int32_t)CAN_PLACE);
    addConstant(module, "CAN_NOT_PLACE", (int32_t)CAN_NOT_PLACE);
    addConstant(module, "CAN_NOT_BUT_GREEN", (int32_t)CAN_NOT_BUT_GREEN);
}
